package sim

import "errors"

// Face is the chord face button held with the modifiers: the top, left or
// right face button, named X, Y and A on the bindings screen. The bottom face
// button is reserved for jump, so it is never a chord face.
type Face int

// The chord faces.
const (
	FaceNone Face = iota
	FaceTop
	FaceLeft
	FaceRight
)

// ChordSlots is the number of chords: ZL, ZR, or both, with each face.
const ChordSlots = 9

// ChordSlot is the slot a chord names, 0 to ChordSlots-1 in the order ZL + X,
// ZL + Y, ZL + A, ZR + X, ..., ZL + ZR + A, or -1 without a modifier or a face.
func ChordSlot(zl, zr bool, f Face) int {
	if f < FaceTop || f > FaceRight || !zl && !zr {
		return -1
	}
	m := 0
	switch {
	case zl && zr:
		m = 2
	case zr:
		m = 1
	}
	return m*3 + int(f) - 1
}

// ChordName is the slot's name, such as "ZL + X".
func ChordName(slot int) string {
	if slot < 0 || slot >= ChordSlots {
		return ""
	}
	return [...]string{"ZL", "ZR", "ZL + ZR"}[slot/3] + " + " + [...]string{"X", "Y", "A"}[slot%3]
}

// The reasons a binding can't be edited or made.
var (
	ErrBadSlot     = errors.New("no such chord slot")
	ErrNotBindable = errors.New("only a learned skill can be bound")
	ErrBindSwing   = errors.New("swinging")
	ErrBindHit     = errors.New("recovering from a hit")
	ErrBindPursued = errors.New("an enemy is pursuing you")
)

// BindLocked says why the binding can't change now, or nil: during a swing,
// during hit recovery, or while a living monster pursues the player.
func (w *World) BindLocked() error {
	switch p := w.Player; {
	case p.Swing.Active:
		return ErrBindSwing
	case p.Protected > 0 || p.Knockback > 0:
		return ErrBindHit
	}
	for i := range w.Monsters {
		if m := &w.Monsters[i]; !m.Removed && m.Chasing {
			return ErrBindPursued
		}
	}
	return nil
}

// Bind binds the learned skill sk to chord slot. It fails, and changes
// nothing, for a slot out of range, for any skill but the learned one, and
// while BindLocked says no. Binding to the slot it holds is not an error.
func (w *World) Bind(sk Skill, slot int) error {
	switch {
	case slot < 0 || slot >= ChordSlots:
		return ErrBadSlot
	case sk == NoSkill || sk != w.Progress.Skill:
		return ErrNotBindable
	}
	if err := w.BindLocked(); err != nil {
		return err
	}
	w.Progress.Chord = slot + 1
	return nil
}

// Unbind clears the learned skill's chord, so only the top face button and
// keyboard L use it. It is locked as Bind is.
func (w *World) Unbind() error {
	if err := w.BindLocked(); err != nil {
		return err
	}
	w.Progress.Chord = 0
	return nil
}

// ChordSkillSlot is the slot the learned skill is bound to, or -1.
func (w *World) ChordSkillSlot() int { return w.Progress.Chord - 1 }

// SkillChordPressed reports whether c is a fresh press of the bound chord: the
// face went down on this tick with the same modifiers held, and no face was
// down before. It spends nothing by itself; the swing does.
func (w *World) SkillChordPressed(c Command) bool {
	slot := ChordSlot(c.ZL, c.ZR, c.Face)
	if slot < 0 || slot != w.Progress.Chord-1 || w.Progress.Skill == NoSkill {
		return false
	}
	p := w.prev
	return p.Face == FaceNone && p.ZL == c.ZL && p.ZR == c.ZR
}

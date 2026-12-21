// Package chord keeps a controller's face buttons honest while the modifier
// buttons ZL and ZR are in play. It never imports Ebitengine and reads no
// device or clock: cmd/game feeds it each tick's raw buttons and gets back
// what the game may act on.
//
// A face button is a chord press only when it goes down while the same,
// non-empty set of modifiers is held, and it stays one only while that set
// does not change. A face button that starts a chord, or that is held when a
// modifier changes, does nothing else until it is let go: it never swings,
// uses the skill, cancels or repeats. A face button pressed with no modifier
// is an ordinary press, and a modifier pressed after it takes it away until
// it goes up.
package chord

// The faces, in the order of sim.Face less one.
const (
	Top = iota
	Left
	Right
	Faces
)

// Raw is one tick's raw buttons.
type Raw struct {
	ZL, ZR bool
	// Face is whether each face button is down.
	Face [Faces]bool
	// Blocked marks a tick the game must not act on, such as one without the
	// window focus: everything held then needs a fresh press.
	Blocked bool
}

// Out is what the game may act on this tick.
type Out struct {
	ZL, ZR bool
	// Chord is the face of the chord press, as 1 for Top, 2 for Left and 3 for
	// Right, or 0.
	Chord int
	// Plain is the faces that act as ordinary buttons.
	Plain [Faces]bool
}

type held struct {
	down, latched bool
	mods          int
}

// Guard follows the face buttons from tick to tick.
type Guard struct {
	face [Faces]held
}

func mods(r Raw) int {
	m := 0
	if r.ZL {
		m |= 1
	}
	if r.ZR {
		m |= 2
	}
	return m
}

// Reset forgets every button, so whatever is held now needs a fresh press.
func (g *Guard) Reset(r Raw) {
	for i := range g.face {
		g.face[i] = held{down: r.Face[i], latched: r.Face[i], mods: mods(r)}
	}
}

// Step takes one tick's buttons.
func (g *Guard) Step(r Raw) Out {
	m := mods(r)
	var o Out
	o.ZL, o.ZR = r.ZL, r.ZR
	if r.Blocked {
		g.Reset(r)
		o.ZL, o.ZR = false, false
		return o
	}
	var live []int
	for i := range g.face {
		f := &g.face[i]
		switch {
		case !r.Face[i]:
			*f = held{}
		case !f.down:
			*f = held{down: true, mods: m}
		case f.mods != m:
			f.latched = true
		}
		if f.down && !f.latched && f.mods != 0 {
			live = append(live, i)
		}
	}
	if len(live) > 1 {
		for _, i := range live {
			g.face[i].latched = true
		}
		live = nil
	}
	if len(live) == 1 {
		o.Chord = live[0] + 1
	}
	for i := range g.face {
		f := g.face[i]
		o.Plain[i] = f.down && !f.latched && f.mods == 0
	}
	return o
}

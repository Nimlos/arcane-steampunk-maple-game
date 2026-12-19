// Package combathud is the isolated study of the full-game combat overlay,
// the approved HUD 06 assembly: the winged console, action layers, a minimap,
// timed effects and the Quest Journal's three numbered tracker rows over a
// still combat picture. It never imports Ebitengine and reads no device or clock: Step takes one
// Input per tick. Its values are sample data; it changes no simulation,
// travel rule or controller assignment.
package combathud

import (
	"image"

	"arcanesteampunk/internal/quest"
)

// Input is the study's buttons for one tick, each down or up. Actions happen
// when a button goes down; ZL and ZR select the action layer while held.
type Input struct {
	Up, Down, Confirm, Cancel bool
	// Busy toggles the busy effect case; Effects cycles the player effects.
	Busy, Effects bool
	ZL, ZR        bool
}

// Layer is the action layer the held modifiers select.
type Layer int

// The layers.
const (
	Main Layer = iota
	ZL
	ZR
	Both
)

func (l Layer) String() string { return [...]string{"MAIN", "ZL", "ZR", "ZL + ZR"}[l] }

// Timed is one timed effect. Start is the ticks it has left when the timers
// start and Total its whole length. Cell is its action icon and At its
// centre on the screen.
type Timed struct {
	Name         string
	Cell         int
	Start, Total int
	At           image.Point
	Debuff       bool
}

const second = 60

var (
	quietEffects = []Timed{
		{"Reed Tonic", 0, 840 * second, 900 * second, image.Pt(572, 16), false},
		{"Aether Guard", 1, 45 * second, 60 * second, image.Pt(598, 16), false},
		{"Quickstep", 2, 8 * second, 15 * second, image.Pt(624, 16), false},
		{"Slowed", 3, 12 * second, 18 * second, image.Pt(624, 50), true},
	}
	busyEffects = []Timed{
		{"Rally", 4, 260 * second, 325 * second, image.Pt(468, 16), false},
		{"Second Wind", 5, 165 * second, 206 * second, image.Pt(494, 16), false},
		{"Keen Eye", 6, 80 * second, 100 * second, image.Pt(520, 16), false},
		{"Spark Charge", 7, 25 * second, 31 * second, image.Pt(546, 16), false},
		{"Poisoned", 11, 20 * second, 24 * second, image.Pt(598, 50), true},
	}
)

// Active is a running effect and the ticks it has left.
type Active struct {
	Timed
	Left int
}

// State is the study's state.
type State struct {
	// Focus is the tracker position, 0 to 2, that Confirm opens.
	Focus int
	// Busy adds more buffs and a second debuff.
	Busy bool
	// Effects is the player effects strength in percent. Enemy warnings do
	// not depend on it.
	Effects int
	// Layer is the action layer shown.
	Layer Layer
	// Elapsed is the ticks the effect timers have run.
	Elapsed int

	prev Input
}

// New returns a study with the given player effects strength.
func New(effects int) *State { return &State{Effects: max(0, min(effects, 100))} }

// Hold records in without acting on it, for ticks on which something else,
// such as the menu, has the input. A button still down afterwards does
// nothing until it is pressed again.
func (s *State) Hold(in Input) { s.prev = in }

// Result is what a tick asks the game to do.
type Result struct {
	// Open is the quest to show in the Journal, or "".
	Open string
	// Close leaves the study.
	Close bool
}

// Step advances the study by one tick. tracker is the Journal's tracker.
func (s *State) Step(in Input, tracker [quest.Slots]string) Result {
	p := s.prev
	s.prev = in
	s.Elapsed++
	s.Layer = Main
	switch {
	case in.ZL && in.ZR:
		s.Layer = Both
	case in.ZL:
		s.Layer = ZL
	case in.ZR:
		s.Layer = ZR
	}
	if in.Busy && !p.Busy {
		s.Busy = !s.Busy
		s.Elapsed = 0
	}
	if in.Effects && !p.Effects {
		switch {
		case s.Effects > 50:
			s.Effects = 50
		case s.Effects > 0:
			s.Effects = 0
		default:
			s.Effects = 100
		}
	}
	s.settle(tracker)
	var r Result
	switch {
	case in.Cancel && !p.Cancel:
		r.Close = true
	case in.Up && !p.Up:
		s.move(-1, tracker)
	case in.Down && !p.Down:
		s.move(1, tracker)
	case in.Confirm && !p.Confirm:
		r.Open = tracker[s.Focus]
	}
	return r
}

// move steps the focus to the next filled position in dir, stopping at the
// ends.
func (s *State) move(dir int, tracker [quest.Slots]string) {
	for i := s.Focus + dir; i >= 0 && i < quest.Slots; i += dir {
		if tracker[i] != "" {
			s.Focus = i
			return
		}
	}
}

// settle keeps the focus on a filled position when there is one.
func (s *State) settle(tracker [quest.Slots]string) {
	if tracker[s.Focus] != "" {
		return
	}
	for i, id := range tracker {
		if id != "" {
			s.Focus = i
			return
		}
	}
}

// Running lists the effects still running, buffs first.
func (s *State) Running() []Active {
	all := quietEffects
	if s.Busy {
		all = append(append([]Timed(nil), quietEffects...), busyEffects...)
	}
	var out []Active
	for _, debuff := range []bool{false, true} {
		for _, e := range all {
			if e.Debuff == debuff && e.Start > s.Elapsed {
				out = append(out, Active{e, e.Start - s.Elapsed})
			}
		}
	}
	return out
}

// TimeLeft is the short label for ticks remaining: whole minutes above a
// minute, otherwise whole seconds, both rounded up.
func TimeLeft(ticks int) string {
	sec := (ticks + second - 1) / second
	if sec > 60 {
		return itoa((sec+59)/60) + "m"
	}
	return itoa(sec) + "s"
}

// Seed fills the empty tracker positions from the Journal's sample quests,
// accepting them as needed, so the study can show three numbered rows.
func Seed(j *quest.Journal) {
	progress := map[string]int{"survey": 2, "ferry": 1}
	for slot := range quest.Slots {
		if j.Tracker()[slot] != "" {
			continue
		}
		for _, id := range []string{"pump", "survey", "ferry", "lantern"} {
			if _, ok := j.Quest(id); !ok || j.Slot(id) >= 0 {
				continue
			}
			_ = j.Accept(id)
			if j.Track(id, slot) != nil {
				continue
			}
			if j.Progress(id) == 0 && progress[id] > 0 {
				_ = j.Advance(id, progress[id])
			}
			break
		}
	}
}

// Package playtest keeps the expedition and two practice rooms independent.
package playtest

import (
	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/tuning"
)

type Room int

const (
	Expedition Room = iota
	Platform
	Arena
	Count
)

// Session advances only the visible world. Switching back resumes a run.
type Session struct {
	Current Room
	worlds  [Count]*sim.World
}

func New(t tuning.Tuning, expedition *level.Map) *Session {
	s := &Session{worlds: [Count]*sim.World{
		Expedition: sim.New(t, expedition),
		Platform:   sim.New(t, course()),
		Arena:      sim.New(t, arena()),
	}}
	grantPoint(s.worlds[Arena])
	return s
}

func (s *Session) World() *sim.World { return s.worlds[s.Current] }

func (s *Session) Step(c sim.Command) {
	w := s.World()
	w.Step(c)
	if s.Current == Arena && w.Restarted {
		grantPoint(w)
	}
}

func grantPoint(w *sim.World) {
	w.Progress = sim.Progress{Level: 1, XP: w.Progression.Level1XP,
		SkillPoints: sim.Level1SkillPoints, AttributePoints: sim.Level1AttributePoints}
}

const tile = 16

func room(name string, width int) *level.Map {
	const height = 21
	return &level.Map{File: name, TileSize: tile, W: width, H: height,
		Solid: make([]bool, width*height), Spawn: level.Point{X: 80, Y: 16 * tile}}
}

// Half-open tile spans, from the left edge to the turnaround.
type ledge struct{ left, right, row int }

var courseLedges = []ledge{
	{0, 10, 16}, {13, 20, 16}, {24, 30, 14}, {33, 38, 11},
	{43, 49, 12}, {53, 58, 15}, {61, 65, 12}, {69, 80, 10},
}

// Turnaround is the foot of the flag on the last ledge, in pixels.
func Turnaround() level.Point {
	last := courseLedges[len(courseLedges)-1]
	return level.Point{X: (last.right - 4) * tile, Y: last.row * tile}
}

func course() *level.Map {
	m := room("platform", courseLedges[len(courseLedges)-1].right)
	for _, p := range courseLedges {
		for x := p.left; x < p.right; x++ {
			m.Solid[p.row*m.W+x] = true
		}
	}
	return m
}

func arena() *level.Map {
	m := room("arena", 64)
	for i := m.Spawn.Y / tile * m.W; i < len(m.Solid); i++ {
		m.Solid[i] = true
	}
	m.Areas = []level.Area{{Name: "arena", Rect: level.Rect{W: m.PixelW(), H: m.PixelH()}}}
	for i, x := range []int{300, 520, 720, 768, 816, 864} {
		m.Monsters = append(m.Monsters, level.Monster{ID: i + 1, Kind: level.KindOrdinary, Area: "arena", At: level.Point{X: x, Y: m.Spawn.Y}})
	}
	return m
}

// Live returns the expedition's world while the expedition is the visible
// room, and nil in a practice room. The Skills tab reads it: practice
// progress never reaches the expedition's, and the practice rooms keep the
// study's sample skills.
func (s *Session) Live() *sim.World {
	if s.Current != Expedition {
		return nil
	}
	return s.worlds[Expedition]
}

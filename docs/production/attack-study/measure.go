//go:build ignore

// Reproduce the Palm Wave figure and compare it with the playable trial.
// Run with go run docs/production/attack-study/measure.go from the project root.
package main

import (
	"encoding/json"
	"fmt"
	"image"

	"arcanesteampunk/docs/art"
	"arcanesteampunk/docs/art/studies/palm-pressure"
	"arcanesteampunk/internal/creatureview"
	"arcanesteampunk/internal/hud"
	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/travellerframes"
	"arcanesteampunk/internal/travellerview"
	"arcanesteampunk/internal/tuning"
)

type study struct {
	tuning                         tuning.Tuning
	atlas                          *travellerframes.Atlas
	wave, pulse, patrol, reactions image.Image
}

func check(err error) {
	if err != nil {
		panic(err)
	}
}

// Count shared nontransparent pixels at native resolution, excluding hit sparks.
// dx is the distance from the wave's anchor to the target after pixel rounding.
func overlap(sheet image.Image, cell int, wave image.Image, rect image.Rectangle, off image.Point, dx, dir int) int {
	if rect.Empty() {
		return 0
	}
	count := 0
	for y := 0; y < creatureview.CellH; y++ {
		for x := 0; x < creatureview.CellW; x++ {
			_, _, _, a := sheet.At(cell*creatureview.CellW+x, y).RGBA()
			if a == 0 {
				continue
			}
			u := dx + x - creatureview.AnchorX
			if dir < 0 {
				u = -u - 1
			}
			point := rect.Min.Add(image.Pt(u-off.X, y-creatureview.AnchorY-off.Y))
			if point.In(rect) {
				if _, _, _, b := wave.At(point.X, point.Y).RGBA(); b > 0 {
					count++
				}
			}
		}
	}
	return count
}

type result struct {
	hit  bool
	peak [3]int    // original, original fixed at release, trial
	at   [2]int    // original and trial on the damage check
	rows [][10]int // only for the two pinned examples in palm-wave.html
}

func (s study) arena(sk sim.Skill, dir, heading, gap int) *sim.World {
	room := &level.Map{W: 60, H: 21, TileSize: 16, Solid: make([]bool, 60*21),
		Spawn: level.Point{X: 320, Y: 256}, Areas: []level.Area{{Name: "bank", Rect: level.Rect{W: 960, H: 336}}},
		Monsters: []level.Monster{{ID: 1, Kind: level.KindOrdinary, Area: "bank", At: level.Point{X: 500, Y: 256}}}}
	for i := 60 * 16; i < len(room.Solid); i++ {
		room.Solid[i] = true
	}
	w := sim.New(s.tuning, room)
	w.Progress.Skill = sk
	w.Player.Facing = dir
	m := &w.Monsters[0]
	m.X = w.Player.X + dir*((w.Body.Width+m.Body.Width)/2+gap)
	if heading == 0 {
		m.MinX, m.MaxX = m.X, m.X
	} else {
		m.Dir = dir * heading
	}
	return w
}

// Heading is relative to the player. Zero pins the patrol to one point.
// Gap is in simulation units from the player's front to the near edge.
func (s study) run(dir, heading, gap int, stop bool) result {
	w := s.arena(sim.Sweep, dir, heading, gap)
	m := &w.Monsters[0]
	a, h := travellerview.New(s.atlas, w), creatureview.New(w)
	var r result
	release := 0
	for tick := 0; tick <= 20; tick++ {
		c := sim.Command{Move: dir, Skill: tick == 0}
		if stop && tick > 8 {
			c.Move = 0
		}
		w.Step(c)
		a.Observe(w, c)
		h.Observe(w)
		px, mx := hud.Pixels(w.Player.X), hud.Pixels(m.X)
		if tick == 8 {
			if w.AttackPhase() != sim.AttackImpact {
				panic("the impact tick changed")
			}
			release, r.hit = px, w.Player.Swing.Hit
		}
		fx, p := a.Effect()
		if fx != &travellerframes.Palm || m.Y != w.Player.Y {
			panic("expected a level Palm Wave trace")
		}
		cell, revision := h.Drawing(0)
		sheet := s.reactions
		if !revision {
			cell, sheet = h.Pose(0).Frame, s.patrol
		}
		off := image.Pt(fx.OffX, fx.OffY)
		shared := overlap(sheet, cell, s.wave, fx.Rect(p), off, mx-px, dir)
		rect, offset := palm.Wave(tick - 8)
		pulse := overlap(sheet, cell, s.pulse, rect, offset, mx-release, dir)
		if tick == 8 {
			r.at = [2]int{shared, pulse}
		}
		if tick > 8 {
			r.peak[0] = max(r.peak[0], shared)
			r.peak[1] = max(r.peak[1], overlap(sheet, cell, s.wave, fx.Rect(p), off, mx-release, dir))
			r.peak[2] = max(r.peak[2], pulse)
		}
		if heading == 0 {
			b := a.Body(travellerview.Spring)
			if !revision || b.Sheet != "combat-layers" || b.Count != 3 {
				panic("figure sheet changed")
			}
			flash := -1
			if f := a.Flashes(); len(f) > 0 {
				flash = f[0].Frame
				if f[0].X != m.X || f[0].Y != m.Y-8*sim.Unit || s.atlas.Rect(flash).Min != image.Pt(flash%8*64, flash/8*64) {
					panic("figure flash layout changed")
				}
			}
			r.rows = append(r.rows, [10]int{b.Cells[0], b.Cells[1], b.Cells[2], cell, mx - px, p, flash, m.HP, shared, px - w.Map.Spawn.X})
		}
	}
	return r
}

// Use a single durable target to separate resource limits from travel time.
func (s study) cadence(sk sim.Skill) {
	w := s.arena(sk, 1, 0, 20*sim.Unit)
	w.Monsters[0].HP = 100000
	a := travellerview.New(s.atlas, w)
	ready, last := -1, -1
	for tick := range 60 {
		c := sim.Command{Attack: tick == 0 && sk == sim.NoSkill, Skill: tick == 0 && sk != sim.NoSkill}
		w.Step(c)
		a.Observe(w, c)
		if ready < 0 && w.SwingRecovered() {
			ready = tick + 1
		}
		if a.Reaction() != travellerview.ReactNone {
			last = tick
		}
	}
	if ready < 1 || !w.Player.Swing.Hit {
		panic("expected one recovered hit")
	}
	fmt.Printf("%s next attack=%d last stationary combat pose=%d\n", sk, ready, last)
	if sk == sim.NoSkill {
		return
	}
	w = s.arena(sk, 1, 0, 20*sim.Unit)
	w.Monsters[0].HP = 100000
	for tick := range 900 {
		tap := tick%ready == 0
		w.Step(sim.Command{Skill: tap})
		if tap && !w.Player.Swing.Active {
			if w.Player.MP >= w.SkillBody(sk).MPCost {
				panic("unexplained rejection")
			}
			fmt.Printf("  uses=%d first low MP tick=%d MP left=%d\n", tick/ready, tick, w.Player.MP)
			return
		}
		if tap && w.Player.Swing.Tick != 0 || w.AttackPhase() == sim.AttackImpact && !w.Player.Swing.Hit {
			panic("expected successive hits")
		}
	}
	fmt.Println("  no rejection in 15 seconds")
}

type tally struct {
	total  int
	counts [6][3]int
}

func (t *tally) add(moving, stopped result) {
	if stopped.hit != moving.hit {
		panic("control changed the outcome")
	}
	t.total++
	for i, peak := range []int{moving.peak[0], stopped.peak[0], moving.peak[1], moving.peak[2], moving.at[0], moving.at[1]} {
		for j, threshold := range []int{1, 10, 20} {
			if peak >= threshold {
				t.counts[i][j]++
			}
		}
	}
}

func main() {
	var s study
	var err error
	s.tuning, err = tuning.Default()
	check(err)
	s.atlas, _, err = travellerframes.Load()
	check(err)
	_, s.wave, err = travellerframes.LoadEffects()
	check(err)
	s.pulse, err = palm.Load()
	check(err)
	s.patrol, err = creatureview.Sheet(level.KindOrdinary)
	check(err)
	s.reactions, err = art.MotionSheet("ordinary", 44, 1)
	check(err)
	for _, entry := range []int{8, 9} {
		gap := s.tuning.Skills.Sweep.ReachPx*sim.Unit + entry*s.tuning.Player.WalkSpeed
		rows, err := json.Marshal(s.run(1, 0, gap, false).rows)
		check(err)
		fmt.Printf("Figure %d %s\n", entry, rows)
	}
	totals := map[bool]*tally{true: {}, false: {}}
	for _, dir := range []int{-1, 1} {
		for _, heading := range []int{-1, 1} {
			for gap := 64; gap <= 104; gap++ {
				moving := s.run(dir, heading, gap*sim.Unit, false)
				totals[moving.hit].add(moving, s.run(dir, heading, gap*sim.Unit, true))
			}
		}
	}
	for _, hit := range []bool{false, true} {
		t := totals[hit]
		fmt.Printf("Hit=%t cases=%d  moving=%v  stop=%v  fixed=%v\n", hit, t.total, t.counts[0], t.counts[1], t.counts[2])
		fmt.Printf("  tick 8 original=%v trial=%v  ticks 9-20 trial=%v\n", t.counts[4], t.counts[5], t.counts[3])
	}
	for _, sk := range []sim.Skill{sim.NoSkill, sim.HeavyStrike, sim.Sweep} {
		s.cadence(sk)
	}
}

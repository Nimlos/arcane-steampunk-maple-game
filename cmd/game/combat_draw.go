//go:build combatstudy

package main

import (
	"image"

	"github.com/hajimehoshi/ebiten/v2"

	"arcanesteampunk/docs/art/studies/brass-disc"
	"arcanesteampunk/docs/art/studies/palm-pressure"
	"arcanesteampunk/docs/art/studies/strike-pressure"
	"arcanesteampunk/internal/hud"
	"arcanesteampunk/internal/playtest"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/travellerview"
	"arcanesteampunk/spikes/02-combat"
)

// Projectile hits can be a tick apart. Keep an individual flash clock for
// each, including when a basic swing is playing its own flash.
type discSpark struct {
	flash    travellerview.Flash
	dir, age int
}

func (g *attackStudy) observeDisc() {
	d := &g.round.Disc
	if !d.Flying || d.Turned {
		g.trailSteps = 0
	}
	if d.Flying {
		g.trail[2], g.trail[1] = g.trail[1], g.trail[0]
		g.trail[0] = image.Pt(pixels(d.X), pixels(d.Y))
		g.trailSteps = min(g.trailSteps+1, len(g.trail))
	}
	active := g.sparks[:0]
	for _, s := range g.sparks {
		s.age++
		if frame, done := g.look.atlas.Pose(g.impact, s.age); !done {
			s.flash.Frame = frame
			active = append(active, s)
		}
	}
	for _, hit := range d.Hits {
		f := travellerview.Flash{Frame: g.impact.First, X: hit.X, Y: hit.Y}
		active = append(active, discSpark{flash: f, dir: d.Dir})
	}
	g.sparks = active
}

func (g *attackStudy) Draw(screen *ebiten.Image) {
	w := g.round.World
	f := hud.Build(w)
	cam := image.Pt(f.CamX, f.CamY)
	feet := image.Pt(pixels(w.Player.X), pixels(w.Player.Y)).Sub(cam)
	world := screen.SubImage(hud.World).(*ebiten.Image)
	g.look.scene.draw(world, cam.X, cam.Y)
	g.look.drawMonsters(world, playtest.Expedition, w, cam)
	a := g.look.anims[playtest.Expedition]
	g.look.drawPose(world, a, feet, travellerview.Spring)
	if g.round.Move == combat.Disc {
		g.drawDisc(world, feet, cam)
	} else if !g.original && g.effects > 0 {
		g.drawPressure(world, feet, cam)
	}
	g.look.drawFlashes(world, a, cam)
	for _, s := range g.sparks {
		g.look.drawFlash(world, s.flash, s.dir, cam)
	}
	if g.round.Setup == combat.Hunt {
		placeFieldBars(w, f)
	}
	for _, m := range f.Monsters {
		if g.round.Setup != combat.Hunt {
			// Keep the bridge drills' health bars clear of low attacks.
			// An anchored bar in the rail also leaves the disc visible.
			target := &w.Monsters[m.Index]
			x, y := pixels(target.X)-cam.X, pixels(target.Y)-cam.Y+6
			half := pixels(target.Body.Width)/2 - 1
			m.Rect = image.Rect(x-half, y, x+half, y+5)
			m.Fill = hud.Fill(m.HP, m.MaxHP, m.Rect.Dx()-2)
		}
		drawBar(world, m.Bar)
	}
	if g.bounds {
		g.drawReach(world, f, cam)
	}
	g.drawStudyHUD(blockout{dst: screen})
}

func (g *attackStudy) drawPressure(dst *ebiten.Image, feet, cam image.Point) {
	r := g.round
	c := r.Cast
	if c.Dir == 0 {
		return
	}
	var rect image.Rectangle
	var off image.Point
	at := feet
	switch {
	case !c.Released:
		if g.look.anims[playtest.Expedition].Reaction() == travellerview.ReactHurt {
			return
		}
		if r.Move == combat.Heavy {
			rect, off = heavy.Windup(c.Tick)
		} else {
			rect, off = palm.Windup(c.Tick)
		}
	case r.Move == combat.Heavy && c.Hits > 0:
		at = c.Struck.Sub(cam)
		rect, off = heavy.Impact(c.Tick - c.Release)
	case r.Move == combat.Palm:
		at = c.Origin.Sub(cam)
		rect, off = palm.Wave(c.Tick - c.Release)
	}
	if rect.Empty() {
		return
	}
	op := &ebiten.DrawImageOptions{}
	op.GeoM.Translate(float64(off.X), float64(off.Y))
	op.GeoM.Scale(float64(c.Dir), 1)
	op.GeoM.Translate(float64(at.X), float64(at.Y))
	op.ColorScale.ScaleAlpha(float32(g.effects) / 100)
	dst.DrawImage(g.strips[r.Move].SubImage(rect).(*ebiten.Image), op)
}

func (g *attackStudy) drawDisc(dst *ebiten.Image, feet, cam image.Point) {
	c, d := g.round.Cast, &g.round.Disc
	pos, dir := image.Pt(pixels(d.X), pixels(d.Y)).Sub(cam), d.Dir
	if !d.Flying {
		if c.Released || c.Dir == 0 || g.look.anims[playtest.Expedition].Reaction() != travellerview.ReactPalm {
			return
		}
		grip := disc.Grip(c.Tick)
		dir = c.Dir
		pos = feet.Add(image.Pt(grip.X*dir, grip.Y))
	}
	if g.effects > 0 {
		for i := g.trailSteps - 1; i > 0; i-- {
			at := g.trail[i].Sub(cam)
			rect := disc.Wake(i, d.Returning)
			op := &ebiten.DrawImageOptions{}
			op.GeoM.Translate(float64(-rect.Dx()/2), float64(-rect.Dy()/2))
			op.GeoM.Scale(float64(dir), 1)
			op.GeoM.Translate(float64(at.X), float64(at.Y))
			op.ColorScale.ScaleAlpha(float32(g.effects) / float32(100*i))
			dst.DrawImage(g.strips[combat.Disc].SubImage(rect).(*ebiten.Image), op)
		}
	}
	rect := disc.Frame(c.Tick, dir, d.Returning)
	op := &ebiten.DrawImageOptions{}
	op.GeoM.Translate(float64(pos.X-rect.Dx()/2), float64(pos.Y-rect.Dy()/2))
	dst.DrawImage(g.strips[combat.Disc].SubImage(rect).(*ebiten.Image), op)
}

func (g *attackStudy) drawReach(dst *ebiten.Image, f hud.Frame, cam image.Point) {
	box := func(l, t, r, b int) image.Rectangle {
		return image.Rect(pixels(l), pixels(t), pixels(r), pixels(b)).Sub(cam)
	}
	w := g.round.World
	outline(dst, box(w.Bounds()), pigment(ivory))
	for i := range w.Monsters {
		if m := &w.Monsters[i]; !m.Removed {
			outline(dst, box(m.Bounds()), pigment(mint))
		}
	}
	if !f.Cue.Box.Empty() && (g.round.Move != combat.Disc || w.Player.Swing.Skill == sim.NoSkill) {
		tint := copper
		if w.AttackPhase() == sim.AttackImpact {
			tint = gold
		}
		outline(dst, f.Cue.Box, pigment(tint))
	}
	if d := g.round.Disc; d.Flying {
		const r = sim.DiscRadius
		outline(dst, box(d.X-r, d.Y-r, d.X+r, d.Y+r), pigment(gold))
	}
}

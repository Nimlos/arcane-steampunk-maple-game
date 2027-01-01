package main

import (
	"fmt"
	"image"
	"math"

	"arcanesteampunk/internal/hud"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/spikes/drop-the-keel/trial"

	"github.com/hajimehoshi/ebiten/v2"
)

type contact struct {
	x, y, life int
	heavy      bool
}
type effects struct {
	running                                      bool
	walk, block, ward, wardDir, flash, turn      int
	caught, bonus, rejected                      int
	hits                                         []contact
	quakeX, quakeY, forward, backward, dir, life int
	notice                                       string
	noticeTicks                                  int
}

func (f *effects) say(text string, ticks int) { f.notice, f.noticeTicks = text, ticks }

func (g *game) animate(before int) {
	f, p, k := &g.fx, &g.World.Player, &g.Kit
	e := k.Events
	f.flash = max(0, f.flash-1)
	f.block = max(0, f.block-1)
	f.life = max(0, f.life-1)
	f.turn = max(0, f.turn-1)
	f.ward = max(0, f.ward-1)
	f.noticeTicks = max(0, f.noticeTicks-1)
	f.caught = max(0, f.caught-1)
	f.rejected = max(0, f.rejected-1)
	if e.Denied != 0 && e.Denied != sim.VanguardBusy {
		f.rejected = 40
	}
	if e.Caught || k.Action != 0 && k.Age == 0 {
		f.rejected = 0
		f.noticeTicks = 0
	}
	f.running = p.Grounded && before != p.X
	if f.running {
		delta := p.X - before
		f.walk += max(delta, -delta)
	} else {
		f.walk = 0
	}
	live := f.hits[:0]
	for _, h := range f.hits {
		h.life--
		if h.life > 0 {
			live = append(live, h)
		}
	}
	f.hits = live
	for _, h := range e.Hits {
		f.hits = append(f.hits, contact{hud.Pixels(h.X), hud.Pixels(h.Y), 12, k.Heavy || k.Action == sim.Deadweight})
	}
	if k.Action == sim.Deadweight && k.Age == sim.Deadweight.Timing().Impact && p.Grounded {
		f.quakeX, f.quakeY, f.dir, f.life = hud.Pixels(p.X), hud.Pixels(p.Y), k.Dir, 24
		f.forward, f.backward = k.QuakeReach(g.World, k.Dir), 0
		if k.Heavy {
			f.backward = k.QuakeReach(g.World, -k.Dir)
		}
	}
	if e.Feathered {
		f.turn = 16
	}
	if e.Blocked > 0 {
		if e.Guarded {
			f.block = 12
		} else {
			f.ward, f.wardDir = 12, k.SlabDir
		}
	}
	if g.World.HitBy >= 0 {
		f.flash = 11
	}
	switch {
	case e.Caught:
		f.caught, f.bonus = 42, e.Refunded
		f.say("Weight stored", 37)
	case e.Blocked > 0 && e.Guarded:
		f.say("Blocked    ·    Catch it later", 52)
	case e.Blocked > 0:
		f.say("Breakwater held", 34)
	case g.World.HitBy >= 0:
		f.say("Hit    ·    Watch the raised claw", 44)
	case e.Denied == sim.VanguardGround:
		f.say("Plant your boots first", 43)
	case e.Denied == sim.VanguardEmpty:
		f.say("Catch a blow first", 45)
	case e.Denied == sim.VanguardCooldown:
		f.say("Still cooling", 30)
	case e.Denied == sim.VanguardMana:
		f.say("Low MP    ·    Try a free strike", 40)
	case e.Denied == sim.VanguardLocked:
		f.say("Full kit only", 45)
	case e.Vented:
		f.say("Lift returned to the sword", 46)
	case k.Heavy && k.Action == sim.KeelCut && k.Age == sim.KeelReturn && len(e.Hits) > 0:
		f.say("Double impact", 56)
	case f.life == 24 && f.backward != 0:
		left, right := false, false
		for _, h := range e.Hits {
			left = left || h.X < p.X
			right = right || h.X >= p.X
		}
		if left && right {
			f.say("Both sides", 41)
		}
	case e.Feathered:
		f.say("Feather Edge    ·    Early turn", 43)
	}
}

func (g *game) earth(d *ebiten.Image, cam int) {
	f := &g.fx
	if f.life == 0 {
		return
	}
	pose := (24 - f.life) / 3
	// The first frame always describes the true active line, even with
	// decorative effects disabled. No moving continuation can damage.
	for _, side := range []struct{ dir, n int }{{f.dir, f.forward}, {-f.dir, f.backward}} {
		if side.n == 0 {
			continue
		}
		n := side.n
		x, y := f.quakeX-cam, f.quakeY
		if g.detail == 2 {
			if pose == 0 {
				rect(d, min(x, x+side.dir*n), y-2, n, 2, gold)
			}
			continue
		}
		im := g.quake[pose].SubImage(image.Rect(0, 0, n, 64)).(*ebiten.Image)
		alpha := float32(1)
		if g.detail == 1 {
			alpha = .56
		}
		sprite(d, im, x, y, 0, 52, side.dir, alpha)
	}
}

// A short crescent recedes with the blade. It shows the release on empty
// swings too. Stars and fragments belong only to a confirmed impact.
func (g *game) arc(d *ebiten.Image, x, y int) {
	if g.detail == 2 {
		return
	}
	k, s := &g.Kit, g.World.Player.Swing
	age, dir := k.Age, k.Dir
	if s.Active {
		age, dir = s.Tick, s.Dir
	} else if k.Action != sim.KeelCut {
		return
	}
	if age >= 16 && k.Heavy {
		age -= 10
	}
	if age < 6 || age > 13 {
		return
	}
	from := max(0, (age-8)*9)
	end := min(50, (age-5)*20)
	weight := 2
	if k.Heavy {
		weight = 4
	}
	if g.detail == 1 {
		weight = 1
	}
	for i := from; i < end; i++ {
		a := float64(i-40) * .041
		xx := x + dir*int(math.Cos(a)*62)
		yy := y - 22 + int(math.Sin(a)*37)
		w := 1 + (i-from)*weight/max(1, end-from)
		rect(d, xx-w, yy, w*2, 2, plum)
		rect(d, xx-w+1, yy, w, 1, lilac)
		if i > from+8 {
			rect(d, xx, yy, 1, 1, cream)
		}
	}
}

func (g *game) shield(d *ebiten.Image, x, y int) {
	k, f := &g.Kit, &g.fx
	if k.Slab == 0 && f.ward == 0 {
		return
	}
	dir, pose := k.SlabDir, 4+((120-k.SlabTicks)/6)%4
	if k.Slab == 2 {
		pose += 4
	}
	if age := 120 - k.SlabTicks; age < 8 {
		pose = age / 2
	}
	if k.Slab == 0 {
		dir, pose = f.wardDir, 12+(12-f.ward)/3
	}
	sprite(d, g.ward[pose], x+dir*35, y, 20, 56, dir, 1)
}

func (g *game) sparks(d *ebiten.Image, cam, x, y int) {
	f := &g.fx
	if f.flash > 0 {
		rect(d, x-12, y-56, 24, 2, coral)
	}
	if f.turn > 0 {
		for i := 0; i < 3; i++ {
			xx := x - g.World.Player.Facing*(5+i*6)
			rect(d, xx, y-2-i*2, f.turn/2, 1, mint)
		}
	}
	if f.block > 0 {
		burst(d, x+g.Kit.GuardDir*24, y-19, 12-f.block, mint, g.detail)
	}
	if f.ward > 0 && g.Kit.Slab > 0 {
		burst(d, x+f.wardDir*38, y-23, 12-f.ward, gold, g.detail)
	}
	if f.caught > 0 && f.bonus > 0 {
		// At the heel, clear of the incoming claw and its timing bar.
		xx := max(29, min(611, x))
		rect(d, xx-27, y+7, 54, 18, ink)
		g.center(d, xx, y+8, 13, sky, fmt.Sprintf("+%d MP", f.bonus))
	}
	if g.Kit.Weight > 0 {
		// Keep a shape cue at the boots even with decorative effects off.
		for _, sign := range [...]int{-1, 1} {
			xx := x + sign*16
			diamond(d, xx, y-4, 4, ink)
			diamond(d, xx, y-4, 3, plum)
			diamond(d, xx, y-4, 1, cream)
			if g.detail == 0 && f.caught > 24 {
				t := 42 - f.caught
				rect(d, xx+sign*t-1, y-2, 4, 1, lilac)
				rect(d, xx+sign*t, y-1-t/2, 2, 2, cream)
			}
		}
	}
	for _, h := range f.hits {
		c := gold
		if h.heavy {
			c = lilac
		}
		burst(d, h.x-cam, h.y, 12-h.life, c, g.detail)
	}
}

func burst(d *ebiten.Image, x, y, t, c, detail int) {
	if t < 4 {
		w := 5 - t
		rect(d, x-w, y-w, 2*w, 2*w, cream)
		rect(d, x-2*w, y-1, 4*w, 2, c)
		rect(d, x-1, y-2*w, 2, 4*w, c)
	}
	if detail == 2 {
		return
	}
	for i, dir := range [...][2]int{{-2, -1}, {1, -2}, {2, -1}, {-1, -1}, {1, 0}, {-1, 0}, {0, -2}, {1, -1}} {
		if detail == 1 && i >= 3 {
			break
		}
		u, v := dir[0], dir[1]
		l := 1 + (11-t)/4
		for j := 0; j < l; j++ {
			a := 3 + t + j
			rect(d, x+u*a, y+v*a+t*t/21, 2, 1, c)
		}
	}
}

func (g *game) warning(d *ebiten.Image, x, y int, c trial.Claw, tough, guard bool) {
	// Mark the final catch window in both position and colour.
	tone := coral
	if c.Catchable() {
		tone = mint
	}
	y -= 4
	rect(d, x-23, y, 46, 9, ink)
	rect(d, x-21, y+2, 42, 5, rail)
	notch := x + 21 - sim.CatchWindow
	rect(d, notch, y+2, sim.CatchWindow, 5, plum)
	rect(d, x-21, y+2, max(1, c.Age), 5, tone)
	rect(d, notch, y-1, 2, 11, cream)
	if tough {
		for _, s := range []int{-1, 1} {
			diamond(d, x+23*s, y+4, 5, ink)
			diamond(d, x+23*s, y+4, 3, gold)
			diamond(d, x+23*s, y+4, 1, panelBlue)
		}
	}
	for i := 0; i < 4; i++ {
		rect(d, x-3+i, y+9+i, 7-2*i, 1, tone)
	}
	if guard {
		rect(d, x-10, y-16, 20, 17, ink)
		g.center(d, x, y-16, 14, mint, g.key("G", "R"))
	}
}

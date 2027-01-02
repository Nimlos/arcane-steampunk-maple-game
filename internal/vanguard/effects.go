package vanguard

import (
	"fmt"
	"image"

	"arcanesteampunk/internal/hud"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/vanguard/trial"

	"github.com/hajimehoshi/ebiten/v2"
)

type contact struct {
	x, y, dir, life int
	heavy           bool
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

func (g *Game) animate(before int) {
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
		// Deadweight can strike both sides. A turn after impact must
		// leave each spray travelling away from the original contact.
		dir := 1
		if h.X < p.X {
			dir = -1
		}
		f.hits = append(f.hits, contact{
			x: hud.Pixels(h.X), y: hud.Pixels(h.Y), dir: dir, life: 12,
			heavy: k.Heavy || k.Action == sim.Deadweight,
		})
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

const (
	quakeWidth = 112
	bankWidth  = 84
)

// Keep the outer slab whole and trim the shallow crack at the heel.
// The full break occupies the last 78 pixels, the smaller one the
// last 42. On a shorter ledge use just the crack in the first 41.
func quakeWindow(reach int) (offset int, bank bool) {
	switch {
	case reach >= 78:
		return quakeWidth - reach, false
	case reach >= 42:
		return bankWidth - reach, true
	default:
		return 0, true
	}
}

func (g *Game) earth(d *ebiten.Image, cam int) {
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
		offset, bank := quakeWindow(n)
		strip := g.quake
		if bank {
			strip = g.bankQuake
		}
		im := strip[pose].SubImage(image.Rect(offset, 0, offset+n, 64)).(*ebiten.Image)
		alpha := float32(1)
		if g.detail == 1 {
			alpha = .56
		}
		sprite(d, im, x, y, 0, 52, side.dir, alpha)
	}
}

// First frame of each tag in edge.lua, zero-based here. The three
// contact strips include their four-frame cores after each spray.
const (
	cutWake     = 0
	heavyWake   = 8
	returnWake  = 16
	strikeSpark = 24
	crushSpark  = 34
	catchSpark  = 44
	ballastWake = 54
	featherWake = 60
	thrustWake  = 64
)

// Release starts two ticks before contact, including on an empty swing.
func wakeFrame(age int, heavy bool) (int, bool) {
	first := cutWake
	start := sim.KeelCut.Timing().Impact - 2
	if heavy {
		first = heavyWake
		if age >= sim.KeelReturn-2 {
			first, start = returnWake, sim.KeelReturn-2
		}
	}
	elapsed := age - start
	return first + elapsed, elapsed >= 0 && elapsed < 8
}

// The standalone study uses a dimmer middle step than the trip's 50%.
func (g *Game) effectLevel() int {
	if g.standalone && g.detail == 1 {
		return 35
	}
	return 100 - 50*g.detail
}

func (g *Game) flourish(d *ebiten.Image, pose, x, y, ax, ay, dir int) {
	if g.detail == 2 {
		return
	}
	alpha := float32(g.effectLevel()) / 100
	sprite(d, g.edge[pose], x, y, ax, ay, dir, alpha)
}

func (g *Game) wake(d *ebiten.Image, x, y int) {
	k, s := &g.Kit, g.World.Player.Swing
	if k.Action == sim.LiftStep {
		start := sim.LiftStep.Timing().Impact
		if !k.Heavy && k.Age >= start && k.Age < sim.LiftStepEnd {
			g.flourish(d, thrustWake+(k.Age-start)/2, x, y, 80, 84, k.Dir)
		}
		return
	}
	age, dir := k.Age, k.Dir
	if s.Active {
		age, dir = s.Tick, s.Dir
	} else if k.Action != sim.KeelCut {
		return
	}
	if pose, ok := wakeFrame(age, k.Heavy); ok {
		g.flourish(d, pose, x, y, 8, 84, dir)
	}
}

func (g *Game) shield(d *ebiten.Image, x, y int) {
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

func (g *Game) sparks(d *ebiten.Image, cam, x, y int) {
	f := &g.fx
	if f.flash > 0 {
		rect(d, x-12, y-56, 24, 2, coral)
	}
	if f.turn > 0 {
		dir := -g.World.Player.Facing
		sprite(d, g.edge[featherWake+(16-f.turn)/4], x+dir*5, y-2, 48, 48, dir, 1)
	}
	if f.block > 0 {
		g.burst(d, x+g.Kit.GuardDir*24, y-19, g.Kit.GuardDir, 12-f.block, catchSpark)
	}
	if f.ward > 0 && g.Kit.Slab > 0 {
		g.burst(d, x+f.wardDir*38, y-23, f.wardDir, 12-f.ward, strikeSpark)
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
			if g.detail == 0 && f.caught > 24 {
				sprite(d, g.edge[ballastWake+(42-f.caught)/3], xx, y-4, 48, 48, sign, 1)
			}
			diamond(d, xx, y-4, 4, ink)
			diamond(d, xx, y-4, 3, plum)
			diamond(d, xx, y-4, 1, cream)
		}
	}
	for _, h := range f.hits {
		first := strikeSpark
		if h.heavy {
			first = crushSpark
		}
		g.burst(d, h.x-cam, h.y, h.dir, 12-h.life, first)
	}
}

func (g *Game) burst(d *ebiten.Image, x, y, dir, age, first int) {
	// Each contact in edge.lua has six two-tick sprays, followed by
	// four one-tick cores. Keep the core visible at every effects level.
	g.flourish(d, first+age/2, x, y, 48, 48, dir)
	if age < 4 {
		sprite(d, g.edge[first+6+age], x, y, 48, 48, dir, 1)
	}
}

func (g *Game) warning(d *ebiten.Image, x, y int, c trial.Claw, tough, guard bool) {
	// Mark the final catch window in both position and colour.
	tone := coral
	if c.Catchable() {
		tone = mint
	}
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

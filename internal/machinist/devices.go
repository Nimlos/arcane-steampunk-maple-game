package machinist

import (
	"bytes"
	"fmt"
	"image"
	"image/png"

	"arcanesteampunk/docs/art"
	"arcanesteampunk/internal/hud"
	"arcanesteampunk/internal/sim"
	"github.com/hajimehoshi/ebiten/v2"
)

type mechanisms struct {
	wheel, pod, plumb, crab, press, jaw, impact *ebiten.Image
	exchange, implosion, bubble, tooth          *ebiten.Image
}

func (m *mechanisms) load() error {
	for _, sheet := range []struct {
		name string
		w, h int
		dst  **ebiten.Image
	}{
		{"exchange", 3840, 96, &m.exchange},
		{"implosion", 3840, 96, &m.implosion},
		{"bubble", 512, 64, &m.bubble},
		{"tooth", 96, 16, &m.tooth},
		{"wheel", 512, 32, &m.wheel},
		{"plumb", 16, 16, &m.plumb},
		{"pod", 256, 32, &m.pod},
		{"crab", 15 * 208, 96, &m.crab},
		{"press", 40, 48, &m.press},
		{"jaw", 320, 40, &m.jaw},
		{"impact", 240, 40, &m.impact},
	} {
		b, err := art.Machinist.ReadFile("studies/machinist-" + sheet.name + ".png")
		if err != nil {
			return err
		}
		img, err := png.Decode(bytes.NewReader(b))
		if err != nil {
			return err
		}
		if img.Bounds() != image.Rect(0, 0, sheet.w, sheet.h) {
			return fmt.Errorf("unexpected %s dimensions %v", sheet.name, img.Bounds())
		}
		*sheet.dst = ebiten.NewImageFromImage(img)
	}
	return nil
}

func frame(d, strip *ebiten.Image, w, i, x, y int) {
	drawFrame(d, strip, w, i, x, y, 100)
}

func drawFrame(d, strip *ebiten.Image, w, i, x, y, opacity int) {
	var op ebiten.DrawImageOptions
	op.ColorScale.ScaleAlpha(float32(opacity) / 100)
	op.GeoM.Translate(float64(x), float64(y))
	d.DrawImage(strip.SubImage(image.Rect(i*w, 0, (i+1)*w, strip.Bounds().Dy())).(*ebiten.Image), &op)
}

type effects struct {
	copperReturn
	crab, shock, swap, burst, tooth, fracture int
	swapX, swapY, fractureDir                 int
	launch                                    crabLaunch
	crabHit                                   bool
	flashes                                   []sim.SwingHit
	flash                                     int
}

func (f *effects) observe(g *Game) {
	f.copperReturn.observe(g)
	for _, p := range []*int{&f.crab, &f.shock, &f.swap, &f.burst, &f.tooth, &f.fracture, &f.flash} {
		*p = max(0, *p-1)
	}
	k := &g.Kit
	if k.Assembly.Held > 0 {
		// Track the wearer's back during the hold. Freeze this pose on
		// release, even if the wearer turns or keeps running.
		p := &g.World.Player
		f.launch = shoulder(hud.Pixels(p.X), hud.Pixels(p.Y), p.Facing, k.Assembly.Held)
	}
	if k.Assembly.Built {
		f.crab = assemblyTicks
		f.crabHit = false
	}
	if len(k.Assembly.Hits) > 0 {
		f.crabHit = true
		f.flashes, f.flash = k.Assembly.Hits, impactTicks
	}
	if k.Wheel.Shock {
		f.shock = 14
	}
	if k.Wheel.Swapped {
		f.swap, f.swapX, f.swapY = 12, g.World.Player.X, g.World.Player.Y
	}
	if k.Grenade.Burst {
		f.burst = collapseTicks
	}
	if k.Bubble.Absorbed > 0 {
		f.fracture, f.fractureDir = 12, g.World.Player.Facing
	}
	if k.Refunded > 0 {
		f.tooth = 18
	}
	if s := g.Snap.Close; s != nil && len(s.Hits) > 0 {
		f.flashes = s.Hits
		f.flash = impactTicks
	}
}

func facingFrame(d, strip *ebiten.Image, size, cel, x, y, dir int) {
	var op ebiten.DrawImageOptions
	op.GeoM.Translate(float64(-size/2), float64(-size/2))
	op.GeoM.Scale(float64(dir), 1)
	op.GeoM.Translate(float64(x), float64(y))
	src := image.Rect(cel*size, 0, (cel+1)*size, size)
	d.DrawImage(strip.SubImage(src).(*ebiten.Image), &op)
}

func trajectory(start, end, remaining, total int) (x, height int) {
	if remaining == 0 {
		return end, 0
	}
	i := total - remaining
	return start + (end-start)*i/total, 14*remaining/total + 120*i*remaining/(total*total)
}

func (g *Game) devices(d *ebiten.Image, cam int) {
	k := &g.Kit
	t := k.Tuning
	if k.Escape {
		age := k.Tick - t.PressTick
		x, y := 264-cam, 272
		if age < 0 {
			for _, dx := range []int{-12, 12} {
				for j := 0; j < 6; j++ {
					rect(d, x+dx-1, y-6-j*13, 3, 7, ink)
					rect(d, x+dx, y-5-j*13, 1, 5, coral)
				}
			}
			rect(d, x-12, y, 24, 3, coral)
		}
		if age < 19 {
			lift := 96
			if age >= -24 && age < 0 {
				lift -= 96 * (24 + age) * (24 + age) / (24 * 24)
			}
			if age >= 0 {
				lift = max(0, age-3) * 10
			}
			frame(d, g.gear.press, 40, 0, x-20, y-48-lift)
		}
	}
	v := &k.Wheel
	wx, wy := hud.Pixels(v.X)-cam, hud.Pixels(v.Y)
	g.gravity(d, cam)
	if g.stacked() {
		g.pod(d, cam)
	}
	g.exchange(d, cam, wx, wy)
	if v.Window+v.Catch > 0 {
		x, h := trajectory(hud.Pixels(v.FromX)-cam, wx, v.Flight, t.Wheel.Flight)
		if v.Flight > 0 {
			// Start at the thrower's height and descend to the landing arc.
			h += (wy - hud.Pixels(v.FromY)) * v.Flight / t.Wheel.Flight
		}
		if g.stacked() {
			h += 10 // clear the open petals below the wheel
		}
		frame(d, g.gear.wheel, 32, (g.tick/2)%8, x-16, wy-30-h)
		if v.Window > 0 {
			_, _, c := g.wheelPrompt()
			rect(d, wx-16, wy, 32, 4, ink)
			rect(d, wx-15, wy+1, 30*v.Window/t.Wheel.Window, 2, c)
		}
	}
	g.drawAssembly(d, cam)
}

func (g *Game) inFrontOfCrab() bool {
	dx := (g.World.Player.X - g.Kit.Assembly.X) / sim.Unit
	dy := (g.World.Player.Y - g.Kit.Assembly.Y) / sim.Unit
	return g.fx.crab > 0 && dx > -48 && dx < 48 && dy > -76 && dy < 32
}

// A swap can leave the wheel directly above a planted grenade.
func (g *Game) stacked() bool {
	w, n := &g.Kit.Wheel, &g.Kit.Grenade
	dx := (w.X - n.X) / sim.Unit
	return w.Catch+w.Window > 0 && w.Flight == 0 && n.Fuse > 0 && w.Y == n.Y && dx > -28 && dx < 28
}

// Draw over boots so a dropped grenade stays visible until the swap.
func (g *Game) pod(d *ebiten.Image, cam int) {
	n, t := &g.Kit.Grenade, g.Kit.Tuning
	if n.Flight+n.Fuse > 0 {
		px, py := n.Position(t.Grenade.Flight)
		x, y := hud.Pixels(px)-cam, hud.Pixels(py)
		// Mark the chosen floor while the grenade is still in the air.
		if n.Flight > 0 && n.FromY != n.Y {
			gx, gy := hud.Pixels(n.X)-cam, hud.Pixels(n.Y)
			rect(d, gx-10, gy, 20, 4, ink)
			rect(d, gx-9, gy+1, 18, 2, violet)
			rect(d, gx-1, gy+1, 2, 2, cream)
		}
		pose := g.tick / 3 % 4
		if n.Fuse > 0 {
			pose = 4 + min(3, (t.Grenade.Fuse-n.Fuse)/3)
			rect(d, x-16, y-66, 32, 5, ink)
			rect(d, x-15, y-65, 30*n.Fuse/t.Grenade.Fuse, 3, violet)
		}
		frame(d, g.gear.pod, 32, pose, x-16, y-24)
	}
}

func (g *Game) impacts(d *ebiten.Image, cam, x, y int) {
	k, f := &g.Kit, &g.fx
	if f.flash > 0 {
		for _, h := range f.flashes {
			frame(d, g.gear.impact, 40, (impactTicks-f.flash)/2, hud.Pixels(h.X)-cam-20, hud.Pixels(h.Y)-20)
		}
	}
	if k.Bubble.HP > 0 {
		facingFrame(d, g.gear.bubble, 64, g.hoverTick/6%4, x, y-24, g.player.Facing())
		rect(d, x-15, y-58, 30, 4, ink)
		rect(d, x-14, y-57, 28*k.Bubble.Ticks/k.Tuning.ShieldTicks, 2, mint)
	}
	if f.fracture > 0 {
		facingFrame(d, g.gear.bubble, 64, 4+(12-f.fracture)/3, x, y-24, f.fractureDir)
	}
	if k.Assembly.Held > 0 {
		rect(d, x-10, y-55, 20*k.Assembly.Held/k.Tuning.Assembly.Hold, 3, gold)
	}
}

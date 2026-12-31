package machinist

import (
	"image"
	"math"

	"arcanesteampunk/internal/hud"
	"github.com/hajimehoshi/ebiten/v2"
)

// Motion II is drawn on a 192 × 96 stage. Its floor is row 86 and
// the two exchange points are 105 pixels apart. Retain the study's
// one-based exposures so timings can be compared with the motion study.
func (g *Game) exchangeCel(d *ebiten.Image, pose int, crop image.Rectangle, x, y int, scale, angle float64) {
	if g.selfEffects == 0 {
		return
	}
	var op ebiten.DrawImageOptions
	op.ColorScale.ScaleAlpha(float32(g.selfEffects) / 100)
	op.GeoM.Translate(float64(crop.Min.X-38), float64(crop.Min.Y-86))
	op.GeoM.Scale(scale, 1)
	op.GeoM.Rotate(angle)
	op.GeoM.Translate(float64(x), float64(y))
	src := crop.Add(image.Pt(192*(pose-1), 0))
	d.DrawImage(g.gear.exchange.SubImage(src).(*ebiten.Image), &op)
}

func (g *Game) exchange(d *ebiten.Image, cam, x, y int) {
	f := &g.fx
	if f.swap > 0 {
		// Freeze both destinations at the swap, even if the player runs on.
		dx, dy := hud.Pixels(f.swapX)-cam-x, hud.Pixels(f.swapY)-y
		if dx != 0 || dy != 0 {
			// Mirror leftward travel before tilting the strands between banks.
			scale := math.Hypot(float64(dx), float64(dy)) / 105
			if dx < 0 {
				dx, dy, scale = -dx, -dy, -scale
			}
			pose := [...]int{10, 11, 12, 12, 12, 13}[(12-f.swap)/2]
			g.exchangeCel(d, pose, image.Rect(0, 0, 192, 96), x, y, scale, math.Atan2(float64(dy), float64(dx)))
		}
	}
	if f.shock > 0 {
		// Only the blow on the wheel makes a shock. Split the drawing
		// above the floor so the single strike sends a wave both ways.
		pose := 14 + (14-f.shock)*6/14
		if pose <= 16 {
			g.exchangeCel(d, pose, image.Rect(0, 0, 192, 66), x, y, 1, 0)
		}
		scale := float64(g.Kit.Tuning.Wheel.Radius) / 96
		for _, sign := range []float64{-1, 1} {
			g.exchangeCel(d, pose, image.Rect(38, 66, 135, 96), x, y, sign*scale, 0)
		}
	}
}

// A live grenade can be triggered early. Start the contraction on the
// burst event and show the one bright release as the last shells arrive.
const collapseTicks = 20

func collapseCel(age, pull int) int {
	if age < pull {
		return 11 + 3*age/pull
	}
	return 14 + 5*(age-pull)/(collapseTicks-pull)
}

func (g *Game) gravity(d *ebiten.Image, cam int) {
	k, f := &g.Kit, &g.fx
	n := &k.Grenade
	gx, gy := hud.Pixels(n.X)-cam, hud.Pixels(n.Y)
	if f.burst > 0 {
		cel := collapseCel(collapseTicks-f.burst, k.Tuning.Grenade.Pull)
		if g.selfEffects > 0 {
			drawFrame(d, g.gear.implosion, 192, cel, gx-125, gy-86, g.selfEffects)
		}
		return
	}
	if n.Fuse == 0 {
		return
	}
	// The wingtips stay on the exact pull boundary. Two currents of
	// suspended mana flow in towards the open petals along each side.
	r := k.Tuning.Grenade.Radius
	for _, side := range []int{-1, 1} {
		x := gx + side*r
		for i := 0; i < 10; i++ {
			xx := x - side*(i*i/10)
			rect(d, xx-1, gy-10+i, 3, 2, 0x40105a)
			rect(d, xx, gy-10+i, 1, 1, 0xffd2ff)
		}
		rect(d, x-2, gy-12, 5, 3, ink)
		rect(d, x-1, gy-11, 3, 1, gold)
		// Keep the boundary and fuse fully visible even with the currents off.
		for j := 0; j < g.selfEffects/50; j++ {
			dist := (g.tick*2 + j*r/2) % r
			height := 9 + dist*(r-dist)*40/(r*r)
			px := x - side*dist
			droplet(d, px, gy-height)
			for i := 1; i < 4; i++ {
				if dist >= i*4 {
					rect(d, px+side*i*4, gy-height, 2, 1, 0xffd2ff)
				}
			}
		}
	}
	rect(d, gx-r, gy+4, 2*r, 3, ink)
	rect(d, gx-r, gy+5, 2*r, 1, violet)
}

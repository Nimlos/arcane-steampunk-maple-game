package machinist

import (
	"fmt"
	"image"

	"arcanesteampunk/internal/hud"
	"github.com/hajimehoshi/ebiten/v2"
)

const (
	copperFlight = 15
	copperPulse  = 14
)

// The refund is paid at the bite. Only the light travels back.
type copperReturn struct {
	bite image.Point // world pixels
	left int
	mp   int
}

func (c *copperReturn) observe(g *Game) {
	if !g.newCopper || !g.Kit.Full {
		*c = copperReturn{}
		return
	}
	c.left = max(0, c.left-1)
	if g.World.Player.MP < c.mp {
		c.left = 0
	}
	c.mp = g.World.Player.MP
	if b := g.Snap.Close; b != nil && g.Kit.Refunded > 0 {
		c.bite = image.Pt(hud.Pixels(b.X), hud.Pixels(b.Y))
		c.left = copperFlight + copperPulse
	}
}

// A quadratic arc clears the returning jaws, then drops behind the hat.
// Sample in quarter ticks so the trail follows the curve even on a long throw.
func copperArc(bite, pack image.Point, dir, t int) image.Point {
	const n = 4 * copperFlight
	// Keep the crest below the mode strip on upper platforms.
	control := image.Pt(pack.X-dir*16, max(42, min(bite.Y, pack.Y)-98))
	u := n - t
	return bite.Mul(u * u).Add(control.Mul(2 * t * u)).Add(pack.Mul(t * t)).Div(n * n)
}

// The same four sparkle cels light the clasp and the MP display together.
func (c copperReturn) pulseCel() int {
	if c.left == 0 || c.left > copperPulse {
		return 0
	}
	return 2 + (copperPulse-c.left)*4/copperPulse
}

func (g *Game) drawCopper(d *ebiten.Image, cam, x, y int) {
	c := g.fx.copperReturn
	if c.left == 0 {
		return
	}
	dir := g.player.Facing()
	if castPose(&g.Snap) != 0 {
		dir = g.Snap.Dir
	}
	pack := shoulder(x, y+g.operator.hip[g.player.Frame()], dir, 1).center
	bite := c.bite.Sub(image.Pt(cam, 0))
	age := copperFlight + copperPulse - c.left
	// The thin end breaks into sparks. Let the last few catch up at the clasp.
	for lag := min(age*4, g.selfEffects/5); lag > 0; lag-- {
		t := age*4 - lag
		if t >= 4*copperFlight || (lag > 8 && lag%4 != 0) {
			continue
		}
		p := copperArc(bite, pack, dir, t)
		switch {
		case lag > 12:
			rect(d, p.X, p.Y, 2, 2, gold)
		case lag > 8:
			rect(d, p.X-2, p.Y, 5, 1, gold)
			rect(d, p.X, p.Y-2, 1, 5, cream)
		default:
			rect(d, p.X-1, p.Y-1, 3, 3, gold)
			rect(d, p.X, p.Y, 1, 1, cream)
		}
	}
	if age < copperFlight {
		p := copperArc(bite, pack, dir, 4*age)
		facingFrame(d, g.gear.tooth, 16, age/3%2, p.X, p.Y, dir)
	} else {
		facingFrame(d, g.gear.tooth, 16, c.pulseCel(), pack.X, pack.Y, dir)
	}
}

func (g *Game) drawMana(d *ebiten.Image, mp int) {
	color := mint
	if cel := g.fx.copperReturn.pulseCel(); cel != 0 {
		if cel < 4 {
			color = gold
		}
		width := min(24, 8*g.fx.copperReturn.left)
		rect(d, 109-width, 309, 2*width, 2, mint)
		frame(d, g.gear.tooth, 16, cel, 137, 292)
	}
	g.label(d, 87, 292, 15, color, fmt.Sprintf("MP  %d", mp))
}

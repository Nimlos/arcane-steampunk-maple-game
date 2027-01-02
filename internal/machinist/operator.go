package machinist

import (
	"fmt"
	"image"

	"arcanesteampunk/internal/appearance"
	"arcanesteampunk/internal/avatar"
	"arcanesteampunk/internal/hud"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/travellerview"
	"github.com/hajimehoshi/ebiten/v2"
)

const (
	operatorFrames = 94 // First Crossing, through the last Hurt pose
	castFrames     = 10
	legStart       = operatorFrames + castFrames
	impactTicks    = 12
)

type operatorArt struct {
	look  *appearance.Look
	poses [legStart + operatorFrames]*ebiten.Image
	hip   [operatorFrames]int
	palm  [legStart]image.Point
}

func (a *operatorArt) load() error {
	img, err := avatar.Uniform(avatar.Machinist, a.look)
	if err != nil {
		return err
	}
	if img.Bounds() != image.Rect(0, 0, 64*len(a.poses), 64) {
		return fmt.Errorf("unexpected operator strip %v", img.Bounds())
	}
	// Split the long study on the CPU before uploading to a handheld or WebGL.
	strip := img.(interface {
		SubImage(image.Rectangle) image.Image
	})
	for i := range a.poses {
		a.poses[i] = ebiten.NewImageFromImage(strip.SubImage(image.Rect(i*64, 0, (i+1)*64, 64)))
	}
	// The white glint on the glove is also the gesture anchor. Read it
	// once from the study so each pose can move the hand independently.
	for i := range a.palm {
		if i >= 79 && i < 84 { // vacant Traveller contact overlay slots
			continue
		}
		for y := 0; y < 64; y++ {
			for x := 0; x < 64; x++ {
				r, g, b, alpha := img.At(i*64+x, y).RGBA()
				if r == 0xffff && g == 0xf8f8 && b == 0xffff && alpha == 0xffff {
					if a.palm[i] != (image.Point{}) {
						return fmt.Errorf("multiple glove markers on pose %d", i+1)
					}
					a.palm[i] = image.Pt(x, y)
				}
			}
		}
		if a.palm[i] == (image.Point{}) {
			return fmt.Errorf("missing glove marker on pose %d", i+1)
		}
	}
	for i := range a.hip {
		// pose.leg starts one pixel above the hip. Follow the actual gait
		// instead of running a second bob clock on the casting arm.
		for y := 24; y <= 34; y++ {
			_, _, _, alpha := img.At((legStart+i)*64+31, y).RGBA()
			if alpha != 0 {
				a.hip[i] = y - 28
				break
			}
		}
	}
	return nil
}

// Dress updates just the player, keeping the scene and voices between visits.
func (g *Game) Dress(look appearance.Look) error {
	if g.operator.look != nil && *g.operator.look == look {
		return nil
	}
	next := operatorArt{look: &look}
	if err := next.load(); err != nil {
		return err
	}
	g.operator = next
	return nil
}

// One-based Snap / Guard poses, zero for the complete Traveller animation.
func castPose(s *sim.SnapTrial) int {
	switch {
	case s.GuardTicks > 0 || s.Blocked:
		return 10
	case s.Age > 0:
		if !s.Flying() {
			if s.Age == 1 {
				return 1
			}
			return 3
		}
		switch {
		case s.Age <= 2:
			return s.Age
		case s.Age <= 5:
			return 3
		case s.Age <= 8:
			return 4
		default:
			return 5
		}
	case s.Recovery > 0 && s.Dir != 0:
		switch age := sim.SnapRecovery - s.Recovery; {
		case age < 3:
			return 6
		case age < 7:
			return 7
		case age < 12:
			return 8
		default:
			return 9
		}
	}
	return 0
}

// The same pixel is directly under the finger when a cel is mirrored.
func (a *operatorArt) hand(i, dir, x, y int) image.Point {
	p := a.palm[i]
	return image.Pt(x+dir*(p.X-32)+min(0, dir), y+p.Y-56)
}

func (g *Game) machinist(d *ebiten.Image, cam, x, y int) {
	draw := func(img *ebiten.Image, dir, dy int) {
		var op ebiten.DrawImageOptions
		op.GeoM.Translate(-32, -56)
		op.GeoM.Scale(float64(dir), 1)
		op.GeoM.Translate(float64(x), float64(y+dy))
		d.DrawImage(img, &op)
	}
	a, i := &g.operator, g.player.Frame()
	if g.Ready {
		i = g.hoverTick / 6 % 24 // breathe during practice without advancing the simulation
	}
	action := castPose(&g.Snap)
	dir, dy := g.player.Facing(), a.hip[i]
	if action != 0 {
		dir = g.Snap.Dir
	}
	gesture := 0
	if action == 0 && i < 67 {
		gesture = g.assemblyGesture()
		action = gesture
	}
	stow := gesture != 0 || (action == 0 && g.inFrontOfCrab())
	if !stow {
		g.hover(d, x, y+dy, dir)
	}
	if action == 0 {
		draw(a.poses[i], dir, 0)
		dy = 0 // the full drawing already includes the hip movement
	} else {
		draw(a.poses[legStart+i], g.player.Facing(), 0)
		i = operatorFrames + action - 1
		draw(a.poses[i], dir, dy)
	}
	if stow || action == 10 { // The guard uses the claw plates.
		return
	}
	hand := a.hand(i, dir, x, y+dy)
	home := clawHome(hand, dir, g.hoverTick)
	g.hooks(d, cam, dir, home)
	if !g.newCopper && g.fx.tooth > 0 && action != 0 {
		// Just one tooth, even for a pair. It rises as the hand recoils.
		cel := (18 - g.fx.tooth) / 3
		facingFrame(d, g.gear.tooth, 16, cel, hand.X+8*dir, hand.Y-6-cel, dir)
	}
}

func clawHome(hand image.Point, dir, t int) image.Point {
	return image.Pt(hand.X+dir*14, hand.Y-15-hoverLift(t))
}

// A slow staggered lift keeps the three pieces from moving in lockstep.
func hoverLift(t int) int {
	return [...]int{0, 0, 1, 1, 1, 0, 0, -1, -1, -1}[t/9%10]
}

func (g *Game) hover(d *ebiten.Image, x, y, dir int) {
	t := g.hoverTick
	if g.Kit.Assembly.Held == 0 && g.Kit.Wheel.Window+g.Kit.Wheel.Catch+g.fx.crab+g.fx.shock == 0 {
		frame(d, g.gear.wheel, 32, 8+t/6%8, x-dir*26-16, y-34-hoverLift(t+30)-16)
	}
	if g.Kit.Grenade.Flight+g.Kit.Grenade.Fuse+g.fx.burst == 0 {
		offset := 15
		if g.player.State() != travellerview.Idle {
			offset = 23 // leave room for the trailing boot
		}
		frame(d, g.gear.plumb, 16, 0, x-dir*offset-8, y-14-hoverLift(t+60)-8)
	}
}

const (
	hoverClaw = iota
	flyingClaw
	upperJaw
	lowerJaw
	pivot
)

type clawPose struct {
	center image.Point
	cel    int // upperJaw denotes the articulated three-piece claw
	gap    int // distance from the center to each open jaw
}

// Take the first six updates of a ranged cast to clear the glove. Keep
// tracking the actual aim point until the simulation resolves the bite.
func clawAt(s *sim.SnapTrial, home, target image.Point) clawPose {
	ready := clawPose{home, hoverClaw, 0}
	if s.Age > 0 {
		if s.Flying() && s.Age < 7 {
			if s.Age == 1 {
				return ready
			}
			i := s.Age - 1
			c := home.Add(target.Sub(home).Mul(i).Div(6))
			c.Y -= i * (6 - i)
			return clawPose{c, flyingClaw, 0}
		}
		_, t, _, b := s.Bounds()
		return clawPose{target, upperJaw, (b - t) / (2 * sim.Unit)}
	}
	if s.Recovery == 0 || s.Dir == 0 {
		return ready
	}
	age := sim.SnapRecovery - s.Recovery
	if age < 5 {
		return clawPose{target, upperJaw, 0}
	}
	// Reopen on the way home. Rejoin the moving palm before recovery ends.
	if age < 16 {
		i := age - 4
		c := target.Add(home.Sub(target).Mul(i).Div(12))
		c.Y -= i * (12 - i) / 3
		if i < 4 {
			return clawPose{c, upperJaw, 2 * i}
		}
		return clawPose{c, flyingClaw, 0}
	}
	return ready
}

func (g *Game) hooks(d *ebiten.Image, cam, dir int, home image.Point) {
	s := &g.Snap
	target := image.Pt(hud.Pixels(s.X)-cam, hud.Pixels(s.Y))
	pose := clawAt(s, home, target)
	if s.Age > 0 && s.Locked {
		// Indicate the live target even while the claw is still in flight.
		arrowY := target.Y - 36
		if !s.Flying() {
			arrowY -= 9 // above the extended hand on a close tap
		}
		for i := range 4 {
			rect(d, target.X-4+i, arrowY+i, 9-2*i, 3, ink)
		}
		for i := range 4 {
			rect(d, target.X-3+i, arrowY+1+i, 7-2*i, 1, gold)
		}
	}
	// A bead rises over the palm and two glints trail the spindle on
	// release. Leave open water between them and the hand.
	if pose.cel == hoverClaw {
		droplet(d, home.X-dir*12, home.Y+8+hoverLift(g.hoverTick+45))
	} else if pose.cel == flyingClaw {
		// Short beads trail the outside of each arc. Keep the leading
		// edge clean and the last part of the return clear of the face.
		travel := pose.center.Sub(home)
		if !s.Flying() {
			travel = pose.center.Sub(target)
		}
		if travel.X > 26 || travel.X < -26 {
			sign := 1
			if travel.X < 0 {
				sign = -1
			}
			x, y := pose.center.X-23*sign, pose.center.Y-travel.Y/5
			droplet(d, x, y)
			rect(d, x-7*sign, y-2, 3, 3, 0x591999)
			rect(d, x-7*sign, y-2, 2, 1, 0xffd2ff)
			rect(d, x-11*sign, y-2, 1, 1, cream)
		}
	}
	draw := func(cel, dx, dy int) {
		var op ebiten.DrawImageOptions
		op.GeoM.Translate(-32, -20)
		op.GeoM.Scale(float64(dir), 1)
		op.GeoM.Translate(float64(pose.center.X+dir*dx), float64(pose.center.Y+dy))
		src := image.Rect(cel*64, 0, (cel+1)*64, 40)
		d.DrawImage(g.gear.jaw.SubImage(src).(*ebiten.Image), &op)
	}
	if pose.cel == upperJaw {
		draw(upperJaw, 0, -pose.gap)
		draw(lowerJaw, 0, pose.gap)
		draw(pivot, -21, 0)
	} else {
		draw(pose.cel, 0, 0)
	}
}

// A single bead, with the same upper-left light as the violet spindle.
func droplet(d *ebiten.Image, x, y int) {
	rect(d, x-1, y-2, 3, 5, ink)
	rect(d, x-2, y-1, 5, 3, ink)
	rect(d, x-1, y-1, 3, 3, 0x7628c6)
	rect(d, x-1, y-1, 2, 1, 0xffd2ff)
}

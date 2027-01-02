package vanguard

import (
	"bytes"
	"fmt"
	"image"
	"image/color"
	"image/png"

	"arcanesteampunk/docs/art"
	"arcanesteampunk/internal/appearance"
	"arcanesteampunk/internal/avatar"
	"arcanesteampunk/internal/hud"
	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/scenestudy"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/uiparts/fonts"
	"arcanesteampunk/internal/vanguard/trial"
	"arcanesteampunk/internal/view"

	"github.com/hajimehoshi/ebiten/v2"
	"github.com/hajimehoshi/ebiten/v2/text/v2"
)

type images struct {
	look                          *appearance.Look
	scene                         *scenestudy.Study
	layers                        [][]*ebiten.Image
	places                        []scenestudy.Placement
	body, loaded, ordinary, tough []*ebiten.Image
	quake, bankQuake, ward, edge  []*ebiten.Image
	font                          *text.GoTextFaceSource
}

// Swap only the four pigment keys in the two glass chambers. A charged
// pose has brighter boots and an empty blade, with the same silhouette.
func ballast(c color.NRGBA) color.NRGBA {
	switch int(c.R)<<16 | int(c.G)<<8 | int(c.B) {
	case 0x4b107e:
		return color.NRGBA{0xb7, 0x3a, 0xff, c.A}
	case 0x7953b0:
		return color.NRGBA{0xff, 0xf1, 0xff, c.A}
	case 0x942bff:
		return color.NRGBA{0x4b, 0x10, 0x7e, c.A}
	case 0xffd2ff:
		return color.NRGBA{0x79, 0x53, 0xb0, c.A}
	}
	return c
}

func (a *images) load() error {
	var err error
	a.font, err = text.NewGoTextFaceSource(bytes.NewReader(fonts.Bold()))
	if err != nil {
		return err
	}
	a.scene, err = scenestudy.LoadLayers(art.FS, "scenes/expedition-reedbank/scene.json", view.Width, view.Height)
	if err != nil {
		return err
	}
	for i, sp := range a.scene.Sprites {
		var frames []*ebiten.Image
		for _, im := range sp.Frames {
			frames = append(frames, ebiten.NewImageFromImage(im))
		}
		a.layers = append(a.layers, frames)
		a.scene.Sprites[i].Frames = nil
	}
	// Cut each study on the CPU first. The longest source is wider than
	// many handheld texture limits.
	for _, s := range []struct {
		dst     *[]*ebiten.Image
		path    string
		w, h, n int
	}{
		{&a.quake, "vanguard/quake", quakeWidth, 64, 8},
		{&a.bankQuake, "vanguard/quake-bank", bankWidth, 64, 8},
		{&a.ward, "vanguard/ward", 40, 64, 16},
		{&a.edge, "vanguard/edge", 96, 96, 70},
		{&a.ordinary, "dewclaw-ordinary/dewclaw-ordinary", 96, 80, 110},
		{&a.tough, "dewclaw-tough/dewclaw-tough", 112, 88, 110},
	} {
		f, err := art.Vanguard.ReadFile("studies/" + s.path + ".png")
		if err != nil {
			return err
		}
		img, err := png.Decode(bytes.NewReader(f))
		if err != nil {
			return err
		}
		if img.Bounds() != image.Rect(0, 0, s.w*s.n, s.h) {
			return fmt.Errorf("unexpected strip %s %v", s.path, img.Bounds())
		}
		strip := img.(interface {
			SubImage(image.Rectangle) image.Image
		})
		for i := range s.n {
			cell := strip.SubImage(image.Rect(i*s.w, 0, (i+1)*s.w, s.h))
			*s.dst = append(*s.dst, ebiten.NewImageFromImage(cell))
		}
	}
	return a.loadBody(a.look)
}

// Create the charged variant from the fitted player so a catch never
// replaces their face, hair or clothes.
func (a *images) loadBody(look *appearance.Look) error {
	const w, h, count = 144, 96, wardCarry + carryFrames
	img, err := avatar.Uniform(avatar.Vanguard, look)
	if err != nil {
		return err
	}
	if img.Bounds() != image.Rect(0, 0, count*w, h) {
		return fmt.Errorf("unexpected Vanguard strip %v", img.Bounds())
	}
	strip := img.(interface {
		SubImage(image.Rectangle) image.Image
	})
	a.look = look
	a.body, a.loaded = make([]*ebiten.Image, count), make([]*ebiten.Image, count)
	for i := range count {
		cell := strip.SubImage(image.Rect(i*w, 0, (i+1)*w, h))
		a.body[i] = ebiten.NewImageFromImage(cell)
		im := image.NewNRGBA(image.Rect(0, 0, w, h))
		for y := range h {
			for x := range w {
				c := color.NRGBAModel.Convert(cell.At(i*w+x, y)).(color.NRGBA)
				im.SetNRGBA(x, y, ballast(c))
			}
		}
		a.loaded[i] = ebiten.NewImageFromImage(im)
	}
	return nil
}

// Dress refreshes both sets of poses only when the player changed a feature.
func (g *Game) Dress(look appearance.Look) error {
	if g.look != nil && *g.look == look {
		return nil
	}
	return g.loadBody(&look)
}

// Draw around the same foot or heel anchor in both directions.
func sprite(d, im *ebiten.Image, x, y, ax, ay, dir int, alpha float32) {
	var op ebiten.DrawImageOptions
	op.GeoM.Translate(float64(-ax), float64(-ay))
	if dir < 0 {
		op.GeoM.Scale(-1, 1)
	}
	op.GeoM.Translate(float64(x), float64(y))
	op.ColorScale.ScaleAlpha(alpha)
	d.DrawImage(im, &op)
}

func (g *Game) Draw(d *ebiten.Image) {
	cam := g.CameraX()
	g.places = g.scene.Place(g.places, cam, (g.clock%scenestudy.AmbientTicks)*1000/sim.TicksPerSecond)
	for _, p := range g.places {
		sprite(d, g.layers[p.Layer][p.Frame], p.X, p.Y, 0, 0, 1, float32(p.Opacity)/100)
	}
	p := &g.World.Player
	x, y := hud.Pixels(p.X)-cam, hud.Pixels(p.Y)
	g.earth(d, cam)
	g.wake(d, x, y)
	// A cut crosses the near face of both the plate and the target.
	// The confirmed contact spark still lands on top of the edge.
	cutting := p.Swing.Active || g.Kit.Action == sim.KeelCut
	if !cutting {
		g.actor(d, x, y)
	}
	for i := range g.World.Monsters {
		g.monster(d, i, cam)
	}
	g.shield(d, x, y)
	if cutting {
		g.actor(d, x, y)
	}
	g.sparks(d, cam, x, y)
	g.panel(d)
}

// Extra poses at the end of guard.lua, zero-based here. The drive leads
// the falling edge by two ticks. The recall brings it back past the fist.
const (
	heavyDrive = 38 + iota
	returnDrive
	cutRecall
	heavyRecall
	wardCarry
	carryFrames = 4 + 8 + 3 // Idle, Run, Air
)

func (g *Game) actorPose() (int, int) {
	p, k := &g.World.Player, &g.Kit
	pose, dir := (g.clock/10)%4, p.Facing
	switch {
	case k.Guard > 0:
		pose, dir = 18, k.GuardDir
		if k.Guard < 4 {
			pose = 17
		}
	case k.Action != 0:
		dir = k.Dir
		switch k.Action {
		case sim.KeelCut:
			pose = cutPose(k.Age, k.Heavy)
		case sim.LiftStep:
			pose = 31
			if k.Age < 3 {
				pose = 30
			} else if k.Age >= sim.LiftStepEnd || k.Heavy && k.Age >= sim.LiftStepPlant {
				pose = 32
			}
		case sim.Breakwater:
			pose = 17
			if k.Age > 3 {
				pose = 18
			}
		case sim.Deadweight:
			pose = 33
			switch {
			case k.Age >= 28:
				pose = 37
			case k.Age >= 18:
				pose = 36
			case k.Age >= 14:
				pose = 35
			case k.Age >= 9:
				pose = 34
			}
		}
	case p.Swing.Active:
		pose, dir = cutPose(p.Swing.Tick, false), p.Swing.Dir
		if g.fx.turn > 0 && p.Swing.Resolved && p.Facing != dir {
			pose, dir = 4+(g.fx.walk/(6*sim.Unit))%8, p.Facing
		}
	case g.fx.block > 5:
		pose, dir = 19, k.GuardDir
	case p.Knockback > 0:
		pose = 16
		if p.Knockback > 6 {
			pose = 15
		}
	case !p.Grounded:
		pose = 13
		if p.VY < -sim.Unit {
			pose = 12
		} else if p.VY > sim.Unit {
			pose = 14
		}
	case g.fx.running:
		pose = 4 + (g.fx.walk/(8*sim.Unit))%8
	}
	// Both carries share their stride and breathing phase. Keep the high
	// one until the plate's shoulder breaks away, even in mid-jump.
	plate := k.Slab > 0 && k.SlabDir == dir || g.fx.ward > 6 && g.fx.wardDir == dir
	if pose < carryFrames && plate {
		pose += wardCarry
	}
	return pose, dir
}

func (g *Game) actor(d *ebiten.Image, x, y int) {
	pose, dir := g.actorPose()
	frames := g.body
	if g.Kit.Weight > 0 || g.Kit.Heavy {
		frames = g.loaded
	}
	alpha := float32(1)
	if p := &g.World.Player; p.Protected > 0 && (p.Protected/5)%2 == 0 {
		alpha = .66
	}
	sprite(d, frames[pose], x, y, 56, 84, dir, alpha)
}

func cutPose(t int, heavy bool) int {
	hit := sim.KeelCut.Timing().Impact
	if heavy {
		switch {
		case t < hit-2:
			return 25
		case t < hit:
			return heavyDrive
		case t < hit+4:
			return 26
		case t < hit+6:
			return heavyRecall
		case t < sim.KeelReturn-2:
			return 27
		case t < sim.KeelReturn:
			return returnDrive
		case t < sim.KeelReturn+6:
			return 28
		case t < sim.KeelReturn+8:
			return heavyRecall
		default:
			return 29
		}
	}
	switch {
	case t < 3:
		return 20
	case t < hit-2:
		return 21
	case t < hit:
		return 22
	case t < hit+4:
		return 23
	case t < hit+7:
		return cutRecall
	default:
		return 24
	}
}

// Both Dewclaw studies use the same seven clips, right then left.
func (g *Game) monster(d *ebiten.Image, i, cam int) {
	m, c := &g.World.Monsters[i], g.Claws[i]
	x, y := hud.Pixels(m.X)-cam, hud.Pixels(m.Y)
	if x < -60 || x > 700 {
		return
	}
	sheet, ax, ay := g.ordinary, 48, 66
	big := m.Kind() == level.KindTough
	if big {
		sheet, ax, ay = g.tough, 56, 74
	}
	dir := m.Dir
	base, n, f := 0, 8, (g.clock/9+i*3)%8
	switch {
	case m.Removed:
		age := m.Body.RespawnDelay - m.RespawnIn
		if age >= 48 {
			return
		}
		base, n, f = 70, 8, age/6
	case m.Stagger > 0:
		base, n, f = 60, 5, min(4, (12-m.Stagger)/3)
	case c.Active:
		base, n, f, dir = 86, 12, c.Age/6, c.Dir
		if !big && c.Age >= trial.Strike {
			x += dir * max(0, min(8, (trial.ClawEnd-c.Age)/2))
		}
	case g.ready:
	case m.Chasing:
		base, n, f = 44, 8, (g.Tick/3+i*2)%8
	case m.Pause > 0:
		base, n, f = 32, 6, min(5, (m.Body.TurnPause-m.Pause)/6)
		dir = -dir
	default:
		base, n, f = 16, 8, (g.Tick/6+i*2)%8
	}
	frame := base + f
	if dir < 0 {
		frame += n
	}
	sprite(d, sheet[frame], x, y, ax, ay, 1, 1)
	if m.Removed {
		return
	}
	// Leave the whole swing visible. The five-pixel health bar fits
	// between the claw's feet and the mana refund at y+7.
	if m.HP < m.Body.MaxHP {
		rect(d, x-14, y+1, 28, 5, ink)
		rect(d, x-13, y+2, max(1, 26*m.HP/m.Body.MaxHP), 3, coral)
	}
	if c.Warning() {
		// Clear the raised sword while keeping the key below the drill prompt.
		top := max(94, y-m.Body.Height/sim.Unit-80)
		g.warning(d, x, top, c, big, g.GuardCue(i))
	}
}

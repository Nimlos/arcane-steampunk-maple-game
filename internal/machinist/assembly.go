package machinist

import (
	"image"

	"arcanesteampunk/internal/hud"
	"github.com/hajimehoshi/ebiten/v2"
)

const (
	assemblyTicks = 36
	launchTicks   = 12
)

// A folded unit on the back of the jacket. The drawing is behind the
// operator, so only the outer plates show until the clasp opens.
type crabLaunch struct {
	center   image.Point
	dir, cel int
}

func shoulder(x, y, dir, held int) crabLaunch {
	lift := min(held-1, 5)
	return crabLaunch{
		center: image.Pt(x-dir*(8+lift), y-31-lift),
		dir:    dir,
		cel:    8 + min(1, lift/3),
	}
}

// The first four updates peel the housing out behind the shoulder.
// Then the heart arcs to cell zero's pivot, 51 px above the landing.
// Use world pixels throughout so a camera pan never displaces the feet.
func (l crabLaunch) unfold(ground image.Point, age int) (cel int, center image.Point) {
	end := ground.Sub(image.Pt(0, 51))
	if age >= launchTicks {
		return assemblyCel(age - launchTicks), end
	}
	cel = max(l.cel, [...]int{8, 8, 9, 9, 10, 10, 11, 11, 11, 12, 12, 12}[age])
	// Brake horizontally as the feet come down. The extra lift on a
	// long throw keeps both folded claws clear of the wearer's head.
	span := end.Sub(l.center)
	lift := 26
	if span.X > 48 || span.X < -48 {
		lift = 42
	}
	const n = launchTicks
	arch := 4 * age * (n - age)
	dx := span.X*age*age*(3*n-2*age)/(n*n*n) - l.dir*16*arch/(n*n)
	dy := (span.Y*age*age - lift*arch) / (n * n)
	return cel, l.center.Add(image.Pt(dx, dy))
}

// Keep the open silhouette and strike readable inside the existing
// 36-update animation. These are the eight original grounded poses.
func assemblyCel(age int) int {
	for cel, end := range [...]int{2, 5, 11, 13, 18, 21, 23, assemblyTicks - launchTicks} {
		if age < end {
			return cel
		}
	}
	return 7
}

// On contact replace the five closed updates with a short compression
// and recoil. An empty strike keeps the original unresisted closure.
func (f *effects) crabPose(ground image.Point, strikeDelay int) (int, image.Point) {
	age := assemblyTicks - f.crab
	cel, at := f.launch.unfold(ground, age)
	if f.crabHit && cel == 4 {
		cel = 13
		if age >= strikeDelay+2 {
			cel = 14
		}
	}
	return cel, at
}

// Brace, release the folded shell, then open the hand as the claws spread.
// The legs still follow the player's stride. Let hurt and attack poses win.
func (g *Game) assemblyGesture() int {
	if g.Kit.Assembly.Held > 0 {
		return 7
	}
	age := assemblyTicks - g.fx.crab
	switch {
	case age < 4:
		return 6
	case age < 6:
		return 2
	case age < 10:
		return 3
	case age < 14:
		return 5
	case age < 17:
		return 9
	default:
		return 0
	}
}

func (g *Game) drawAssembly(d *ebiten.Image, cam int) {
	f, a := &g.fx, &g.Kit.Assembly
	if a.Held == 0 && f.crab == 0 {
		return
	}
	cel, center := f.launch.cel, f.launch.center
	age := assemblyTicks - f.crab
	if f.crab > 0 {
		ground := image.Pt(hud.Pixels(a.X), hud.Pixels(a.Y))
		cel, center = f.crabPose(ground, g.Kit.Tuning.Assembly.StrikeDelay)
	}
	var op ebiten.DrawImageOptions
	op.GeoM.Translate(-104, -37)
	if cel >= 8 && cel <= 12 {
		op.GeoM.Scale(float64(f.launch.dir), 1)
	}
	op.GeoM.Translate(float64(center.X-cam), float64(center.Y))
	if g.inFrontOfCrab() {
		// Keep the shoulder latch bright until the shell opens behind the face.
		t := float32(min(age, launchTicks)) / launchTicks
		op.ColorScale.Scale(1-.38*t, 1-.36*t, 1-.22*t, 1)
	}
	src := image.Rect(208*cel, 0, 208*(cel+1), 96)
	d.DrawImage(g.gear.crab.SubImage(src).(*ebiten.Image), &op)
}

package travellerview

import (
	"bytes"
	"fmt"
	"image"
	"image/draw"
	"image/png"

	"arcanesteampunk/docs/art"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/travellerframes"
)

// Study selects a movement drawing. All views follow the
// same Anim, including its combat layer and its original distance clock.
type Study int

const (
	Current Study = iota
	Agile
	Expressive
	Spring
	Smooth
	Relaxed
	Compact
	StudyCount
)

func (s Study) String() string {
	return [...]string{"A  ORIGINAL", "B  AGILE", "C  EXPRESSIVE", "G  SPRING", "F  SMOOTH", "D  RELAXED", "E  COMPACT"}[s]
}

// Each of B and C in the Lua source has twelve running keys, four changes of
// direction or speed, two landing keys and two six-key jump arcs.
const (
	launch    = 12
	pivot     = 13
	brake     = 14
	absorb    = 16
	vertical  = 18
	leap      = 24
	poseCount = 30
	// D and E each supply a run in the same order as the original atlas.
	relaxedStart = 2 * poseCount
	runKeys      = 12
	compactStart = relaxedStart + runKeys
	studyCells   = compactStart + runKeys
	studyCols    = 24
)

// FieldSheet uses the same cell numbers as StudySheet for Spring and its shared transitions.
func FieldSheet() (image.Image, error) {
	return art.TravellerSheet("study", studyCols, (springRun+springCells+studyCols-1)/studyCols)
}

// Pack the long source strips into one texture at load time.
func StudySheet() (image.Image, error) {
	const rows = (springRun + springCells + studyCols - 1) / studyCols
	grid := image.NewNRGBA(image.Rect(0, 0, studyCols*travellerframes.CellW, rows*travellerframes.CellH))
	for _, strip := range []struct {
		name         string
		first, count int
	}{
		{"motion", 0, studyCells},
		{"smooth", studyCells, smoothCells},
		{"spring", springRun, springCells},
	} {
		data, err := art.FS.ReadFile("studies/traveller-motion/" + strip.name + ".png")
		if err != nil {
			return nil, err
		}
		img, err := png.Decode(bytes.NewReader(data))
		if err != nil {
			return nil, err
		}
		if img.Bounds() != image.Rect(0, 0, strip.count*travellerframes.CellW, travellerframes.CellH) {
			return nil, fmt.Errorf("unexpected %s study bounds %v", strip.name, img.Bounds())
		}
		for i := range strip.count {
			draw.Draw(grid, StudyRect(strip.first+i), img, image.Pt(i*travellerframes.CellW, 0), draw.Src)
		}
	}
	return grid, nil
}

func StudyRect(cell int) image.Rectangle {
	x, y := cell%studyCols*travellerframes.CellW, cell/studyCols*travellerframes.CellH
	return image.Rect(x, y, x+travellerframes.CellW, y+travellerframes.CellH)
}

// motion tracks the last ground transition even while Current is showing.
// Switching drawings therefore never starts the stride or the jump over.
type motion struct {
	dir         int
	distance    int
	key, age    int
	arc, airKey int
}

func (m *motion) observe(a *Anim, moved int, wasGround bool, vy, speed int) {
	if a.state == Jump || a.state == Fall {
		if wasGround {
			m.arc = vertical
			if a.state == Jump && moved > 0 {
				m.arc = leap
			}
		}
		// Sample the arc by velocity, so an early ceiling or extended drop
		// immediately follows the actual trajectory. No grounded wind-up.
		switch {
		case vy >= speed*3/4:
			m.airKey = 5
		case vy >= speed/3:
			m.airKey = 4
		case vy >= 0:
			m.airKey = 3
		case vy >= -speed/3:
			m.airKey = 2
		case vy >= -speed*4/5:
			m.airKey = 1
		default:
			m.airKey = 0
		}
		return
	}
	dir := 0
	if moved > 0 {
		dir = a.facing
	}
	switch {
	case a.state == Land && a.ticks == 0:
		m.key, m.age, m.distance = absorb, 0, 0
	case dir != 0 && m.dir != 0 && dir != m.dir:
		m.key, m.age, m.distance = pivot, 0, 0
	case dir != 0 && m.dir == 0:
		m.key, m.age, m.distance = launch, 0, 0
	case dir == 0 && m.dir != 0:
		m.key, m.age, m.distance = brake, 0, 0
	default:
		m.age++
		m.distance += moved
	}
	m.dir = dir
}

// StudyCell returns a cell in the packed grid or false for the shared drawings.
func (a *Anim) StudyCell(s Study) (int, bool) {
	if s == Smooth || s == Spring {
		return a.smoothCell(s)
	}
	m := &a.motion
	if s == Current || a.react != ReactNone || a.state == Walk {
		return 0, false
	}
	if s == Relaxed || s == Compact {
		if a.state != Run {
			return 0, false
		}
		start := relaxedStart
		if s == Compact {
			start = compactStart
		}
		return start + (a.frame - a.tags[Run].First), true
	}
	base := (int(s) - 1) * poseCount
	if a.state == Jump || a.state == Fall {
		return base + m.arc + m.airKey, true
	}
	hold, step := 2, 5
	if s == Expressive {
		hold, step = 3, 6
	}
	switch m.key {
	case absorb, brake:
		if m.age < 2*hold {
			return base + m.key + m.age/hold, true
		}
	case launch, pivot:
		if m.age < hold {
			return base + m.key, true
		}
	}
	if m.dir == 0 {
		return 0, false
	}
	// Join the loop at toe-off for a push and at foot contact for a landing.
	phase := 3
	if m.key == absorb {
		phase = 0
	}
	return base + (m.distance/(step*sim.Unit)+phase)%runKeys, true
}

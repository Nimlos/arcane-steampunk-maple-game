package settingsqa

import (
	"fmt"
	"image"

	"arcanesteampunk/internal/menu"
	"arcanesteampunk/internal/menu/settings"
	"arcanesteampunk/internal/uiparts/settings/preview"
)

// CheckFrame checks one layout frame. A slider's grip must lie wholly inside its
// card when the card is fully in view: a clipped grip hides the control's value.
func CheckFrame(f *menu.SettingsFrame) []Failure {
	var out []Failure
	for _, c := range f.Cards {
		if c.Slider.Track.Empty() || c.Visible != c.Rect {
			continue
		}
		if !c.Slider.Grip.In(c.Rect) {
			out = append(out, Failure{"clipped-grip", c.ID,
				fmt.Sprintf("grip %v leaves card %v", c.Slider.Grip, c.Rect)})
		}
		if !c.Slider.Grip.In(f.ListClip) {
			out = append(out, Failure{"clipped-grip", c.ID,
				fmt.Sprintf("grip %v leaves list clip %v", c.Slider.Grip, f.ListClip)})
		}
	}
	return out
}

// ClipGrip returns a copy of f with every fully visible slider grip pushed
// past the right edge of its card, the defect CheckFrame must catch.
func ClipGrip(f *menu.SettingsFrame) *menu.SettingsFrame {
	g := *f
	g.Cards = append([]menu.SettingsCard(nil), f.Cards...)
	for i, c := range g.Cards {
		if c.Slider.Track.Empty() {
			continue
		}
		d := c.Rect.Max.X - c.Slider.Grip.Min.X - 1
		g.Cards[i].Slider.Grip = c.Slider.Grip.Add(image.Pt(d, 0))
	}
	return &g
}

// WarningIntensities are the intensity sets the warning is compared across.
var WarningIntensities = [][3]int{{0, 0, 0}, {100, 0, 0}, {0, 100, 0}, {0, 0, 100}, {100, 100, 100}, {37, 64, 91}}

// WarningResult counts what a warning comparison saw.
type WarningResult struct {
	Danger     int // fully opaque warning pixels compared in every render
	Background int // translucent warning pixels that may legitimately differ
	Renders    int
}

// CheckWarning renders the preview at every WarningIntensities set and tick and
// requires each fully opaque warning pixel to equal the warning art exactly. The
// translucent pixels blend with the changing scene, so a difference there is
// expected and only counted. Pixels outside the rounded corners are skipped.
func CheckWarning(ticks ...int) ([]Failure, WarningResult, error) {
	return checkWarning(nil, ticks)
}

func checkWarning(mutate func(*image.NRGBA), ticks []int) ([]Failure, WarningResult, error) {
	art, err := preview.Load()
	if err != nil {
		return nil, WarningResult{}, err
	}
	if len(ticks) == 0 {
		ticks = []int{0, preview.HoldTick, 60}
	}
	var out []Failure
	var res WarningResult
	for _, t := range ticks {
		for _, in := range WarningIntensities {
			img, err := preview.Render(preview.Inputs{Tick: t, Self: in[0], Party: in[1], Others: in[2]})
			if err != nil {
				return nil, res, err
			}
			if mutate != nil {
				mutate(img)
			}
			res.Renders++
			bad := 0
			var first image.Point
			for y := 0; y < preview.Height; y++ {
				for x := 0; x < preview.Width; x++ {
					if !preview.Inside(x, y) {
						continue
					}
					wi := art.Warning.PixOffset(x, y)
					a := art.Warning.Pix[wi+3]
					switch {
					case a == 255:
						res.Danger++
						if string(img.Pix[img.PixOffset(x, y):][:4]) != string(art.Warning.Pix[wi:wi+4]) {
							if bad == 0 {
								first = image.Pt(x, y)
							}
							bad++
						}
					case a > 0:
						res.Background++
					}
				}
			}
			if bad > 0 {
				out = append(out, Failure{"warning-layer",
					fmt.Sprintf("tick %d intensities %v", t, in),
					fmt.Sprintf("%d opaque warning pixels changed, first at %v", bad, first)})
			}
		}
	}
	return out, res, nil
}

// WarningPass returns the isolated warning of a render: its pixels where the
// warning art is fully opaque, and transparent everywhere else.
func WarningPass(img *image.NRGBA) (*image.NRGBA, error) {
	art, err := preview.Load()
	if err != nil {
		return nil, err
	}
	out := image.NewNRGBA(img.Rect)
	for y := 0; y < preview.Height; y++ {
		for x := 0; x < preview.Width; x++ {
			if preview.Inside(x, y) && art.Warning.Pix[art.Warning.PixOffset(x, y)+3] == 255 {
				out.SetNRGBA(x, y, img.NRGBAAt(x, y))
			}
		}
	}
	return out, nil
}

// ChangeWarning is the defect CheckWarning must catch: it repaints one opaque
// warning pixel of a render, as if the warning were drawn under another layer.
func ChangeWarning(img *image.NRGBA) {
	art, err := preview.Load()
	if err != nil {
		return
	}
	for y := 0; y < preview.Height; y++ {
		for x := 0; x < preview.Width; x++ {
			wi := art.Warning.PixOffset(x, y)
			if art.Warning.Pix[wi+3] == 255 && preview.Inside(x, y) {
				i := img.PixOffset(x, y)
				img.Pix[i] ^= 0x40
				return
			}
		}
	}
}

// CheckWarningChanged runs CheckWarning with ChangeWarning applied.
func CheckWarningChanged() ([]Failure, WarningResult, error) {
	return checkWarning(ChangeWarning, nil)
}

// GripDefect runs CheckFrame on real layouts at 0, 50 and 100 with the grip
// pushed out of its card, and returns the failures it found.
func GripDefect() ([]Failure, error) {
	var out []Failure
	s := settings.NewSession(settings.Controller)
	s.Step(settings.Input{})
	for _, v := range []int{0, 50, 100} {
		if err := s.M.Set("interface.self", v); err != nil {
			return nil, err
		}
		out = append(out, CheckFrame(ClipGrip(menu.NewSettingsView(Metrics{}).Layout(s)))...)
	}
	return out, nil
}

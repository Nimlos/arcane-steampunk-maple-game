package menu

import (
	"image"

	"arcanesteampunk/internal/appearance"
	"arcanesteampunk/internal/menu/settings"
)

// Wardrobe is the expedition profile's appearance editor. A draft belongs
// only to the editor until the player chooses Apply.
type Wardrobe struct {
	Look, Draft appearance.Look
	Editing     bool
	Focus       appearance.Feature
	Preview     int
	applied     bool
}

var OutfitViews = [...]string{"All outfits", "Traveller", "Machinist", "Vanguard", "Portrait"}

func (w *Wardrobe) Edit() {
	w.Draft, w.Focus, w.Preview, w.Editing = w.Look, 0, 0, true
}

func (w *Wardrobe) TakeApply() bool {
	changed := w.applied
	w.applied = false
	return changed
}

func FeatureRow(f appearance.Feature) image.Rectangle {
	y := 52 + int(f)*41
	return image.Rect(15, y, 260, y+37)
}

func (w *Wardrobe) step(b, prev Buttons) {
	click := image.Pt(-1, -1)
	if b.Click && !prev.Click {
		click = image.Pt(b.ClickX, b.ClickY)
	}
	n := len(OutfitViews)
	switch {
	case b.Cancel && !prev.Cancel, b.Toggle && !prev.Toggle, click.In(image.Rect(520, 319, 640, 360)):
		w.Draft, w.Editing = w.Look, false
	case b.Confirm && !prev.Confirm, click.In(image.Rect(400, 319, 520, 360)):
		w.Look, w.Editing, w.applied = w.Draft, false, true
	case b.PrevTab && !prev.PrevTab, click.In(image.Rect(276, 8, 355, 50)):
		w.Preview = (w.Preview + n - 1) % n
	case b.NextTab && !prev.NextTab, click.In(image.Rect(555, 8, 635, 50)):
		w.Preview = (w.Preview + 1) % n
	case b.SettingsInput.Held&settings.X != 0 && prev.SettingsInput.Held&settings.X == 0, click.In(image.Rect(280, 319, 400, 360)):
		w.Draft = appearance.Look{}
	case b.Up && !prev.Up:
		w.Focus = (w.Focus + appearance.Count - 1) % appearance.Count
	case b.Down && !prev.Down:
		w.Focus = (w.Focus + 1) % appearance.Count
	case b.Left && !prev.Left:
		w.Draft.Cycle(w.Focus, -1)
	case b.Right && !prev.Right:
		w.Draft.Cycle(w.Focus, 1)
	case b.Click && !prev.Click:
		for f := range appearance.Count {
			if click.In(FeatureRow(f)) {
				w.Focus = f
				switch {
				case click.X >= 178:
					w.Draft.Cycle(f, 1)
				case click.X >= 108:
					w.Draft.Cycle(f, -1)
				}
				break
			}
		}
	}
}

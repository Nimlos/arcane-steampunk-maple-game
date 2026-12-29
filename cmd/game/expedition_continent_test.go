package main

import (
	"image"
	"testing"

	"arcanesteampunk/internal/atlas/continent"
	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/menu"
	"arcanesteampunk/internal/uiparts/fonts"
)

func TestWorldSheetFit(t *testing.T) {
	c, err := continent.Load()
	if err != nil {
		t.Fatal(err)
	}
	if _, err := decodeStudySheet("map-continent/continent", continent.Width, continent.Height); err != nil {
		t.Fatal(err)
	}
	metrics := engineMetrics{}
	check := func(label, detail string) {
		t.Helper()
		if !fonts.Fits(metrics, label, 13, 132) || len(fonts.Wrap(metrics, detail, 12, 124)) > 5 {
			t.Errorf("notes overflow at %s", label)
		}
	}
	plaque := func(p image.Point, label string) image.Rectangle {
		w := int(metrics.Advance(label, 12)) + 14
		return image.Rect(p.X-w/2, p.Y-9, p.X-w/2+w, p.Y+9)
	}
	bounds := image.Rect(10, 40, 478, 308)
	overview := lensFor(menu.AtlasState{World: c})
	city := overview.pin(c.Regions[c.Home].Sites[0].Point)
	bank := overview.pin(c.Landing)
	// Reserve the whole ferry crossing, including the ring's dark border.
	inlet := image.Rectangle{Min: city, Max: bank}.Canon().Inset(-overview.ringRadius() - 2)
	for i, r := range c.Regions {
		check(r.Label, r.Detail)
		label := plaque(overview.regionLabel(c, i), r.Label)
		if !label.In(bounds) {
			t.Errorf("world label clipped at %s", r.ID)
		}
		if label.Overlaps(inlet) {
			t.Errorf("%s obscures the location ring", r.ID)
		}
		lens := lensFor(menu.AtlasState{World: c, Inspect: true, Region: i})
		for j, site := range r.Sites {
			check(site.Label, site.Detail)
			rect := plaque(lens.siteLabel(r, j), site.Label)
			if !rect.In(bounds) || rect.Min.Y < 74 || rect.Max.Y > 276 || !fonts.Fits(metrics, site.Label, 12, 106) {
				t.Errorf("site label clipped at %s (%v)", site.ID, rect)
			}
		}
	}
}

func TestWorldSelection(t *testing.T) {
	c, err := continent.Load()
	if err != nil {
		t.Fatal(err)
	}
	for i, r := range c.Regions {
		a := menu.AtlasState{World: c, Region: i}
		if inspectedSite(a) != nil {
			t.Errorf("%s selected a settlement on World", r.ID)
		}
		a.Inspect = true
		if len(r.Sites) == 0 && inspectedSite(a) != nil {
			t.Errorf("%s selected a nonexistent settlement", r.ID)
		}
		for j := range r.Sites {
			a.Site = j
			if inspectedSite(a) != &r.Sites[j] {
				t.Errorf("%s did not focus %s", r.ID, r.Sites[j].ID)
			}
		}
		a.Inspect = false
		if inspectedSite(a) != nil {
			t.Errorf("%s kept a settlement selected after backing out", r.ID)
		}
	}
}

func TestWorldInlet(t *testing.T) {
	c, err := continent.Load()
	if err != nil {
		t.Fatal(err)
	}
	lens := lensFor(menu.AtlasState{World: c})
	city, landing := image.Pt(131, 163), image.Pt(135, 167)
	s := &expedition.Session{Map: &expedition.Map{}}
	for id, want := range map[string]image.Point{"station": city, "plaza": city, "terminal": city, "landing": landing, "reedbank": landing, "orchard": landing, "sluice": landing} {
		s.Map.ID = id
		if lens.you(c, s) != want {
			t.Errorf("wrong shore in %s", id)
		}
	}
	s.Map.ID = "cabin"
	for _, origin := range []string{"terminal", "landing"} {
		s.Origin = origin
		s.Elapsed = expedition.CountdownTicks
		if lens.you(c, s) != city {
			t.Errorf("departure from %s", origin)
		}
		s.Elapsed = expedition.ArrivalTick
		if lens.you(c, s) != landing {
			t.Errorf("arrival from %s", origin)
		}
		city, landing = landing, city
	}
}

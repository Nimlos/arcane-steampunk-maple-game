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
	for i, r := range c.Regions {
		check(r.Label, r.Detail)
		if !plaque(r.Caption().Add(bounds.Min), r.Label).In(bounds) {
			t.Errorf("world label clipped at %s", r.ID)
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

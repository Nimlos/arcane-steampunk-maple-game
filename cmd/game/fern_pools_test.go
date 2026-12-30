package main

import (
	"testing"

	"arcanesteampunk/internal/atlas"
	"arcanesteampunk/internal/atlas/continent"
	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/menu"
	"arcanesteampunk/internal/tuning"
)

func TestFernPoolsMaps(t *testing.T) {
	tune, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	s, err := expedition.NewFernPools(tune)
	if err != nil {
		t.Fatal(err)
	}
	chart, err := atlas.Load(s.Route())
	if err != nil {
		t.Fatal(err)
	}
	v := chart.Browse(s.Discovery, s.Map.ID, "", 0)
	if chart.Stops[v.Selected].ID != expedition.FernPools || v.Hunt != nil {
		t.Fatal("expected current room without a hunt recommendation")
	}
	if local := v.Local(s, ""); local == nil || local.Count() != 7 {
		t.Fatal("expected six landmarks and one test door")
	}
	if dest := chart.KnownDestination(s.Discovery, "landing", expedition.FernPools); dest == nil || dest.Label != "Fern pools" {
		t.Fatal("return passage missing")
	}
	c, err := continent.Load()
	if err != nil {
		t.Fatal(err)
	}
	lens := lensFor(menu.AtlasState{World: c})
	if c.Regions[travellerRegion(c, s)].ID != "N08" || lens.you(c, s) != lens.pin(continent.Point{592, 481}) {
		t.Fatal("test room should point to H3 on the continent")
	}
}

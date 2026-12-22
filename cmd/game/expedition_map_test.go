package main

import (
	"strings"
	"testing"

	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/tuning"
	"arcanesteampunk/internal/uiparts/fonts"
)

func TestChartRouteAndDiscovery(t *testing.T) {
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	s, err := expedition.New(tu)
	if err != nil {
		t.Fatal(err)
	}
	guide := expeditionGuide(s)
	if here, n := chartStops(s, guide.target); here != 0 || n != 5 || guide.target != "plaza" {
		t.Fatalf("new arrival should know the city and ferry only: %d / %d %+v", here, n, guide)
	}
	for i, stop := range atlasRoute {
		if stop.id == "" || s.Name(stop.id) == "" {
			t.Fatalf("missing route %q", stop.id)
		}
		if i >= 5 && (stop.known(s) || stop.description(s, "") == stop.detail) {
			t.Fatalf("unvisited ground leaked: %s", stop.id)
		}
		s.Visited[stop.id] = true
		if _, n := chartStops(s, ""); n != min(8, max(5, i+2)) || !stop.known(s) {
			t.Fatalf("unexpected frontier at %s: %d", stop.id, n)
		}
	}
	s.Map.ID = "cabin"
	for origin, want := range map[string]string{"terminal": "Glasswater", "landing": "Caelbridge"} {
		s.Origin = origin
		s.Elapsed = 0
		if !strings.Contains(atlasRoute[3].description(s, ""), "Bound for "+want) {
			t.Fatal("ferry direction")
		}
		s.Elapsed = expedition.ArrivalTick
		if !strings.Contains(atlasRoute[3].description(s, ""), "Docked at "+want) {
			t.Fatal("docking status")
		}
	}
}

func TestAtlasGuidanceAndFit(t *testing.T) {
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	m := engineMetrics{}
	paragraph := func(text string) {
		t.Helper()
		lines := fonts.Wrap(m, text, 12, 124)
		if len(lines) > 4 {
			t.Errorf("%q needs %d lines", text, len(lines))
		}
		for _, line := range lines {
			if !fonts.Fits(m, line, 12, 124) {
				t.Errorf("overflow %q", line)
			}
		}
	}
	for _, task := range []struct {
		start      func(tuning.Tuning) (*expedition.Session, error)
		id, target string
	}{
		{expedition.New, expedition.ContractID, "reedbank"},
		{expedition.NewLanding, expedition.OrchardContractID, "orchard"},
		{expedition.NewCurrent, expedition.SluiceContractID, "sluice"},
	} {
		s, err := task.start(tu)
		if err != nil {
			t.Fatal(err)
		}
		for _, stop := range atlasRoute {
			if name := s.Name(stop.id); !fonts.Fits(m, name, 14, 132) {
				t.Errorf("title too long: %s", name)
			}
			paragraph(stop.detail)
			s.Visited[stop.id] = true
			paragraph(stop.description(s, "landing"))
			paragraph(stop.description(s, "plaza"))
		}
		check := func(want string) {
			t.Helper()
			guide := expeditionGuide(s)
			if guide.target != want {
				t.Errorf("%s target %q, want %q", task.id, guide.target, want)
			}
			paragraph(guide.direction)
			if !fonts.Fits(m, guide.title, 14, 132) {
				t.Errorf("title too long: %s", guide.title)
			}
		}
		paragraph(expeditionGuide(s).direction)
		j := s.Quests
		if err := j.Accept(task.id); err != nil {
			t.Fatal(err)
		}
		check("")
		if err := j.Track(task.id, 2); err != nil {
			t.Fatal(err)
		}
		check(task.target)
		q, _ := j.Quest(task.id)
		if len(q.Checklist) == 0 {
			if err := j.Advance(q.ID, 1); err != nil {
				t.Fatal(err)
			}
		} else {
			for i, desc := range q.Checklist {
				paragraph(desc)
				check(task.target)
				if err := j.Check(q.ID, i); err != nil {
					t.Fatal(err)
				}
			}
		}
		check("landing")
	}
}

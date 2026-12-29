package main

import (
	"strings"
	"testing"

	"arcanesteampunk/internal/atlas"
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
	chart, err := atlas.Load(s.Route())
	if err != nil {
		t.Fatal(err)
	}
	check := func(target string, count int) {
		t.Helper()
		b := chart.Browse(s.Visited, s.Map.ID, target, 0)
		if b.Selected != 0 {
			t.Fatal("expected to start at the station")
		}
		for i, visible := range b.Visible {
			if visible != (i < count) {
				t.Fatalf("expected %d visible, got %v", count, b.Visible)
			}
		}
	}
	guide := expeditionGuide(s)
	check(guide.target, 5)
	if guide.target != "plaza" {
		t.Fatalf("unexpected first destination: %+v", guide)
	}
	for i, stop := range chart.Stops {
		if stop.ID == "" || s.Name(stop.ID) == "" {
			t.Fatalf("missing route %q", stop.ID)
		}
		if i >= 5 && (stop.Known(s.Visited) || atlasDescription(stop, s, "") == stop.Detail) {
			t.Fatalf("unvisited ground leaked: %s", stop.ID)
		}
		s.Visited[stop.ID] = true
		check("", min(8, max(5, i+2)))
		if !stop.Known(s.Visited) {
			t.Fatalf("visited stop hidden: %s", stop.ID)
		}
	}
	s.Map = s.Route()[3]
	for origin, want := range map[string]string{"terminal": "Glasswater", "landing": "Caelbridge"} {
		s.Origin = origin
		s.Elapsed = 0
		if !strings.Contains(atlasDescription(chart.Stops[3], s, ""), "Bound for "+want) {
			t.Fatal("ferry direction")
		}
		s.Elapsed = expedition.ArrivalTick
		if !strings.Contains(atlasDescription(chart.Stops[3], s, ""), "Docked at "+want) {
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
		chart, err := atlas.Load(s.Route())
		if err != nil {
			t.Fatal(err)
		}
		for _, stop := range chart.Stops {
			if name := s.Name(stop.ID); !fonts.Fits(m, name, 14, 132) {
				t.Errorf("title too long: %s", name)
			}
			paragraph(stop.Detail)
			s.Visited[stop.ID] = true
			for _, hint := range stop.Guidance {
				paragraph(hint.Text)
			}
			paragraph(atlasDescription(stop, s, "landing"))
			paragraph(atlasDescription(stop, s, "plaza"))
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

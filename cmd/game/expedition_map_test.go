package main

import (
	"strings"
	"testing"

	"arcanesteampunk/internal/atlas"
	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/sim"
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
		b := chart.Browse(s.Discovery, s.Map.ID, target, 0)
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
		if i >= 5 && (stop.Knowledge(s.Visited) != atlas.Unknown || atlasDescription(stop, s, "") == stop.Detail) {
			t.Fatalf("unvisited ground leaked: %s", stop.ID)
		}
		s.Visited[stop.ID] = true
		check("", min(8, max(5, i+2)))
		if stop.Knowledge(s.Visited) != atlas.Visited {
			t.Fatalf("visited stop hidden: %s", stop.ID)
		}
	}
	s.Map = s.Room("cabin")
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

func TestAtlasCrossingAndReturnHints(t *testing.T) {
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	for _, secret := range []bool{false, true} {
		s, err := expedition.NewLanding(tu)
		if err != nil {
			t.Fatal(err)
		}
		s.Room("reedbank").Exits[0].Secret = secret
		chart, err := atlas.Load(s.Route())
		if err != nil {
			t.Fatal(err)
		}
		reedbank := chart.Stops[5]
		view := chart.Browse(s.Discovery, s.Map.ID, "sluice", 1)
		if view.Hunt != nil || !view.Visible[7] || view.Visible[6] || view.Selected != 5 || len(view.Links) != 4 || reedbank.Knowledge(s.Visited) != atlas.Unknown {
			t.Fatal("contract revealed route or unvisited landscape")
		}
		if atlasStatus(chart.Stops[2], s, "") != "Charted station" || s.StationDiscovered("terminal") || s.Travelled("landing", "reedbank") || s.Map.ID != "landing" {
			t.Fatal("browsing advanced travel")
		}
		s.World.Player.X = 592 * sim.Unit
		s.Step(sim.Command{Up: true})
		view = chart.Browse(s.Discovery, s.Map.ID, "landing", 0)
		if view.Hunt == nil || view.Selected != 5 || len(view.Links) != 5 || !view.Reverse(view.Links[4], "") || atlasStatus(chart.Stops[4], s, "") != "Station found" {
			t.Fatalf("crossing did not add the route to the station: %+v", view)
		}
		if got := atlasDescription(reedbank, s, "landing"); (got == reedbank.Detail) != secret {
			t.Fatalf("secret=%t return hint %q", secret, got)
		}
		s.Step(sim.Command{})
		s.World.Player.X = 48 * sim.Unit
		s.Step(sim.Command{Up: true})
		if got := atlasDescription(reedbank, s, "landing"); got == reedbank.Detail || len(chart.Browse(s.Discovery, s.Map.ID, "", 0).Links) != 5 {
			t.Fatalf("expected one known connection and a return hint, got %q", got)
		}
	}
}

func TestSecretGuidance(t *testing.T) {
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	s, err := expedition.NewCurrent(tu)
	if err != nil {
		t.Fatal(err)
	}
	s.Room("sluice").Secret = true
	if err := s.Quests.Accept(expedition.SluiceContractID); err != nil {
		t.Fatal(err)
	}
	if err := s.Quests.Track(expedition.SluiceContractID, 0); err != nil {
		t.Fatal(err)
	}
	if guide := expeditionGuide(s); guide.target != "" || strings.Contains(guide.direction, "Sluice") || navigationGoal(s, 0) != "" {
		t.Fatalf("undiscovered destination leaked: %+v", guide)
	}
	s.Visited["sluice"] = true
	if guide := expeditionGuide(s); guide.target != "sluice" || navigationGoal(s, 0) == "" {
		t.Fatal("discovering the area did not restore guidance")
	}
	s.Map.Exits[1].Secret = true
	s.World.Player.X = 592 * sim.Unit
	_, exits := minimapMarkers(s)
	chart, err := atlas.Load(s.Route())
	if err != nil {
		t.Fatal(err)
	}
	if len(exits) != 1 || exits[0].To != "cabin" || strings.Contains(navigation(s, chart, -1).cue, "Reedbank") {
		t.Fatal("hidden entrance in minimap or field directions")
	}
	s.Step(sim.Command{Up: true})
	s.Step(sim.Command{})
	s.World.Player.X = 48 * sim.Unit
	s.Step(sim.Command{Up: true})
	if _, exits := minimapMarkers(s); len(exits) != 2 {
		t.Fatal("discovered entrance missing on re-entry")
	}
}

func TestHuntLevels(t *testing.T) {
	m := engineMetrics{}
	for _, tc := range []struct {
		low, high, level    int
		suggested, you, fit string
	}{
		{0, 1, 0, "Suggested Lv 0–1", "You  Lv 0", "In range"},
		{0, 1, 1, "Suggested Lv 0–1", "You  Lv 1", "In range"},
		{1, 1, 0, "Suggested Lv 1", "You  Lv 0", "Below range"},
		{1, 1, 1, "Suggested Lv 1", "You  Lv 1", "In range"},
		{1, 1, 200, "Suggested Lv 1", "You  Lv 200", "Above range"},
		{100, 200, 150, "Suggested Lv 100–200", "You  Lv 150", "In range"},
	} {
		h := atlas.Hunt{Min: tc.low, Max: tc.high}
		suggested, you, fit := huntLevels(h, tc.level)
		if suggested != tc.suggested || you != tc.you || fit != tc.fit {
			t.Errorf("%+v: got %s, %s, %s", tc, suggested, you, fit)
		}
		if !fonts.Fits(m, suggested, 13, 124) || !fonts.Fits(m, you, 13, 72) || !fonts.Fits(m, fit, 12, 72) {
			t.Errorf("card overflow: %+v", tc)
		}
	}
}

func TestHuntCardFit(t *testing.T) {
	route, err := expedition.Load()
	if err != nil {
		t.Fatal(err)
	}
	chart, err := atlas.Load(route)
	if err != nil {
		t.Fatal(err)
	}
	m := engineMetrics{}
	for _, room := range route {
		if len(room.Patrols) == 0 {
			continue
		}
		d := expedition.Discovery{Visited: map[string]bool{room.ID: true}}
		h := chart.Browse(d, room.ID, "", 0).Hunt
		if h == nil {
			t.Fatalf("no hunt at %s", room.ID)
		}
		suggested, _, _ := huntLevels(*h, 0)
		if !fonts.Fits(m, suggested, 13, 124) || !fonts.Fits(m, h.Encounter, 12, 124) || !fonts.Fits(m, h.Advice, 12, 200) {
			t.Errorf("card overflow at %s: %+v", room.ID, h)
		}
	}
}

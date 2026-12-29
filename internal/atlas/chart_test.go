package atlas

import (
	"maps"
	"slices"
	"strings"
	"testing"

	"arcanesteampunk/data"
	"arcanesteampunk/internal/expedition"
)

func TestBranchAndLoop(t *testing.T) {
	// The fork and the two crossings meet at the mill. The unvisited
	// spur sits in the middle of the browse order, off both paths.
	const raw = `{
        "version":1,"region":"test","title":"Test","start":"fork",
        "stops":[
            {"id":"mill","label":"Mill","x":250,"y":110,"detail":"Wheel"},
            {"id":"fork","label":"Fork","x":100,"y":110,"detail":"Sign","charted":true},
            {"id":"spur","label":"Spur","x":320,"y":110,"detail":"Lookout"},
            {"id":"mist","label":"Mist","x":170,"y":70,"detail":"Patrol"},
            {"id":"cliff","label":"Cliff","x":170,"y":160,"detail":"Shelter"}
        ]}`
	room := func(id string, exits ...string) *expedition.Map {
		m := &expedition.Map{ID: id, Width: 640}
		for _, to := range exits {
			m.Exits = append(m.Exits, expedition.Exit{To: to})
		}
		return m
	}
	route := []*expedition.Map{
		room("mill", "mist", "cliff", "spur"), room("mist", "fork", "mill"),
		room("cliff", "fork", "mill"), room("fork", "mist", "cliff"), room("spur", "mill"),
	}
	c, err := compile([]byte(raw), route)
	if err != nil {
		t.Fatal(err)
	}
	want := map[string]bool{"fork-mist": true, "fork-cliff": true, "mist-mill": true, "cliff-mill": true, "mill-spur": true}
	for _, link := range c.Links {
		id := c.Stops[link.From].ID + "-" + c.Stops[link.To].ID
		if !want[id] {
			t.Fatalf("duplicate or invented link %s", id)
		}
		delete(want, id)
	}
	if len(want) != 0 {
		t.Fatalf("lost links: %v", want)
	}

	visited := map[string]bool{"fork": true}
	before := maps.Clone(visited)
	for offset, id := range map[int]string{-1: "cliff", 0: "fork", 1: "mist", 3: "fork"} {
		b := c.Browse(visited, "fork", "", offset)
		if !slices.Equal(b.Visible, []bool{false, true, false, true, true}) || c.Stops[b.Selected].ID != id {
			t.Fatalf("offset %d: %+v", offset, b)
		}
	}
	b := c.Browse(visited, "fork", "mill", -1)
	if b.Selected != 0 || b.Visible[2] || c.Stops[0].Known(visited) || c.Stops[0].Description(visited, "mill") == "Wheel" {
		t.Fatal("contract should identify the mill without revealing its contents or the spur")
	}
	if !maps.Equal(visited, before) {
		t.Fatal("browsing changed discovery")
	}
	visited["mist"] = true
	if b := c.Browse(visited, "mist", "", 0); !b.Visible[0] || b.Visible[2] {
		t.Fatal("expected just one step past mist")
	}
	visited["mill"] = true
	if b := c.Browse(visited, "mill", "", 0); !b.Visible[2] {
		t.Fatal("missing spur after reaching mill")
	}
	route[0].Exits = route[0].Exits[:2]
	route[4].Exits = nil
	if _, err := compile([]byte(raw), route); err == nil {
		t.Fatal("accepted disconnected spur")
	}
}

func TestCaelbridge(t *testing.T) {
	route, err := expedition.Load()
	if err != nil {
		t.Fatal(err)
	}
	c, err := Load(route)
	if err != nil {
		t.Fatal(err)
	}
	if c.Region != "N02" || len(c.Stops) != 8 || len(c.Links) != 7 {
		t.Fatalf("unexpected chart: %+v", c)
	}
	for i, stop := range c.Stops {
		if stop.ID != route[i].ID {
			t.Fatal("profile order changed")
		}
		v := c.Browse(map[string]bool{stop.ID: true}, stop.ID, "", 0)
		if v.Selected != i {
			t.Fatalf("find me at %s", stop.ID)
		}
		for j, visible := range v.Visible {
			if visible != (j < 5 || j <= i+1) {
				t.Fatalf("practice start %s: %v", stop.ID, v.Visible)
			}
		}
		for j, link := range c.Links {
			if v.Reverse(link, "") != (j < i) {
				t.Fatalf("wrong direction at %s, link %d", stop.ID, j)
			}
		}
	}
	v := c.Browse(map[string]bool{"cabin": true}, "cabin", "", 0)
	for _, link := range c.Links[2:4] {
		if v.Reverse(link, "terminal") || !v.Reverse(link, "landing") {
			t.Fatal("ferry legs must follow the voyage")
		}
	}
}

func TestInvalidChart(t *testing.T) {
	route, err := expedition.Load()
	if err != nil {
		t.Fatal(err)
	}
	raw, err := data.FS.ReadFile("world/caelbridge.json")
	if err != nil {
		t.Fatal(err)
	}
	for _, tc := range []struct{ old, repl string }{
		{`"version": 1`, `"version": 2`},
		{`"charted": true`, `"typo": true`},
		{`"id": "plaza"`, `"id": "station"`},
		{`"id": "plaza"`, `"id": "unknown"`},
		{`"start": "station"`, `"start": "orchard"`},
		{`"glyph": 6`, `"glyph": 7`},
		{`"x": 52`, `"x": 0`},
		{`"camera": 960`, `"camera": 3000`},
		{`"targets": ["plaza"]`, `"targets": ["other"]`},
	} {
		bad := strings.Replace(string(raw), tc.old, tc.repl, 1)
		if _, err := compile([]byte(bad), route); err == nil {
			t.Errorf("accepted %s", tc.repl)
		}
	}
}

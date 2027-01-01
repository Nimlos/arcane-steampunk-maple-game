package atlas

import (
	"maps"
	"slices"
	"strings"
	"testing"
	"testing/fstest"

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
	d := expedition.Discovery{Visited: visited}
	before := maps.Clone(visited)
	for offset, id := range map[int]string{-1: "cliff", 0: "fork", 1: "mist", 3: "fork"} {
		b := c.Browse(d, "fork", "", offset)
		if !slices.Equal(b.Visible, []bool{false, true, false, true, true}) || c.Stops[b.Selected].ID != id {
			t.Fatalf("offset %d: %+v", offset, b)
		}
	}
	b := c.Browse(d, "fork", "mill", -1)
	if b.Selected != 0 || b.Visible[2] || len(b.Links) != 0 || c.Stops[0].Knowledge(visited) != Unknown || c.Stops[0].Description(d, "mill") == "Wheel" {
		t.Fatal("contract should identify the mill without revealing its contents or the spur")
	}
	if !maps.Equal(visited, before) {
		t.Fatal("browsing changed discovery")
	}
	visited["mist"] = true
	if b := c.Browse(d, "mist", "", 0); !b.Visible[0] || b.Visible[2] {
		t.Fatal("expected just one step past mist")
	}
	visited["mill"] = true
	if b := c.Browse(d, "mill", "", 0); !b.Visible[2] {
		t.Fatal("missing spur after reaching mill")
	}
	if b := c.Browse(d, "mill", "", 0); len(b.Links) != 0 {
		t.Fatal("two visited stops do not establish a connection")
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
	// The profile follows the published chart even when rooms load backwards.
	slices.Reverse(route)
	c, err := Load(route)
	if err != nil {
		t.Fatal(err)
	}
	if c.Region != "N02" || len(c.Stops) != 8 || len(c.Links) != 7 {
		t.Fatalf("unexpected chart: %+v", c)
	}
	order := []string{"station", "plaza", "terminal", "cabin", "landing", "reedbank", "orchard", "sluice"}
	for i, stop := range c.Stops {
		if stop.ID != order[i] {
			t.Fatal("profile order changed")
		}
		v := c.Browse(expedition.Discovery{Visited: map[string]bool{stop.ID: true}}, stop.ID, "", 0)
		if v.Selected != i || len(v.Links) != 4 {
			t.Fatalf("find me at %s", stop.ID)
		}
		for j, visible := range v.Visible {
			if visible != (j < 5 || (j >= i-1 && j <= i+1)) {
				t.Fatalf("practice start %s: %v", stop.ID, v.Visible)
			}
		}
		for j, link := range v.Links {
			if v.Reverse(link, "") != (i < 5 && j < i) {
				t.Fatalf("wrong direction at %s, link %d", stop.ID, j)
			}
		}
	}
	v := c.Browse(expedition.Discovery{Visited: map[string]bool{"cabin": true}}, "cabin", "", 0)
	for _, link := range c.Links[2:4] {
		if v.Reverse(link, "terminal") || !v.Reverse(link, "landing") {
			t.Fatal("ferry legs must follow the voyage")
		}
	}
}

func chartRoom(t *testing.T, route []*expedition.Map, id string) *expedition.Map {
	t.Helper()
	for _, room := range route {
		if room.ID == id {
			return room
		}
	}
	t.Fatalf("missing room %s", id)
	return nil
}

func TestHomewardDetour(t *testing.T) {
	route, err := expedition.Load()
	if err != nil {
		t.Fatal(err)
	}
	// A hypothetical shortcut changes the full graph's orientation. It
	// must not affect the route home until the traveller actually uses it.
	station, landing := chartRoom(t, route, "station"), chartRoom(t, route, "landing")
	station.Exits = append(station.Exits, expedition.Exit{To: "landing"})
	landing.Exits = append(landing.Exits, expedition.Exit{To: "station"})
	c, err := Load(route)
	if err != nil {
		t.Fatal(err)
	}
	d := expedition.Discovery{Visited: map[string]bool{"station": true, "landing": true}}
	v := c.Browse(d, "landing", "", 0)
	if len(v.Links) != 4 {
		t.Fatal("shortcut appeared without travelling it")
	}
	for _, link := range v.Links {
		from, to := link.From, link.To
		if v.Reverse(link, "") {
			from, to = to, from
		}
		if to != from-1 {
			t.Fatalf("wrong direction %d to %d", from, to)
		}
	}
}

func TestAuthoredStopNotes(t *testing.T) {
	const file = "world/town-01.notes.json"
	files := fstest.MapFS{}
	stop := Stop{ID: "town-01", Detail: "Town"}
	if err := stop.loadNotes(files); err != nil || stop.Detail != "Town" {
		t.Fatal("an unfinished room should retain the map labels")
	}
	files[file] = &fstest.MapFile{Data: []byte(`{"details":"misspelled"}`)}
	if err := stop.loadNotes(files); err == nil || !strings.Contains(err.Error(), file) {
		t.Fatal("invalid notes must identify their source file")
	}
	files[file].Data = []byte(`{"detail":"Meet the crew.","landmarks":{
		"Crane":{"heading":"Quay","detail":"Watch the lift.","panorama":true}
	}}`)
	if err := stop.loadNotes(files); err != nil || stop.Detail != "Meet the crew." || !stop.Landmarks["Crane"].Panorama {
		t.Fatalf("missing authored guidance: %+v, %v", stop, err)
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
		{`["station", "plaza"]`, `["terminal", "plaza"]`},
		{`["station", "plaza"]`, `["station", "terminal"]`},
		{`["station", "plaza"]`, `["landing", "reedbank"]`},
		{`"via": "orchard"`, `"via": "station"`},
		{`"version": 1`, `"version": 2`},
		{`"charted": true`, `"typo": true`},
		{`"id": "plaza"`, `"id": "station"`},
		{`"id": "plaza"`, `"id": "unknown"`},
		{`"start": "station"`, `"start": "orchard"`},
		{`"Train door":`, `"Lost door":`},
		{`"glyph": 6`, `"glyph": 7`},
		{`"x": 52`, `"x": 0`},
		{`"camera": 960`, `"camera": 3000`},
		{`"targets": ["plaza"]`, `"targets": ["other"]`},
		{`"reedbank": {`, `"missing": {`},
		{`"hunts": {`, `"hunts": {"landing": {"min": 1, "max": 1, "advice": "Rest"},`},
		{`"hunts": {`, `"hunts": {"extra": {"min": 1, "max": 1, "advice": "Rest"},`},
	} {
		bad := strings.Replace(string(raw), tc.old, tc.repl, 1)
		if bad == string(raw) {
			t.Errorf("missing test input %q", tc.old)
			continue
		}
		if _, err := compile([]byte(bad), route); err == nil {
			t.Errorf("accepted %s", tc.repl)
		}
	}
}

func TestSecretLocationsAndExits(t *testing.T) {
	route, err := expedition.Load()
	if err != nil {
		t.Fatal(err)
	}
	chartRoom(t, route, "orchard").Secret = true
	chartRoom(t, route, "reedbank").Exits[0].Secret = true
	c, err := Load(route)
	if err != nil {
		t.Fatal(err)
	}
	d := expedition.Discovery{Visited: map[string]bool{"reedbank": true}}
	for offset := -8; offset <= 8; offset++ {
		v := c.Browse(d, "reedbank", "orchard", offset)
		if v.Hunt != nil && v.Hunt.Encounter != "Dewclaw · ordinary" {
			t.Fatal("undiscovered hunt on the chart")
		}
		if v.Visible[6] || v.Selected == 6 || len(v.Links) != 4 || slices.Contains(c.Progress(d.Visited), 6) {
			t.Fatal("hidden area appeared in browsing, target, progress or connections")
		}
	}
	d.Visited["orchard"] = true
	v := c.Browse(d, "orchard", "", 0)
	if !v.Visible[6] || v.Selected != 6 || v.Hunt == nil || len(c.Progress(d.Visited)) != 8 || len(v.Links) != 4 {
		t.Fatal("discovery should reveal only the area")
	}
	landing := chartRoom(t, route, "landing")
	landing.Exits[1].Secret = true
	c, err = Load(route)
	if err != nil {
		t.Fatal(err)
	}
	d = expedition.Discovery{Visited: map[string]bool{"landing": true}}
	if v := c.Browse(d, "landing", "", 0); v.Visible[5] {
		t.Fatal("secret entrance revealed an adjacent question mark")
	}
	landing.Exits[0].Secret = true
	if _, err := Load(route); err == nil {
		t.Fatal("accepted a charted secret connection")
	}
}

func TestHuntRecommendations(t *testing.T) {
	route, err := expedition.Load()
	if err != nil {
		t.Fatal(err)
	}
	c, err := Load(route)
	if err != nil {
		t.Fatal(err)
	}
	// A named destination and an unnamed neighbour both stay blank.
	d := expedition.Discovery{Visited: map[string]bool{"landing": true}}
	for offset, id := range []string{"reedbank", "sluice"} {
		v := c.Browse(d, "landing", "sluice", offset+1)
		if c.Stops[v.Selected].ID != id || v.Hunt != nil {
			t.Fatalf("unvisited %s: %+v", id, v)
		}
	}

	for _, room := range route {
		d.Visited[room.ID] = true
	}
	for i, stop := range c.Stops {
		room := chartRoom(t, route, stop.ID)
		h := c.Browse(d, "station", "sluice", i).Hunt
		if len(room.Patrols) == 0 {
			if h != nil {
				t.Errorf("hunt on safe stop %q", room.ID)
			}
			continue
		}
		p := room.Patrols[0]
		if h == nil || h.Encounter != p.Name+" · "+p.Kind || h.Advice == "" {
			t.Fatalf("expected one entry for repeated patrols in %q, got %+v", room.ID, h)
		}
	}
}

func TestHuntData(t *testing.T) {
	const prefix = `{
		"version":1,"region":"test","title":"Test","start":"bank",
		"stops":[{"id":"bank","label":"Bank","x":100,"y":110,"detail":"River","charted":true}],
		"hunts":{"bank":`
	route := []*expedition.Map{{ID: "bank", Width: 640, Patrols: []expedition.Patrol{
		{Name: "Dewclaw", Kind: "ordinary"}, {Name: "River ram", Kind: "tough"},
	}}}
	load := func(record string) (*Chart, error) {
		return compile([]byte(prefix+record+"}}"), route)
	}
	for _, bad := range []string{
		`{"max":1,"advice":"Jump"}`,
		`{"min":0,"advice":"Jump"}`,
		`{"min":null,"max":1,"advice":"Jump"}`,
		`{"min":-1,"max":1,"advice":"Jump"}`,
		`{"min":2,"max":1,"advice":"Jump"}`,
		`{"min":1,"max":201,"advice":"Jump"}`,
		`{"min":0,"max":1,"advice":"  "}`,
		`{"min":0,"max":1,"advice":"One\nTwo"}`,
	} {
		if _, err := load(bad); err == nil {
			t.Errorf("accepted %s", bad)
		}
	}
	if _, err := load(`{"min":0,"max":0,"advice":"Jump"}`); err != nil {
		t.Errorf("rejected 0–0: %v", err)
	}
	const mixed = `{"min":0,"max":200,"advice":"Jump"}`
	c, err := load(mixed)
	if err != nil {
		t.Fatal(err)
	}
	d := expedition.Discovery{Visited: map[string]bool{"bank": true}}
	h := c.Browse(d, "bank", "", 0).Hunt
	if h == nil || h.Min != 0 || h.Max != 200 || h.Encounter != "River ram · tough" || h.Advice != "Jump" {
		t.Fatalf("missed edited range or patrol: %+v", h)
	}
	route[0].Patrols = nil
	if _, err := load(mixed); err == nil {
		t.Fatal("accepted guidance after patrols were removed")
	}
}

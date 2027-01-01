package main

import (
	"errors"
	"io/fs"
	"testing"

	"arcanesteampunk/internal/atlas"
	"arcanesteampunk/internal/expedition"
	"arcanesteampunk/internal/menu"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/travellerframes"
	"arcanesteampunk/internal/tuning"
)

func TestHuntScenery(t *testing.T) {
	tune, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	s, err := expedition.NewWorld(tune, "n08-h1")
	if err != nil {
		t.Fatal(err)
	}
	frames, _, err := travellerframes.Load()
	if err != nil {
		t.Fatal(err)
	}
	tr := &traveller{atlas: frames}
	a, err := newExpeditionArt(s, tr)
	if err != nil {
		t.Fatal(err)
	}
	for id, l := range a.areas {
		if l.huntPath != "" && id != s.Map.ID && (l.study != nil || l.textures != nil) {
			t.Fatalf("loaded %s at startup", id)
		}
	}
	live := a.areas[s.Map.ID]
	if live.study == nil || live.study.Scene.Title != s.Map.Site.Title || len(live.textures) == 0 {
		t.Fatal("missing initial hunt or incorrect scene alias")
	}
	a.step(s, sim.Command{}, tr)
	clock, first := live.tick, live.textures[0][0]
	g := game{route: s, journey: a}
	local := &atlas.Local{
		Room:   s.Room("bobbin-bank"),
		Points: []atlas.Point{{Kind: atlas.Portal, Preview: &atlas.Stop{ID: "kite-weir"}}},
	}
	if err := g.prepareAtlas(menu.AtlasState{Local: local}); err != nil {
		t.Fatal(err)
	}
	selected, preview := a.areas["bobbin-bank"], a.areas["kite-weir"]
	if selected.study == nil || preview.study == nil || live.textures[0][0] != first || live.tick != clock {
		t.Fatal("local and portal previews must leave the field paused and resident")
	}
	if err := a.prepareHunts("landing", "", ""); err != nil {
		t.Fatal(err)
	}
	for _, l := range []*landscape{live, selected, preview} {
		if l.study != nil || l.textures != nil || l.placed != nil {
			t.Fatal("unused scenery still resident")
		}
	}
	if err := a.prepareHunts(s.Map.ID, "", ""); err != nil {
		t.Fatal(err)
	}
	if live.tick != clock || clock == 0 || live.textures[0][0] == first || a.areas["landing"].study == nil {
		t.Fatal("return should re-upload the scenery at its paused time and keep the opening route")
	}
}

func TestHuntLoadError(t *testing.T) {
	a := expeditionArt{areas: map[string]*landscape{"missing": {huntPath: "scenes/missing/game.json"}}}
	if err := a.prepareHunts("missing", "", ""); !errors.Is(err, fs.ErrNotExist) {
		t.Fatalf("missing scene returned %v", err)
	}
}

package level

import (
	"encoding/json"
	"errors"
	"os"
	"reflect"
	"strings"
	"testing"

	"arcanesteampunk/data"
)

const expeditionPath = "../../data/maps/box-expedition.tmj"

// TestPlayableLoadsExpeditionFromTMJ checks that the map the game loads is the
// committed Tiled JSON file.
func TestPlayableLoadsExpeditionFromTMJ(t *testing.T) {
	m, err := Default()
	if err != nil {
		t.Fatal(err)
	}
	if m.File != data.ExpeditionFile || !strings.HasSuffix(expeditionPath, m.File) {
		t.Errorf("the game loads %q, want the committed %s", m.File, expeditionPath)
	}
	disk, err := LoadFile(expeditionPath)
	if err != nil {
		t.Fatal(err)
	}
	disk.File = m.File
	if !reflect.DeepEqual(m, disk) {
		t.Error("the built-in map differs from the committed .tmj file")
	}
	if m.TileSize != 16 || m.W != 80 || m.H != 23 {
		t.Errorf("the map is %dx%d tiles of %d pixels, want 80x23 of 16", m.W, m.H, m.TileSize)
	}
}

// TestMapSuppliesTerrainAndPlacements checks the terrain and placements the
// playable expedition needs: the yard, the old pipe across the ravine with one
// tough monster on it, and the spring beyond.
func TestMapSuppliesTerrainAndPlacements(t *testing.T) {
	m, err := Default()
	if err != nil {
		t.Fatal(err)
	}
	const ground, pipeRow = 18, 16
	solid := func(what string, tx, ty int, want bool) {
		t.Helper()
		if m.SolidAt(tx, ty) != want {
			t.Errorf("%s: tile (%d, %d) solid is %v, want %v", what, tx, ty, !want, want)
		}
	}
	for tx := 1; tx <= 34; tx++ {
		solid("yard ground", tx, ground, true)
	}
	for tx := 35; tx <= 54; tx++ {
		solid("pipe", tx, pipeRow, true)
		for ty := pipeRow + 1; ty < m.H; ty++ {
			solid("ravine under the pipe", tx, ty, false)
		}
	}
	for tx := 55; tx <= 78; tx++ {
		solid("spring ground", tx, ground, true)
	}
	for ty := range m.H {
		solid("left wall", 0, ty, true)
		solid("right wall", m.W-1, ty, true)
	}

	if m.Spawn != (Point{X: 136, Y: 288}) {
		t.Errorf("spawn is %+v, want (136, 288) in the yard", m.Spawn)
	}
	var lastRight int
	for _, name := range Areas {
		a, ok := m.Area(name)
		if !ok {
			t.Fatalf("no area %q", name)
		}
		if a.Rect.X < lastRight {
			t.Errorf("area %q starts at x %d, before the previous area ends at %d", name, a.Rect.X, lastRight)
		}
		lastRight = a.Rect.X + a.Rect.W
	}
	yard, _ := m.Area(AreaYard)
	if !yard.Rect.Contains(m.Spawn) {
		t.Error("the spawn is not in the yard")
	}
	for name, want := range map[string]int{AreaYard: 3, AreaPipe: 1, AreaSpring: 4} {
		mons := m.MonstersIn(name)
		if len(mons) != want {
			t.Errorf("area %q has %d monsters, want %d", name, len(mons), want)
		}
		for _, mo := range mons {
			tx, ty := mo.At.X/m.TileSize, mo.At.Y/m.TileSize
			if !m.SolidAt(tx, ty) || m.SolidAt(tx, ty-1) {
				t.Errorf("monster %d at %+v does not stand on terrain", mo.ID, mo.At)
			}
		}
	}
	if pipe := m.MonstersIn(AreaPipe); len(pipe) == 1 && pipe[0].At.Y != pipeRow*m.TileSize {
		t.Errorf("the pipe's monster stands at y %d, want on the pipe at %d", pipe[0].At.Y, pipeRow*m.TileSize)
	}
	// Both kinds appear: the tough monster on the pipe, ordinary ones elsewhere.
	for _, mo := range m.Monsters {
		want := KindOrdinary
		if mo.Area == AreaPipe {
			want = KindTough
		}
		if mo.Kind != want {
			t.Errorf("monster %d in the %s is %q, want %q", mo.ID, mo.Area, mo.Kind, want)
		}
	}
}

// edit loads the committed map as generic JSON, applies f, and parses the
// result.
func edit(t *testing.T, f func(m map[string]any)) error {
	t.Helper()
	b, err := os.ReadFile(expeditionPath)
	if err != nil {
		t.Fatal(err)
	}
	var m map[string]any
	if err := json.Unmarshal(b, &m); err != nil {
		t.Fatal(err)
	}
	f(m)
	if b, err = json.Marshal(m); err != nil {
		t.Fatal(err)
	}
	_, err = Parse("edited.tmj", b)
	return err
}

func layer(m map[string]any, name string) map[string]any {
	for _, l := range m["layers"].([]any) {
		if l := l.(map[string]any); l["name"] == name {
			return l
		}
	}
	panic("no layer " + name)
}

func objects(m map[string]any) []any { return layer(m, PlacementsLayer)["objects"].([]any) }

func object(m map[string]any, typ string) map[string]any {
	for _, o := range objects(m) {
		if o := o.(map[string]any); o["type"] == typ {
			return o
		}
	}
	panic("no object " + typ)
}

func TestBadMapsAreErrors(t *testing.T) {
	tests := []struct {
		name string
		edit func(m map[string]any)
		want string
	}{
		{"isometric", func(m map[string]any) { m["orientation"] = "isometric" }, "orientation"},
		{"infinite", func(m map[string]any) { m["infinite"] = true }, "infinite"},
		{"no terrain", func(m map[string]any) { layer(m, TerrainLayer)["name"] = "ground" }, `no tile layer named "terrain"`},
		{"base64", func(m map[string]any) { layer(m, TerrainLayer)["encoding"] = "base64" }, "CSV"},
		{"short data", func(m map[string]any) {
			l := layer(m, TerrainLayer)
			l["data"] = l["data"].([]any)[1:]
		}, "tiles, want"},
		// 2^32 by 2^32 tiles multiply to 0 in an int, which matched the
		// empty data and crashed at the spawn.
		{"tile count overflows", func(m map[string]any) {
			const huge = 4294967296
			m["width"], m["height"], m["tilewidth"], m["tileheight"] = huge, huge, 1, 1
			l := layer(m, TerrainLayer)
			l["width"], l["height"], l["data"] = huge, huge, []any{}
		}, "the layer has 0 tiles, want 4294967296x4294967296"},
		{"unknown type", func(m map[string]any) { object(m, TypeSpawn)["type"] = "player" }, "unknown type"},
		{"no spawn", func(m map[string]any) {
			var keep []any
			for _, o := range objects(m) {
				if o.(map[string]any)["type"] != TypeSpawn {
					keep = append(keep, o)
				}
			}
			layer(m, PlacementsLayer)["objects"] = keep
		}, "0 spawn objects"},
		{"two spawns", func(m map[string]any) {
			l := layer(m, PlacementsLayer)
			s := map[string]any{"id": 99, "type": TypeSpawn, "point": true, "x": 200, "y": 288}
			l["objects"] = append(objects(m), s)
		}, "2 spawn objects"},
		{"spawn in terrain", func(m map[string]any) { object(m, TypeSpawn)["y"] = 300 }, "inside solid terrain"},
		{"spawn off the map", func(m map[string]any) { object(m, TypeSpawn)["x"] = -5 }, "outside the map"},
		{"half pixel", func(m map[string]any) { object(m, TypeSpawn)["x"] = 136.5 }, "whole pixels"},
		{"monster without area", func(m map[string]any) { delete(object(m, TypeMonster), "properties") }, `no "area" property`},
		{"monster without kind", func(m map[string]any) {
			object(m, TypeMonster)["properties"] = []any{map[string]any{"name": "area", "type": "string", "value": AreaYard}}
		}, `no "kind" property`},
		{"monster of unknown kind", func(m map[string]any) {
			object(m, TypeMonster)["properties"] = []any{
				map[string]any{"name": "area", "type": "string", "value": AreaYard},
				map[string]any{"name": "kind", "type": "string", "value": "boss"},
			}
		}, `kind "boss" is unknown`},
		{"monster in another area", func(m map[string]any) {
			object(m, TypeMonster)["properties"] = []any{
				map[string]any{"name": "area", "type": "string", "value": AreaSpring},
				map[string]any{"name": "kind", "type": "string", "value": KindOrdinary},
			}
		}, "outside its area"},
		{"missing area", func(m map[string]any) { object(m, TypeArea)["name"] = "hut" }, `no area named "yard"`},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			err := edit(t, tt.edit)
			var le *Error
			if !errors.As(err, &le) || le.File != "edited.tmj" {
				t.Fatalf("got %v, want an *Error naming edited.tmj", err)
			}
			if !strings.Contains(err.Error(), tt.want) {
				t.Errorf("got %q, want it to mention %q", err, tt.want)
			}
		})
	}
	if err := edit(t, func(map[string]any) {}); err != nil {
		t.Errorf("the unedited map fails: %v", err)
	}
}

func TestClassNamesThePlacementType(t *testing.T) {
	err := edit(t, func(m map[string]any) {
		for _, o := range objects(m) {
			o := o.(map[string]any)
			o["class"], o["type"] = o["type"], ""
		}
	})
	if err != nil {
		t.Errorf("a map saved with \"class\" fails: %v", err)
	}
}

// TestErrorsSayWhere checks that an error splits into the place in the map
// and the reason, so a tool can report them apart.
func TestErrorsSayWhere(t *testing.T) {
	tests := []struct {
		name   string
		edit   func(m map[string]any)
		where  string
		reason string
	}{
		{"isometric", func(m map[string]any) { m["orientation"] = "isometric" }, "", `orientation is "isometric"`},
		{"base64", func(m map[string]any) { layer(m, TerrainLayer)["encoding"] = "base64" }, `layer "terrain"`, `encoding is "base64"`},
		{"spawn in terrain", func(m map[string]any) {
			o := object(m, TypeSpawn)
			o["id"], o["y"] = 41, 300
		}, `layer "placements", object 41 (spawn)`, "at (136, 300) is inside solid terrain"},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			err := edit(t, tt.edit)
			var le *Error
			if !errors.As(err, &le) {
				t.Fatalf("got %v, want an *Error", err)
			}
			if le.Where != tt.where || !strings.HasPrefix(le.Err.Error(), tt.reason) {
				t.Errorf("got where %q, reason %q; want %q, %q", le.Where, le.Err, tt.where, tt.reason)
			}
		})
	}
}

// Package level loads the box expedition's map from a Tiled JSON (.tmj) file.
//
// The map has a tile layer "terrain", whose non-empty tiles are solid ground,
// and an object layer "placements", whose objects place the player, the
// monsters, and the expedition's areas. Every length is in pixels, with the
// origin at the map's top-left corner and y growing downward.
package level

import (
	"bytes"
	"encoding/json"
	"errors"
	"fmt"
	"io/fs"
	"os"
	"sort"

	"arcanesteampunk/data"
)

// The layer names the loader reads.
const (
	TerrainLayer    = "terrain"
	PlacementsLayer = "placements"
)

// The placement types, set in each Tiled object's Class (or Type) field.
const (
	// TypeSpawn is a point where the player starts. A map has exactly one.
	TypeSpawn = "spawn"
	// TypeMonster is a point where a monster starts. Its "area" property names
	// the area it belongs to.
	TypeMonster = "monster"
	// TypeArea is a named rectangle of the expedition, such as the yard.
	TypeArea = "area"
)

// The expedition's areas, from docs/vision.md: a maintenance yard of familiar
// hunting ground, an old steam pipe across a ravine with a tough monster on it,
// and a sheltered spring beyond.
const (
	AreaYard   = "yard"
	AreaPipe   = "pipe"
	AreaSpring = "spring"
)

// Areas lists the areas every expedition map must place, in travel order.
var Areas = []string{AreaYard, AreaPipe, AreaSpring}

// Point is a position in pixels.
type Point struct{ X, Y int }

// Rect is a rectangle in pixels. X and Y are its top-left corner.
type Rect struct{ X, Y, W, H int }

// Contains reports whether p lies inside r.
func (r Rect) Contains(p Point) bool {
	return p.X >= r.X && p.X < r.X+r.W && p.Y >= r.Y && p.Y < r.Y+r.H
}

// Monster is a monster's starting placement.
type Monster struct {
	// ID is the Tiled object ID.
	ID int
	// At is the point under the monster's feet.
	At Point
	// Area names the area the monster belongs to.
	Area string
}

// Area is a named part of the expedition.
type Area struct {
	Name string
	Rect Rect
}

// Map is a loaded expedition map.
type Map struct {
	// File is the name the map was read from.
	File string
	// TileSize is the width and height of a tile in pixels.
	TileSize int
	// W and H are the map's size in tiles.
	W, H int
	// Solid holds one entry per tile, row by row: true where the terrain is
	// solid. len(Solid) == W*H.
	Solid []bool
	// Spawn is the point under the player's feet when they start.
	Spawn Point
	// Monsters are sorted by ID.
	Monsters []Monster
	// Areas are sorted by name.
	Areas []Area
}

// SolidAt reports whether the tile at column tx and row ty is solid. A tile
// outside the map is not.
func (m *Map) SolidAt(tx, ty int) bool {
	if tx < 0 || ty < 0 || tx >= m.W || ty >= m.H {
		return false
	}
	return m.Solid[ty*m.W+tx]
}

// PixelW and PixelH are the map's size in pixels.
func (m *Map) PixelW() int { return m.W * m.TileSize }

// PixelH is the map's height in pixels.
func (m *Map) PixelH() int { return m.H * m.TileSize }

// Area returns the area named name.
func (m *Map) Area(name string) (Area, bool) {
	for _, a := range m.Areas {
		if a.Name == name {
			return a, true
		}
	}
	return Area{}, false
}

// MonstersIn returns the monsters of the area named name, sorted by ID.
func (m *Map) MonstersIn(name string) []Monster {
	var out []Monster
	for _, mo := range m.Monsters {
		if mo.Area == name {
			out = append(out, mo)
		}
	}
	return out
}

// Error is a map file that could not be read, parsed, or checked.
type Error struct {
	// File is the name of the map file.
	File string
	Err  error
}

func (e *Error) Error() string { return e.File + ": " + e.Err.Error() }

func (e *Error) Unwrap() error { return e.Err }

// Default loads the box expedition built into the game.
func Default() (*Map, error) {
	return Load(data.FS, data.ExpeditionFile)
}

// Load reads the map file name from fsys.
func Load(fsys fs.FS, name string) (*Map, error) {
	b, err := fs.ReadFile(fsys, name)
	if err != nil {
		return nil, &Error{File: name, Err: err}
	}
	return Parse(name, b)
}

// LoadFile reads the map file at path on disk.
func LoadFile(path string) (*Map, error) {
	b, err := os.ReadFile(path)
	if err != nil {
		return nil, &Error{File: path, Err: err}
	}
	return Parse(path, b)
}

// The parts of the Tiled JSON map format the loader reads. Tiled writes more
// keys, which the loader ignores.
type tmj struct {
	Type        string     `json:"type"`
	Orientation string     `json:"orientation"`
	Infinite    bool       `json:"infinite"`
	Width       int        `json:"width"`
	Height      int        `json:"height"`
	TileWidth   int        `json:"tilewidth"`
	TileHeight  int        `json:"tileheight"`
	Layers      []tmjLayer `json:"layers"`
}

type tmjLayer struct {
	Type        string      `json:"type"`
	Name        string      `json:"name"`
	Width       int         `json:"width"`
	Height      int         `json:"height"`
	Encoding    string      `json:"encoding"`
	Compression string      `json:"compression"`
	Data        []uint32    `json:"data"`
	Objects     []tmjObject `json:"objects"`
}

type tmjObject struct {
	ID int `json:"id"`
	// Type is the object's class. Tiled 1.9 writes it as "class", and
	// other versions as "type".
	Type       string        `json:"type"`
	Class      string        `json:"class"`
	Name       string        `json:"name"`
	X          float64       `json:"x"`
	Y          float64       `json:"y"`
	Width      float64       `json:"width"`
	Height     float64       `json:"height"`
	Point      bool          `json:"point"`
	Properties []tmjProperty `json:"properties"`
}

type tmjProperty struct {
	Name  string          `json:"name"`
	Type  string          `json:"type"`
	Value json.RawMessage `json:"value"`
}

// Parse decodes the Tiled JSON map in b, read from the file name, and checks
// it. Every error is an *Error that names the file.
func Parse(name string, b []byte) (*Map, error) {
	m, err := parse(b)
	if err != nil {
		return nil, &Error{File: name, Err: err}
	}
	m.File = name
	return m, nil
}

func parse(b []byte) (*Map, error) {
	var t tmj
	if err := json.NewDecoder(bytes.NewReader(b)).Decode(&t); err != nil {
		return nil, fmt.Errorf("not a Tiled JSON map: %w", err)
	}
	switch {
	case t.Type != "map":
		return nil, fmt.Errorf("type is %q, want \"map\"", t.Type)
	case t.Orientation != "orthogonal":
		return nil, fmt.Errorf("orientation is %q, want \"orthogonal\"", t.Orientation)
	case t.Infinite:
		return nil, errors.New("the map is infinite; turn off Infinite in Tiled's map properties")
	case t.Width <= 0 || t.Height <= 0:
		return nil, fmt.Errorf("the map is %dx%d tiles, want at least 1x1", t.Width, t.Height)
	case t.TileWidth <= 0 || t.TileWidth != t.TileHeight:
		return nil, fmt.Errorf("tiles are %dx%d pixels, want square tiles", t.TileWidth, t.TileHeight)
	}
	m := &Map{TileSize: t.TileWidth, W: t.Width, H: t.Height}

	var terrain, placements *tmjLayer
	for i := range t.Layers {
		l := &t.Layers[i]
		switch l.Name {
		case TerrainLayer:
			if terrain != nil {
				return nil, fmt.Errorf("two layers are named %q", TerrainLayer)
			}
			terrain = l
		case PlacementsLayer:
			if placements != nil {
				return nil, fmt.Errorf("two layers are named %q", PlacementsLayer)
			}
			placements = l
		}
	}
	if terrain == nil {
		return nil, fmt.Errorf("no tile layer named %q", TerrainLayer)
	}
	if placements == nil {
		return nil, fmt.Errorf("no object layer named %q", PlacementsLayer)
	}
	if err := m.readTerrain(terrain); err != nil {
		return nil, fmt.Errorf("layer %q: %w", TerrainLayer, err)
	}
	if err := m.readPlacements(placements); err != nil {
		return nil, fmt.Errorf("layer %q: %w", PlacementsLayer, err)
	}
	return m, nil
}

func (m *Map) readTerrain(l *tmjLayer) error {
	switch {
	case l.Type != "tilelayer":
		return fmt.Errorf("type is %q, want \"tilelayer\"", l.Type)
	case l.Encoding != "" && l.Encoding != "csv":
		return fmt.Errorf("encoding is %q; set Tiled's tile layer format to CSV", l.Encoding)
	case l.Compression != "":
		return fmt.Errorf("compression is %q; set Tiled's tile layer format to CSV", l.Compression)
	case l.Width != m.W || l.Height != m.H:
		return fmt.Errorf("the layer is %dx%d tiles, want the map's %dx%d", l.Width, l.Height, m.W, m.H)
	case len(l.Data) != m.W*m.H:
		return fmt.Errorf("the layer has %d tiles, want %d", len(l.Data), m.W*m.H)
	}
	m.Solid = make([]bool, len(l.Data))
	for i, gid := range l.Data {
		m.Solid[i] = gid != 0
	}
	return nil
}

func (m *Map) readPlacements(l *tmjLayer) error {
	if l.Type != "objectgroup" {
		return fmt.Errorf("type is %q, want \"objectgroup\"", l.Type)
	}
	spawns := 0
	for _, o := range l.Objects {
		kind := o.Type
		if kind == "" {
			kind = o.Class
		}
		where := fmt.Sprintf("object %d (%s)", o.ID, kind)
		props, err := stringProps(o.Properties)
		if err != nil {
			return fmt.Errorf("%s: %w", where, err)
		}
		at := Point{X: int(o.X), Y: int(o.Y)}
		if float64(at.X) != o.X || float64(at.Y) != o.Y || float64(int(o.Width)) != o.Width || float64(int(o.Height)) != o.Height {
			return fmt.Errorf("%s: is not on whole pixels; turn on Snap to Pixels in Tiled", where)
		}
		switch kind {
		case TypeSpawn, TypeMonster:
			if !o.Point {
				return fmt.Errorf("%s: is not a point object", where)
			}
			if !m.bounds().Contains(at) {
				return fmt.Errorf("%s: at (%d, %d) is outside the map", where, at.X, at.Y)
			}
			if m.solidPixel(at.X, at.Y-1) {
				return fmt.Errorf("%s: at (%d, %d) is inside solid terrain", where, at.X, at.Y)
			}
			if kind == TypeSpawn {
				spawns++
				m.Spawn = at
				continue
			}
			if props["area"] == "" {
				return fmt.Errorf("%s: has no \"area\" property", where)
			}
			m.Monsters = append(m.Monsters, Monster{ID: o.ID, At: at, Area: props["area"]})
		case TypeArea:
			r := Rect{X: at.X, Y: at.Y, W: int(o.Width), H: int(o.Height)}
			if o.Point || r.W <= 0 || r.H <= 0 {
				return fmt.Errorf("%s: is not a rectangle", where)
			}
			if o.Name == "" {
				return fmt.Errorf("%s: has no name", where)
			}
			if _, dup := m.Area(o.Name); dup {
				return fmt.Errorf("%s: a second area is named %q", where, o.Name)
			}
			m.Areas = append(m.Areas, Area{Name: o.Name, Rect: r})
		default:
			return fmt.Errorf("%s: unknown type; want %s, %s, or %s", where, TypeSpawn, TypeMonster, TypeArea)
		}
	}
	if spawns != 1 {
		return fmt.Errorf("%d %s objects, want exactly 1", spawns, TypeSpawn)
	}
	sort.Slice(m.Monsters, func(i, j int) bool { return m.Monsters[i].ID < m.Monsters[j].ID })
	sort.Slice(m.Areas, func(i, j int) bool { return m.Areas[i].Name < m.Areas[j].Name })
	for _, name := range Areas {
		if _, ok := m.Area(name); !ok {
			return fmt.Errorf("no %s named %q", TypeArea, name)
		}
	}
	for _, mo := range m.Monsters {
		a, ok := m.Area(mo.Area)
		if !ok {
			return fmt.Errorf("object %d (%s): area %q is not on the map", mo.ID, TypeMonster, mo.Area)
		}
		if !a.Rect.Contains(mo.At) {
			return fmt.Errorf("object %d (%s): at (%d, %d) is outside its area %q", mo.ID, TypeMonster, mo.At.X, mo.At.Y, mo.Area)
		}
	}
	return nil
}

// bounds is the whole map in pixels.
func (m *Map) bounds() Rect { return Rect{W: m.PixelW(), H: m.PixelH()} }

// solidPixel reports whether the pixel at (x, y) is in a solid tile.
func (m *Map) solidPixel(x, y int) bool {
	if x < 0 || y < 0 {
		return false
	}
	return m.SolidAt(x/m.TileSize, y/m.TileSize)
}

// stringProps reads custom properties of type string.
func stringProps(ps []tmjProperty) (map[string]string, error) {
	out := make(map[string]string, len(ps))
	for _, p := range ps {
		if p.Type != "" && p.Type != "string" {
			return nil, fmt.Errorf("property %q is a %s, want a string", p.Name, p.Type)
		}
		var s string
		if err := json.Unmarshal(p.Value, &s); err != nil {
			return nil, fmt.Errorf("property %q: %w", p.Name, err)
		}
		out[p.Name] = s
	}
	return out, nil
}

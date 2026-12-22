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
	"slices"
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
	// the area it belongs to, and its "kind" property its kind.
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

// The monster kinds a marker's "kind" property can name. The tuning file tunes
// each one under the same name.
const (
	// KindOrdinary is the common monster of the yard and the spring.
	KindOrdinary = "ordinary"
	// KindTough is the tough monster that roams the pipe.
	KindTough = "tough"
)

// MonsterKinds lists every monster kind.
var MonsterKinds = []string{KindOrdinary, KindTough}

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
	// Kind is the monster's kind, one of MonsterKinds.
	Kind string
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
	// Tops, when present, parallels Solid and marks one-way surfaces at
	// the top edge of each tile. They never obstruct movement from below.
	Tops []bool
	// Spawn is the point under the player's feet when they start.
	Spawn Point
	// Monsters are sorted by ID.
	Monsters []Monster
	// Areas are sorted by name.
	Areas []Area
}

// TopAt reports whether the tile has a one-way surface.
func (m *Map) TopAt(tx, ty int) bool {
	return m.Tops != nil && tx >= 0 && ty >= 0 && tx < m.W && ty < m.H && m.Tops[ty*m.W+tx]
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
	// Where is the place in the map, such as `layer "placements", object 7
	// (spawn)`, or "" when the error is about the whole map.
	Where string
	// Err is the reason, without the file or the place.
	Err error
}

func (e *Error) Error() string {
	if e.Where == "" {
		return e.File + ": " + e.Err.Error()
	}
	return e.File + ": " + e.Where + ": " + e.Err.Error()
}

// located is an error at a place in the map.
type located struct {
	where string
	err   error
}

func (l *located) Error() string { return l.where + ": " + l.err.Error() }

func (l *located) Unwrap() error { return l.err }

func at(where string, err error) error { return &located{where: where, err: err} }

// inLayer places err, which may already have a place, in the layer named name.
func inLayer(name string, err error) error {
	where := fmt.Sprintf("layer %q", name)
	if l, ok := err.(*located); ok {
		return at(where+", "+l.where, l.err)
	}
	return at(where, err)
}

// objectName names a placement object.
func objectName(id int, kind string) string { return fmt.Sprintf("object %d (%s)", id, kind) }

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
		e := &Error{File: name, Err: err}
		if l, ok := err.(*located); ok {
			e.Where, e.Err = l.where, l.err
		}
		return nil, e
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
		return nil, inLayer(TerrainLayer, err)
	}
	if err := m.readPlacements(placements); err != nil {
		return nil, inLayer(PlacementsLayer, err)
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
	// Compare without multiplying: m.W*m.H can overflow. m.W is above 0.
	case len(l.Data)%m.W != 0 || len(l.Data)/m.W != m.H:
		return fmt.Errorf("the layer has %d tiles, want %dx%d", len(l.Data), m.W, m.H)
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
		where := objectName(o.ID, kind)
		props, err := stringProps(o.Properties)
		if err != nil {
			return at(where, err)
		}
		pos := Point{X: int(o.X), Y: int(o.Y)}
		if float64(pos.X) != o.X || float64(pos.Y) != o.Y || float64(int(o.Width)) != o.Width || float64(int(o.Height)) != o.Height {
			return at(where, errors.New("is not on whole pixels; turn on Snap to Pixels in Tiled"))
		}
		switch kind {
		case TypeSpawn, TypeMonster:
			if !o.Point {
				return at(where, errors.New("is not a point object"))
			}
			if !m.bounds().Contains(pos) {
				return at(where, fmt.Errorf("at (%d, %d) is outside the map", pos.X, pos.Y))
			}
			if m.solidPixel(pos.X, pos.Y-1) {
				return at(where, fmt.Errorf("at (%d, %d) is inside solid terrain", pos.X, pos.Y))
			}
			if kind == TypeSpawn {
				spawns++
				m.Spawn = pos
				continue
			}
			if props["area"] == "" {
				return at(where, errors.New(`has no "area" property`))
			}
			if props["kind"] == "" {
				return at(where, fmt.Errorf(`has no "kind" property; want %s or %s`, KindOrdinary, KindTough))
			}
			if !slices.Contains(MonsterKinds, props["kind"]) {
				return at(where, fmt.Errorf(`kind %q is unknown; want %s or %s`, props["kind"], KindOrdinary, KindTough))
			}
			m.Monsters = append(m.Monsters, Monster{ID: o.ID, At: pos, Area: props["area"], Kind: props["kind"]})
		case TypeArea:
			r := Rect{X: pos.X, Y: pos.Y, W: int(o.Width), H: int(o.Height)}
			if o.Point || r.W <= 0 || r.H <= 0 {
				return at(where, errors.New("is not a rectangle"))
			}
			if o.Name == "" {
				return at(where, errors.New("has no name"))
			}
			if _, dup := m.Area(o.Name); dup {
				return at(where, fmt.Errorf("a second area is named %q", o.Name))
			}
			m.Areas = append(m.Areas, Area{Name: o.Name, Rect: r})
		default:
			return at(where, fmt.Errorf("unknown type; want %s, %s, or %s", TypeSpawn, TypeMonster, TypeArea))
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
			return at(objectName(mo.ID, TypeMonster), fmt.Errorf("area %q is not on the map", mo.Area))
		}
		if !a.Rect.Contains(mo.At) {
			return at(objectName(mo.ID, TypeMonster), fmt.Errorf("at (%d, %d) is outside its area %q", mo.At.X, mo.At.Y, mo.Area))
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

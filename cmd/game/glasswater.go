package main

import (
	"fmt"
	"image"
	"image/color"
	"log"
	"os"
	"runtime"
	"runtime/debug"
	"time"

	"github.com/hajimehoshi/ebiten/v2"

	"arcanesteampunk/docs/art"
	"arcanesteampunk/internal/glasswater"
	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/playtest"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/view"
)

// The Glasswater station scene is the expedition's backdrop in the two
// illustrated looks (V). The grey box look draws the grey terrain. It draws
// the owner-approved scene's scenery, terrain, bridge and props from its
// definition; the traveller and the monsters stay live. In the collision look
// the terrain tiles are outlined, and a cross marks the feet anchor of the
// player and of each monster. The platform and arena rooms and any other map
// keep the grey terrain. The scene reads the camera and the tick count and
// changes no simulation state.
//
// Setting ARCANE_FRAMESTATS to 1 logs the machine, the revision and, after each
// 120 frames drawn at one camera position, that camera X, the average and worst
// time of drawing the scene and the heap allocations per frame, to standard
// error.
const frameStatsEnv = "ARCANE_FRAMESTATS"

var (
	collisionColor = color.RGBA{R: 255, G: 90, B: 200, A: 255}
	anchorColor    = color.RGBA{R: 90, G: 255, B: 240, A: 255}
)

// sceneView holds the textures of the backdrop's frames and what drawing
// needs between frames.
type sceneView struct {
	back   *glasswater.Backdrop
	frames [][]*ebiten.Image // per layer, per frame
	placed []glasswater.Placement
	// ticks counts the expedition's simulation ticks, the scene's clock.
	ticks int

	stats   glasswater.Stats
	logging bool
}

func newSceneView() (*sceneView, error) {
	b, err := glasswater.Load(art.FS)
	if err != nil {
		return nil, fmt.Errorf("glasswater scene: %w", err)
	}
	s := &sceneView{back: b, placed: make([]glasswater.Placement, 0, len(b.Layers)), logging: os.Getenv(frameStatsEnv) == "1"}
	for _, sp := range b.Sprites {
		var fs []*ebiten.Image
		for _, f := range sp.Frames {
			fs = append(fs, ebiten.NewImageFromImage(f))
		}
		s.frames = append(s.frames, fs)
	}
	if s.logging {
		rev := "unknown"
		if bi, ok := debug.ReadBuildInfo(); ok {
			for _, kv := range bi.Settings {
				if kv.Key == "vcs.revision" {
					rev = kv.Value
				}
			}
		}
		log.Printf("framestats: %s/%s %d CPUs %s revision %s", runtime.GOOS, runtime.GOARCH, runtime.NumCPU(), runtime.Version(), rev)
	}
	return s, nil
}

// step counts one expedition tick.
func (s *sceneView) step() { s.ticks++ }

// sceneActive reports whether the scene replaces the grey terrain: in an
// illustrated look, in the expedition, on the map the art was made for.
func (t *traveller) sceneActive(room playtest.Room, m *level.Map) bool {
	return t.mode != lookBox && room == playtest.Expedition && t.scene != nil && glasswater.Fits(m.PixelW(), m.PixelH())
}

// draw draws the backdrop into dst, the world viewport.
func (s *sceneView) draw(dst *ebiten.Image, camX, camY int) {
	var before, after runtime.MemStats
	if s.logging {
		runtime.ReadMemStats(&before)
	}
	start := time.Now()
	s.placed = s.back.Place(s.placed, camX, camY, view.WorldWidth, view.WorldHeight, glasswater.Ms(s.ticks))
	for _, p := range s.placed {
		op := &ebiten.DrawImageOptions{}
		op.GeoM.Translate(float64(p.X), float64(p.Y))
		dst.DrawImage(s.frames[p.Layer][p.Frame], op)
	}
	if !s.logging {
		return
	}
	elapsed := time.Since(start)
	runtime.ReadMemStats(&after)
	s.stats.Add(camX, elapsed, after.Mallocs-before.Mallocs)
	if s.stats.Due() {
		avg, worst, allocs, n := s.stats.Summary()
		log.Printf("framestats: camera x %d: scene draw avg %d us max %d us allocs/frame %.1f (%d frames, tick %d)",
			s.stats.CamX(), avg.Microseconds(), worst.Microseconds(), allocs, n, s.ticks)
	}
}

// outlineTerrain outlines the edges where solid tiles meet open space, the
// collision the simulation uses, over the art.
func outlineTerrain(dst *ebiten.Image, m *level.Map, camX, camY int) {
	ts := m.TileSize
	for ty := max(0, camY/ts); ty <= min(m.H-1, (camY+view.WorldHeight)/ts); ty++ {
		for tx := max(0, camX/ts); tx <= min(m.W-1, (camX+view.WorldWidth)/ts); tx++ {
			if !m.SolidAt(tx, ty) {
				continue
			}
			x, y := tx*ts-camX, ty*ts-camY
			if !m.SolidAt(tx, ty-1) {
				fillRect(dst, image.Rect(x, y, x+ts, y+1), collisionColor)
			}
			if !m.SolidAt(tx, ty+1) {
				fillRect(dst, image.Rect(x, y+ts-1, x+ts, y+ts), collisionColor)
			}
			if !m.SolidAt(tx-1, ty) {
				fillRect(dst, image.Rect(x, y, x+1, y+ts), collisionColor)
			}
			if !m.SolidAt(tx+1, ty) {
				fillRect(dst, image.Rect(x+ts-1, y, x+ts, y+ts), collisionColor)
			}
		}
	}
}

// drawAnchors marks the feet anchor of the player and of each monster that is
// still there with a cross at the point the simulation treats as its feet.
func drawAnchors(dst *ebiten.Image, w *sim.World, camX, camY int) {
	cross := func(x, y int) {
		fillRect(dst, image.Rect(x-4, y, x+5, y+1), anchorColor)
		fillRect(dst, image.Rect(x, y-4, x+1, y+5), anchorColor)
	}
	cross(pixels(w.Player.X)-camX, pixels(w.Player.Y)-camY)
	for i := range w.Monsters {
		if m := &w.Monsters[i]; !m.Removed {
			cross(pixels(m.X)-camX, pixels(m.Y)-camY)
		}
	}
}

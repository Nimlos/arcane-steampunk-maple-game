package main

import (
	"fmt"
	"image"
	"image/color"
	"log"
	"runtime"
	"time"

	"github.com/hajimehoshi/ebiten/v2"
	"github.com/hajimehoshi/ebiten/v2/ebitenutil"
	"github.com/hajimehoshi/ebiten/v2/inpututil"

	"arcanesteampunk/docs/art"
	"arcanesteampunk/internal/scenestudy"
	"arcanesteampunk/internal/view"
)

// The Meridian Gateway study is an isolated view. 4 opens it and 1, 2 or 3
// return to the rooms. Left and right pan the camera, V cycles the view
// (whole scene at 1x, 2x crop, reference, split) and T shows frame time and
// allocations. The study reads no world state and the world does not step
// while it is open.
const (
	studyKey     = ebiten.KeyDigit4
	studyViewKey = ebiten.KeyV
	studyStatKey = ebiten.KeyT
)

const statWindow = 120 // frames the on-screen statistics average over

var studyBackdrop = color.RGBA{R: 12, G: 10, B: 16, A: 255}

type studyScreen struct {
	study  *scenestudy.Study
	frames [][]*ebiten.Image // per layer, per frame
	scene  *ebiten.Image     // the 336x189 composition
	ref    *ebiten.Image
	pixel  *ebiten.Image // 1x1 white, scaled to draw a translucent rectangle
	placed []scenestudy.Placement

	open  bool
	state scenestudy.State
	mode  scenestudy.Mode
	stats bool

	// Frame time of composing the scene, and heap allocations during it.
	times   [statWindow]time.Duration
	allocs  [statWindow]uint64
	drawn   int
	failure string
}

// load builds the images on the first visit.
func (s *studyScreen) load() {
	if s.study != nil || s.failure != "" {
		return
	}
	st, err := scenestudy.Load(art.FS)
	if err != nil {
		log.Print("scene study: ", err)
		s.failure = err.Error()
		return
	}
	s.study = st
	for _, sp := range st.Sprites {
		var fs []*ebiten.Image
		for _, f := range sp.Frames {
			fs = append(fs, ebiten.NewImageFromImage(f))
		}
		s.frames = append(s.frames, fs)
	}
	s.scene = ebiten.NewImage(scenestudy.SceneW, scenestudy.SceneH)
	s.ref = ebiten.NewImageFromImage(st.Reference)
	s.pixel = ebiten.NewImage(1, 1)
	s.pixel.Fill(color.White)
	s.placed = make([]scenestudy.Placement, 0, len(st.Scene.Layers))
}

// update handles the study's keys and, while it is open, steps it. It
// reports whether the study took the tick.
func (s *studyScreen) update(move int) bool {
	if inpututil.IsKeyJustPressed(studyKey) {
		s.open = true
		s.load()
		s.state = scenestudy.State{}
	}
	for _, k := range []ebiten.Key{ebiten.KeyDigit1, ebiten.KeyDigit2, ebiten.KeyDigit3} {
		if s.open && inpututil.IsKeyJustPressed(k) {
			s.open = false
			return false
		}
	}
	if !s.open {
		return false
	}
	if inpututil.IsKeyJustPressed(studyViewKey) {
		s.mode = (s.mode + 1) % scenestudy.ModeCount
	}
	if inpututil.IsKeyJustPressed(studyStatKey) {
		s.stats = !s.stats
		s.drawn = 0
	}
	s.state.Step(scenestudy.Command{Pan: move})
	return true
}

func (s *studyScreen) draw(screen *ebiten.Image) {
	screen.Fill(studyBackdrop)
	if s.study == nil {
		ebitenutil.DebugPrintAt(screen, "SCENE STUDY FAILED: "+s.failure, 8, 8)
		return
	}
	var before, after runtime.MemStats
	if s.stats {
		runtime.ReadMemStats(&before)
	}
	start := time.Now()
	s.compose()
	m := scenestudy.Map(s.mode, view.Width, view.Height)
	s.present(screen, m)
	elapsed := time.Since(start)
	if s.stats {
		runtime.ReadMemStats(&after)
		i := s.drawn % statWindow
		s.times[i], s.allocs[i] = elapsed, after.Mallocs-before.Mallocs
		s.drawn++
	}
	s.overlay(screen, m)
}

// compose draws the live scene into s.scene at 1x, back to front.
func (s *studyScreen) compose() {
	s.scene.Clear()
	s.placed = s.study.Place(s.placed, s.state.CamX, s.state.Ms())
	for _, p := range s.placed {
		l := &s.study.Scene.Layers[p.Layer]
		alpha := float32(p.Opacity) / 100
		k := l.ScalePct()
		for _, sh := range l.Shadows {
			x, y := p.X+(sh.X*k+50)/100, p.Y+(sh.Y*k+50)/100
			r := image.Rect(x, y, x+max(1, (sh.W*k+50)/100), y+max(1, (sh.H*k+50)/100))
			s.shade(r, sh.Color, alpha)
		}
		op := &ebiten.DrawImageOptions{}
		op.GeoM.Translate(float64(p.X), float64(p.Y))
		op.ColorScale.ScaleAlpha(alpha)
		s.scene.DrawImage(s.frames[p.Layer][p.Frame], op)
	}
}

// present puts the scene into the picture at a whole-number scale.
func (s *studyScreen) present(screen *ebiten.Image, m scenestudy.Mapping) {
	blit := func(src *ebiten.Image, from image.Rectangle) {
		op := &ebiten.DrawImageOptions{}
		op.GeoM.Translate(float64(from.Min.X-m.Src.Min.X), float64(from.Min.Y-m.Src.Min.Y))
		op.GeoM.Scale(float64(m.Scale), float64(m.Scale))
		op.GeoM.Translate(float64(m.Dst.Min.X), float64(m.Dst.Min.Y))
		screen.DrawImage(src.SubImage(from.Intersect(src.Bounds())).(*ebiten.Image), op)
	}
	switch s.mode {
	case scenestudy.Reference:
		blit(s.ref, m.Src)
	case scenestudy.Split:
		half := scenestudy.SceneW / 2
		blit(s.ref, image.Rect(0, 0, half, scenestudy.SceneH))
		blit(s.scene, image.Rect(half, 0, scenestudy.SceneW, scenestudy.SceneH))
		fillRect(screen, image.Rect(m.Dst.Min.X+half*m.Scale-1, m.Dst.Min.Y, m.Dst.Min.X+half*m.Scale, m.Dst.Max.Y), selectedColor)
	default:
		blit(s.scene, m.Src)
	}
	outline(screen, m.Dst.Inset(-1).Intersect(screen.Bounds()), color.Gray{Y: 70})
}

func (s *studyScreen) overlay(screen *ebiten.Image, m scenestudy.Mapping) {
	fillRect(screen, image.Rect(0, 0, view.Width, 14), panelColor)
	fillRect(screen, image.Rect(0, view.Height-14, view.Width, view.Height), panelColor)
	top := fmt.Sprintf("MERIDIAN GATEWAY  %s  %dX  scene %dx%d  cam %+d  tick %d (%d ms)",
		s.mode, m.Scale, m.Src.Dx(), m.Src.Dy(), s.state.CamX, s.state.Tick, s.state.Ms())
	ebitenutil.DebugPrintAt(screen, top, 4, -1)
	bottom := "LEFT/RIGHT pan  V view  T stats  1-3 rooms"
	if s.stats && s.drawn > 0 {
		n := min(s.drawn, statWindow)
		var sum, worst time.Duration
		var allocs uint64
		for i := 0; i < n; i++ {
			sum += s.times[i]
			worst = max(worst, s.times[i])
			allocs += s.allocs[i]
		}
		bottom = fmt.Sprintf("compose+present avg %d us max %d us  allocs/frame %.1f  (%d frames)",
			(sum / time.Duration(n)).Microseconds(), worst.Microseconds(), float64(allocs)/float64(n), n)
	}
	ebitenutil.DebugPrintAt(screen, bottom, 4, view.Height-15)
}

// shade draws a translucent rectangle over the scene, as the layer's
// opacity scales it.
func (s *studyScreen) shade(r image.Rectangle, c color.NRGBA, layerAlpha float32) {
	a := float32(c.A) / 255 * layerAlpha
	op := &ebiten.DrawImageOptions{}
	op.GeoM.Scale(float64(r.Dx()), float64(r.Dy()))
	op.GeoM.Translate(float64(r.Min.X), float64(r.Min.Y))
	op.ColorScale.Scale(float32(c.R)/255*a, float32(c.G)/255*a, float32(c.B)/255*a, a)
	s.scene.DrawImage(s.pixel, op)
}

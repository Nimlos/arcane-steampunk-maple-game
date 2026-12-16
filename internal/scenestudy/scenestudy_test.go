package scenestudy

import (
	"image"
	"image/color"
	"image/draw"
	"testing"

	"arcanesteampunk/docs/art"
)

func load(t testing.TB) *Study {
	t.Helper()
	st, err := Load(art.FS)
	if err != nil {
		t.Fatal(err)
	}
	return st
}

func layerIndex(t testing.TB, st *Study, id string) int {
	t.Helper()
	for i, l := range st.Scene.Layers {
		if l.ID == id {
			return i
		}
	}
	t.Fatalf("no layer %q", id)
	return -1
}

// compose draws the placements back to front, as the game does, into a
// scene-sized image.
func compose(st *Study, ps []Placement) *image.NRGBA {
	out := image.NewNRGBA(image.Rect(0, 0, SceneW, SceneH))
	for _, p := range ps {
		l, sp := &st.Scene.Layers[p.Layer], &st.Sprites[p.Layer]
		a := uint8(p.Opacity * 255 / 100)
		for _, s := range l.Shadows {
			k := l.ScalePct()
			x, y := p.X+(s.X*k+50)/100, p.Y+(s.Y*k+50)/100
			r := image.Rect(x, y, x+max(1, (s.W*k+50)/100), y+max(1, (s.H*k+50)/100))
			draw.DrawMask(out, r, image.NewUniform(s.Color), image.Point{}, image.NewUniform(color.Alpha{A: a}), image.Point{}, draw.Over)
		}
		r := image.Rect(p.X, p.Y, p.X+sp.W, p.Y+sp.H)
		draw.DrawMask(out, r, sp.Frames[p.Frame], image.Point{}, image.NewUniform(color.Alpha{A: a}), image.Point{}, draw.Over)
	}
	return out
}

func TestSceneLoadsEveryLayerAndTheReference(t *testing.T) {
	st := load(t)
	if len(st.Sprites) != 7 || st.Reference.Bounds().Dx() != SceneW || st.Reference.Bounds().Dy() != SceneH {
		t.Fatalf("%d sprites, reference %v", len(st.Sprites), st.Reference.Bounds())
	}
	koi := st.Sprites[layerIndex(t, st, "Aether koi")]
	if len(koi.Frames) != 36 || koi.W != 104 || koi.H != 52 {
		t.Fatalf("koi %d frames at %dx%d, want 36 at 104x52 (65%% of 160x80)", len(koi.Frames), koi.W, koi.H)
	}
	if trunk := st.Sprites[layerIndex(t, st, "Floating luggage")]; len(trunk.Frames) != 32 || trunk.W != 64 {
		t.Fatalf("trunk %d frames at %d wide", len(trunk.Frames), trunk.W)
	}
}

func TestPanBothDirectionsClampsAtTheCameraLimit(t *testing.T) {
	var s State
	for i := 0; i < 100; i++ {
		s.Step(Command{Pan: 1})
	}
	if s.CamX != CamLimit {
		t.Fatalf("right pan stops at %d, want %d", s.CamX, CamLimit)
	}
	for i := 0; i < 100; i++ {
		s.Step(Command{Pan: -1})
	}
	if s.CamX != -CamLimit || s.Tick != 200 {
		t.Fatalf("after left pan CamX %d tick %d", s.CamX, s.Tick)
	}
	s.Step(Command{})
	if s.CamX != -CamLimit {
		t.Fatal("camera drifted without input")
	}
}

func TestParallaxShiftsLayersByTheirShareInBothDirections(t *testing.T) {
	st := load(t)
	at := func(cam int) map[string]Placement {
		m := map[string]Placement{}
		for _, p := range st.Place(nil, cam, 0) {
			m[st.Scene.Layers[p.Layer].ID] = p
		}
		return m
	}
	zero, right, left := at(0), at(CamLimit), at(-CamLimit)
	want := map[string]int{ // layer shift at camera 64: round(64 * pct / 100)
		"Sunset and platform guide": 0, "City and clock tower": 16, "Platform and railings": 64,
		"Station canopy": 64, "Carriage": 64,
	}
	for id, shift := range want {
		if got := zero[id].X - right[id].X; got != shift {
			t.Errorf("%s moves %d px for camera +64, want %d", id, got, shift)
		}
		if got := left[id].X - zero[id].X; got != shift {
			t.Errorf("%s moves %d px for camera -64, want %d", id, got, shift)
		}
	}
	// Koi: 35% of 64 is 22.4, which rounds to 22. Halves round up.
	if got := zero["Aether koi"].X - right["Aether koi"].X; got != 22 {
		t.Errorf("koi origin shift %d, want 22", got)
	}
	for cam, want := range map[int]int{-1: 0, 1: 0, -2: 0, 2: 1, -6: -1, -10: -2} { // 25%: 0.25, -0.5 and 0.5 round up, -1.5 and -2.5 too
		if got := parallaxShift(cam, 25); got != want {
			t.Errorf("parallaxShift(%d, 25) = %d, want %d", cam, got, want)
		}
	}
	// The skyline's 16 px margins cover its 25% share of the full camera range.
	sky := st.Scene.Layers[layerIndex(t, st, "City and clock tower")]
	if sky.X != -16 || sky.X+st.Sprites[layerIndex(t, st, "City and clock tower")].W != SceneW+16 {
		t.Fatal("skyline margins changed")
	}
}

func TestAnchorsStayOnTheRailFloor(t *testing.T) {
	st := load(t)
	const floor = 148
	get := func(id string) Layer { return st.Scene.Layers[layerIndex(t, st, id)] }
	if p := get("Platform and railings"); p.Y+39 != floor {
		t.Errorf("platform floor at %d, want %d", p.Y+39, floor)
	}
	if tr := get("Floating luggage"); tr.Y+56 != floor {
		t.Errorf("trunk ground at %d, want %d", tr.Y+56, floor)
	}
	if c := get("Carriage"); c.Y+c.Shadows[0].Y != floor {
		t.Errorf("carriage rail at %d, want %d", c.Y+c.Shadows[0].Y, floor)
	}
	// Camera pan never changes a Y, and the carriage, platform, trunk and
	// canopy share one parallax, so their relative X never changes.
	rel := func(cam int) [3]int {
		var x [4]int
		for _, p := range st.Place(nil, cam, 1234) {
			switch st.Scene.Layers[p.Layer].ID {
			case "Platform and railings":
				x[0] = p.X
			case "Carriage":
				x[1] = p.X
			case "Floating luggage":
				x[2] = p.X
			case "Station canopy":
				x[3] = p.X
			}
		}
		return [3]int{x[1] - x[0], x[2] - x[0], x[3] - x[0]}
	}
	base := rel(0)
	for _, cam := range []int{-64, -37, 11, 64} {
		if got := rel(cam); got != base {
			t.Errorf("camera %d changes the station's relative placement: %v vs %v", cam, got, base)
		}
	}
}

func TestOcclusionOrderAndCanopyCoversTheKoi(t *testing.T) {
	st := load(t)
	var order []string
	for _, l := range st.Scene.Layers {
		order = append(order, l.ID)
	}
	want := []string{"Sunset and platform guide", "City and clock tower", "Aether koi", "Platform and railings", "Station canopy", "Carriage", "Floating luggage"}
	for i := range want {
		if order[i] != want[i] {
			t.Fatalf("draw order %v, want %v", order, want)
		}
	}
	koi := layerIndex(t, st, "Aether koi")
	canopy := st.Sprites[layerIndex(t, st, "Station canopy")]
	covered := 0
	for _, cam := range []int{-64, 0, 64} {
		for ms := 0; ms < 48000; ms += 1000 {
			ps := st.Place(nil, cam, ms)
			ci := layerIndex(t, st, "Station canopy")
			img := compose(st, ps[:ci+1]) // the carriage and trunk are in front of the canopy
			p := ps[koi]
			cp := ps[ci]
			// Where the koi box meets an opaque canopy pixel, the canopy shows.
			for y := max(p.Y, cp.Y); y < min(p.Y+st.Sprites[koi].H, cp.Y+canopy.H, SceneH); y++ {
				for x := max(p.X, cp.X, 0); x < min(p.X+st.Sprites[koi].W, cp.X+canopy.W, SceneW); x++ {
					c := canopy.Frames[0].NRGBAAt(x-cp.X, y-cp.Y)
					if c.A != 255 {
						continue
					}
					covered++
					if got := img.NRGBAAt(x, y); got != c {
						t.Fatalf("cam %d ms %d: koi shows through opaque canopy at (%d,%d): %v vs %v", cam, ms, x, y, got, c)
					}
				}
			}
		}
	}
	if covered == 0 {
		t.Fatal("the koi never passes behind an opaque canopy pixel, so occlusion is untested")
	}
}

func TestAnimationLoopsRepeatOnTicks(t *testing.T) {
	st := load(t)
	koi, trunk := layerIndex(t, st, "Aether koi"), layerIndex(t, st, "Floating luggage")
	at := func(tick int) (Placement, Placement) {
		s := State{Tick: tick}
		ps := st.Place(nil, 0, s.Ms())
		return ps[koi], ps[trunk]
	}
	// The koi loop is 3.6 s: exactly 216 ticks. The crossing takes 48 s: 2880 ticks.
	k0, _ := at(0)
	if k, _ := at(216); k.Frame != k0.Frame {
		t.Errorf("koi frame at tick 216 is %d, want %d", k.Frame, k0.Frame)
	}
	// The crossing returns to the same X after 2880 ticks. Its swim cycle and
	// crossing line up again after the least common multiple, 144 s = 8640 ticks.
	if k, _ := at(2880); k.X != k0.X || k.Y != k0.Y {
		t.Errorf("koi at tick 2880 is %+v, want X %d", k, k0.X)
	}
	if k, _ := at(8640); k != k0 {
		t.Errorf("koi at tick 8640 is %+v, want %+v", k, k0)
	}
	if k, _ := at(1440); k.X == k0.X {
		t.Errorf("koi did not move in half a crossing: %+v", k)
	}
	// Frames advance every 100 ms: 6 ticks per frame.
	seen := map[int]bool{}
	for tick := 0; tick < 216; tick++ {
		k, _ := at(tick)
		seen[k.Frame] = true
		if want := min(tick*1000/60/100, 35); k.Frame != want {
			t.Fatalf("tick %d koi frame %d, want %d", tick, k.Frame, want)
		}
	}
	if len(seen) != 36 {
		t.Errorf("koi shows %d distinct frames in one loop, want 36", len(seen))
	}
	// The trunk loop is 2.56 s = 153.6 ticks: five loops repeat at 768 ticks.
	_, t0 := at(0)
	if _, tr := at(768); tr != t0 {
		t.Errorf("trunk at tick 768 is %+v, want %+v", tr, t0)
	}
	if _, tr := at(0); tr.X != 208 || tr.Y != 92 {
		t.Errorf("trunk holds at (%d,%d), want (208,92)", tr.X, tr.Y)
	}
}

func TestKoiCrossingWrapsAfterLeavingTheScene(t *testing.T) {
	st := load(t)
	koi := layerIndex(t, st, "Aether koi")
	w := st.Sprites[koi].W
	prev := st.Place(nil, 0, 0)[koi].X
	wraps := 0
	for ms := 16; ms < 48000; ms += 16 {
		x := st.Place(nil, 0, ms)[koi].X
		if x < prev {
			wraps++
			if prev < SceneW-4 || x > -w+4 {
				t.Fatalf("wrap from %d to %d is visible", prev, x)
			}
		}
		prev = x
	}
	if wraps != 1 {
		t.Fatalf("%d wraps in one crossing, want 1", wraps)
	}
}

func TestSameCommandsGiveTheSameFrame(t *testing.T) {
	st := load(t)
	run := func() *image.NRGBA {
		var s State
		for i := 0; i < 300; i++ {
			s.Step(Command{Pan: []int{1, 0, -1}[i/50%3]})
		}
		return compose(st, st.Place(nil, s.CamX, s.Ms()))
	}
	a, b := run(), run()
	if string(a.Pix) != string(b.Pix) {
		t.Fatal("frames differ between identical runs")
	}
}

func TestMappingNeverStretches(t *testing.T) {
	m := Map(Whole, 640, 360)
	if m.Scale != 1 || m.Dst != image.Rect(152, 85, 488, 274) || m.Src != image.Rect(0, 0, SceneW, SceneH) {
		t.Errorf("whole 640x360: %+v", m)
	}
	m = Map(Crop, 640, 360)
	if m.Scale != 2 || m.Src != image.Rect(8, 4, 328, 184) || m.Dst != image.Rect(0, 0, 640, 360) {
		t.Errorf("crop 640x360: %+v", m)
	}
	if m := Map(Whole, 672, 378); m.Scale != 2 || m.Dst != image.Rect(0, 0, 672, 378) {
		t.Errorf("whole 672x378: %+v", m)
	}
	for _, mode := range []Mode{Whole, Crop} {
		m := Map(mode, 640, 360)
		if m.Dst.Dx() != m.Src.Dx()*m.Scale || m.Dst.Dy() != m.Src.Dy()*m.Scale {
			t.Errorf("%v dst %v is not %dx src %v", mode, m.Dst, m.Scale, m.Src)
		}
	}
}

func TestPlaceAndStepDoNotAllocate(t *testing.T) {
	st := load(t)
	buf := make([]Placement, 0, len(st.Scene.Layers))
	var s State
	if n := testing.AllocsPerRun(100, func() {
		s.Step(Command{Pan: 1})
		buf = st.Place(buf, s.CamX, s.Ms())
	}); n != 0 {
		t.Fatalf("%v allocations per tick", n)
	}
}

func BenchmarkTick(b *testing.B) {
	st := load(b)
	buf := make([]Placement, 0, len(st.Scene.Layers))
	var s State
	b.ReportAllocs()
	for i := 0; i < b.N; i++ {
		s.Step(Command{Pan: []int{1, -1}[i/128%2]})
		buf = st.Place(buf, s.CamX, s.Ms())
	}
}

func BenchmarkComposeCPU(b *testing.B) {
	st := load(b)
	ps := st.Place(nil, 0, 5000)
	b.ReportAllocs()
	for i := 0; i < b.N; i++ {
		compose(st, ps)
	}
}

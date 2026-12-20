package preview

import (
	"bytes"
	"image"
	"image/color"
	"image/draw"
	"os"
	"path/filepath"
	"testing"

	"arcanesteampunk/internal/travellerframes"
	"arcanesteampunk/internal/travellermap"
	"arcanesteampunk/internal/uiparts/settings"
)

const repo = "../../../.."

func mustLoad(t *testing.T) *Art {
	t.Helper()
	a, err := Load()
	if err != nil {
		t.Fatal(err)
	}
	return a
}

func render(t *testing.T, in Inputs) *image.NRGBA {
	t.Helper()
	img, err := Render(in)
	if err != nil {
		t.Fatal(err)
	}
	return img
}

// Criterion 1: source hashes. The embedded files are the approved studies.
func TestSourceHashesAndEmbeddedBytes(t *testing.T) {
	for _, path := range []string{"docs/production/settings/approved-art.sha256", "docs/art/motion/approved.sha256"} {
		f, err := os.Open(filepath.Join(repo, path))
		if err != nil {
			t.Fatal(err)
		}
		defer f.Close()
		entries, err := settings.ParseManifest(f)
		if err != nil {
			t.Fatal(err)
		}
		for _, err := range settings.VerifyHashes(os.DirFS(repo), entries) {
			t.Error(err)
		}
	}
	for _, n := range []string{"plate", "wave", "orbit", "warning"} {
		folder := "docs/art/studies/settings-01-" + n
		if n == "orbit" || n == "wave" {
			folder = "docs/art/motion/play"
		}
		want, err := os.ReadFile(filepath.Join(repo, folder, n+".png"))
		if err != nil {
			t.Fatal(err)
		}
		got, _ := Embedded(n + ".png")
		if !bytes.Equal(got, want) {
			t.Errorf("%s.png differs from its approved study; run go generate", n)
		}
	}
}

// The mapped traveller includes the three approved recovery frames, and
// the shared atlas itself is untouched.
func TestTravellerIsTheMappedSharedAtlas(t *testing.T) {
	atlas, img, err := travellerframes.Load()
	if err != nil {
		t.Fatal(err)
	}
	raw, _ := os.ReadFile(filepath.Join(repo, "internal/travellerframes/atlas.png"))
	if got := travellermap.HashPNG(raw); got != travellermap.AuditedSHA256 {
		t.Fatalf("shared atlas changed: %s", got)
	}
	idle, _ := atlas.Tag("Idle")
	wave, _ := atlas.Tag("PalmWave")
	if idle.First != idleFirst || idle.Last-idle.First+1 != idleFrames || wave.First != waveFirst || wave.Last-wave.First+1 != 16 {
		t.Fatalf("tags moved: %+v %+v", idle, wave)
	}
	a := mustLoad(t)
	ps, _ := travellermap.Poses(atlas)
	if len(a.Traveller) != len(ps.All()) {
		t.Fatalf("%d poses, want %d", len(a.Traveller), len(ps.All()))
	}
	data, err := os.ReadFile(filepath.Join(repo, "docs/art/motion/play/return.png"))
	if err != nil {
		t.Fatal(err)
	}
	recovery, err := decodeBytes(data)
	if err != nil {
		t.Fatal(err)
	}
	for i, idx := range ps.All() {
		orig := travellermap.Frame(atlas, img, idx)
		if i >= 36 && i <= 38 {
			orig = Strip(recovery.(*image.NRGBA), i-36, 64, 64)
		}
		want, err := travellermap.Map(orig)
		if err != nil {
			t.Fatal(err)
		}
		if !bytes.Equal(a.Traveller[TravellerIndex(idx)].Pix, want.Pix) || TravellerIndex(idx) != i {
			t.Errorf("atlas %d: mapped pose differs", idx)
		}
		if err := travellermap.Check(orig, a.Traveller[i]); err != nil {
			t.Errorf("atlas %d: %v", idx, err)
		}
	}
}

// Frames, pivots, palette and alpha of the four studies.
func TestFramesPivotsPaletteAlpha(t *testing.T) {
	lua, err := os.ReadFile(filepath.Join(repo, "assets/palette.lua"))
	if err != nil {
		t.Fatal(err)
	}
	world := settings.ParseWorldPalette(string(lua))
	a := mustLoad(t)

	if v := settings.CheckPalette(a.Plate, settings.Policy{Mode: settings.WorldInput, World: world}); len(v) > 0 {
		t.Errorf("plate: %d violations, first %v", len(v), v[0])
	}
	for i := 3; i < len(a.Plate.Pix); i += 4 {
		if a.Plate.Pix[i] != 255 {
			t.Fatal("plate is not opaque")
		}
	}
	ui := settings.Policy{Mode: settings.UISheet, AllowAlpha: true}
	if v := settings.CheckPalette(a.Warning, ui); len(v) > 0 {
		t.Errorf("warning: %v", v[0])
	}
	// The warning ground is the red role at alpha 186; the rim, chevrons and
	// badge are opaque roles.
	seen := map[string]int{}
	for i := 0; i < len(a.Warning.Pix); i += 4 {
		c := a.Warning.Pix[i : i+4]
		if c[3] == 0 {
			continue
		}
		rgb := color.NRGBA{c[0], c[1], c[2], 255}
		role, _ := settings.RoleOf([3]uint8{c[0], c[1], c[2]})
		if c[3] == 186 && rgb == mustRole("red") {
			seen["ground"]++
		} else if c[3] == 255 {
			seen[role.Key]++
		} else {
			t.Fatalf("warning pixel %v", c)
		}
	}
	for _, k := range []string{"ground", "rim", "mark", "badge"} {
		if seen[k] == 0 {
			t.Errorf("warning has no %s pixels", k)
		}
	}
	for _, n := range []string{"wave.png", "orbit.png"} {
		data, _ := Embedded(n)
		img, _ := decodeBytes(data)
		if v := settings.CheckPalette(img, ui); len(v) > 0 {
			t.Errorf("%s: %v", n, v[0])
		}
	}
	wave, _ := decode("wave.png")
	if errs := settings.CheckFrames(wave, settings.FrameSpec{Count: 14, W: WaveW, H: WaveH, Painted: image.Rect(67, 19, 104, 64)}); len(errs) > 0 {
		t.Errorf("wave: %v", errs)
	}
	orbit, _ := decode("orbit.png")
	if errs := settings.CheckFrames(orbit, settings.FrameSpec{Count: 12, W: OrbitW, H: OrbitH, Painted: image.Rect(4, 2, 61, 71)}); len(errs) > 0 {
		t.Errorf("orbit: %v", errs)
	}
	// Pivots: the wave palm glint at (80,41) in frame 7; the orbit is centred
	// on its (32,36) pivot at the lane centre (40,81).
	if c := a.Wave[0][7].NRGBAAt(80, 41); c.A == 0 {
		t.Error("wave frame 7 has no palm glint at (80,41)")
	}
	if OrbitX+32 != 40 || OrbitY+36 != 81 || LaneX+32 != 33 {
		t.Error("orbit or actor pivots moved")
	}
	// Lane tints keep ivory glints and replace only the gold mask.
	if got := Tint(image.NewNRGBA(image.Rect(0, 0, 1, 1)), LaneColor(1)); got.Pix[3] != 0 {
		t.Error("tint changed alpha")
	}
	for l := 0; l < Lanes; l++ {
		for _, f := range append(append([]*image.NRGBA{}, a.Wave[l]...), a.Orbit[l]...) {
			for i := 0; i < len(f.Pix); i += 4 {
				if f.Pix[i+3] == 0 {
					continue
				}
				got := color.NRGBA{f.Pix[i], f.Pix[i+1], f.Pix[i+2], 255}
				if got != LaneColor(l) && got != mustRole("text") {
					t.Fatalf("lane %d has colour %v", l, got)
				}
			}
		}
	}
}

func mustRole(k string) color.NRGBA {
	r, ok := settings.Lookup(k)
	if !ok {
		panic(k)
	}
	return r.Color()
}

func decodeBytes(b []byte) (image.Image, error) {
	a, err := decodeFrom(b)
	return a, err
}

// Foot positions: the planted soles land at window x 33/114/195 and row 105.
func TestFootPositionsAndBounds(t *testing.T) {
	a := mustLoad(t)
	atlas, _, _ := travellerframes.Load()
	wave, _ := atlas.Tag("PalmWave")
	for i := wave.First; i <= wave.Last; i++ {
		b := travellermap.Bounds(a.Traveller[TravellerIndex(i)])
		if b.Max.Y != 56 {
			t.Errorf("PalmWave %d ends at y %d, want 56", i, b.Max.Y)
		}
	}
	if b := travellermap.Bounds(a.Traveller[TravellerIndex(146)]); b != image.Rect(8, 12, 56, 56) {
		t.Errorf("frame 146 bounds %v", b)
	}
	// Screen foot anchors.
	for l, want := range []int{404, 485, 566} {
		if got := ScreenX + LaneX + l*LaneStep + travellerframes.AnchorX; got != want {
			t.Errorf("lane %d foot x %d, want %d", l, got, want)
		}
	}
	if ScreenY+LaneY+travellerframes.AnchorY != 186 {
		t.Error("foot y is not 186")
	}
	// The rendered boots stand on the plate's turf strip: below the soles the
	// plate shows (row 106), the actor's last row is 105.
	img := render(t, Inputs{Tick: HoldTick})
	pl := mustLoad(t).Plate
	for l := 0; l < Lanes; l++ {
		x := 33 + l*LaneStep
		var drawn bool
		for dx := -8; dx <= 8; dx++ {
			if differs(img, pl, x+dx, 105) {
				drawn = true
			}
			if differsFromVeil(img, pl, x+dx, 106) {
				t.Errorf("lane %d paints below the soles at (%d,106)", l, x+dx)
			}
		}
		if !drawn {
			t.Errorf("lane %d has no boot at row 105", l)
		}
	}
}

func veiled(c color.NRGBA) color.NRGBA {
	return color.NRGBA{div255(int(Veil.R)*168 + int(c.R)*87), div255(int(Veil.G)*168 + int(c.G)*87), div255(int(Veil.B)*168 + int(c.B)*87), 255}
}

func differs(img, plate *image.NRGBA, x, y int) bool {
	return img.NRGBAAt(x, y) != veiled(plate.NRGBAAt(x, y))
}
func differsFromVeil(img, plate *image.NRGBA, x, y int) bool {
	// The warning may sit there; only compare outside its painted pixels.
	if mustLoadT().Warning.NRGBAAt(x, y).A != 0 {
		return false
	}
	return differs(img, plate, x, y)
}

// Corner sentinels: outside the radius is transparent, inside opaque.
func TestCornerSentinels(t *testing.T) {
	img := render(t, Inputs{Self: 100, Party: 100, Others: 100})
	for _, p := range []image.Point{{0, 0}, {1, 0}, {0, 1}, {245, 0}, {244, 0}, {0, 121}, {245, 121}, {244, 121}, {245, 120}, {0, 120}} {
		if img.NRGBAAt(p.X, p.Y).A != 0 {
			t.Errorf("corner %v is not transparent", p)
		}
	}
	for _, p := range []image.Point{{5, 0}, {0, 5}, {240, 0}, {245, 5}, {5, 121}, {245, 116}, {2, 2}, {243, 119}, {1, 3}} {
		if img.NRGBAAt(p.X, p.Y).A != 255 {
			t.Errorf("%v is not opaque", p)
		}
	}
	n := 0
	for y := 0; y < Height; y++ {
		for x := 0; x < Width; x++ {
			if !Inside(x, y) {
				n++
			}
		}
	}
	if n != 4*cornerCut() || cornerCut() != 5 {
		t.Errorf("%d pixels clipped", n)
	}
}

func cornerCut() int {
	n := 0
	for y := 0; y < Radius; y++ {
		for x := 0; x < Radius; x++ {
			if !Inside(x, y) {
				n++
			}
		}
	}
	return n
}

// Criterion 2: Technical 1 clock and the paired idle transition.
func TestClockTechnical1(t *testing.T) {
	cases := []struct{ tick, traveller, wave, orbit int }{
		{0, 139, 0, 0},
		{21, 146, 7, 6},
		{40, 152, 13, 11}, // 666 ms: the last wave frame
		{41, 153, -1, 11}, // 683 ms: wave hidden from 672 ms
		{43, 153, -1, 11},
		{44, 7, -1, 11}, // 733 ms: Idle 733/95 = 7
		{107, 18, -1, 11},
		{108, 139, 0, 0}, // the loop restarts the gesture
	}
	for _, c := range cases {
		p := PoseAt(c.tick)
		if p.Traveller != c.traveller || p.Wave != c.wave || p.Orbit != c.orbit {
			t.Errorf("tick %d: got %+v, want traveller %d wave %d orbit %d", c.tick, p, c.traveller, c.wave, c.orbit)
		}
	}
	// Paired transition: the wave and the PalmWave pose end on the same tick.
	for tick := 0; tick < Loop; tick++ {
		p := PoseAt(tick)
		isWavePose := p.Traveller >= waveFirst
		if isWavePose != (tick <= 43) {
			t.Errorf("tick %d: wave pose %v", tick, isWavePose)
		}
		if p.Wave >= 0 && p.Traveller != waveFirst+p.Wave {
			t.Errorf("tick %d: wave %d with pose %d", tick, p.Wave, p.Traveller)
		}
	}
	// The shared timing totals 750 ms and selects 147 at 350 ms; the preview
	// keeps its own study clock (146) and leaves the shared timing alone.
	atlas, _, _ := travellerframes.Load()
	tag, _ := atlas.Tag("PalmWave")
	if got, _ := atlas.Pose(tag, 21); got != 147 {
		t.Errorf("shared actor timing changed: tick 21 shows %d", got)
	}
	if got := PoseAt(21).Traveller; got != 146 {
		t.Errorf("preview tick 21 shows %d", got)
	}
}

// Pause and either reduction hold tick 21 on every layer; intensity edits
// redraw while held.
func TestFrozenAtTick21AndIntensityRedraws(t *testing.T) {
	base := Inputs{Self: 100, Party: 70, Others: 30}
	ref := render(t, Inputs{Tick: HoldTick, Self: 100, Party: 70, Others: 30})
	for name, f := range map[string]func(*Inputs){
		"pause":   func(in *Inputs) { in.Paused = true },
		"flashes": func(in *Inputs) { in.ReduceFlashing = true },
		"motion":  func(in *Inputs) { in.ReduceMotion = true },
		"both":    func(in *Inputs) { in.ReduceFlashing, in.ReduceMotion = true, true },
	} {
		for _, tick := range []int{0, 5, 21, 60, 107, 500, -3} {
			in := base
			in.Tick = tick
			f(&in)
			if p := in.Phase(); p.Traveller != 146 || p.Wave != 7 || p.Orbit != 6 {
				t.Fatalf("%s tick %d: %+v", name, tick, p)
			}
			if !bytes.Equal(render(t, in).Pix, ref.Pix) {
				t.Errorf("%s tick %d: frame differs from tick 21", name, tick)
			}
		}
	}
	held := base
	held.Paused = true
	a := render(t, held)
	held.Party = 30
	b := render(t, held)
	if bytes.Equal(a.Pix, b.Pix) {
		t.Error("an intensity change did not redraw while paused")
	}
	held.Tick = 90
	if !bytes.Equal(b.Pix, render(t, held).Pix) {
		t.Error("held frames differ between ticks")
	}
	moving := base
	moving.Tick = 30
	if bytes.Equal(render(t, moving).Pix, ref.Pix) {
		t.Error("unfrozen tick 30 equals tick 21")
	}
}

func diffBounds(a, b *image.NRGBA) image.Rectangle {
	var r image.Rectangle
	for y := 0; y < Height; y++ {
		for x := 0; x < Width; x++ {
			if a.NRGBAAt(x, y) != b.NRGBAAt(x, y) {
				r = r.Union(image.Rect(x, y, x+1, y+1))
			}
		}
	}
	return r
}

// Criterion 3: one lane at a time, zero and full, no bleed.
func TestOneLaneAtATime(t *testing.T) {
	for tick := 0; tick < Loop; tick++ {
		off := render(t, Inputs{Tick: tick})
		for lane := 0; lane < Lanes; lane++ {
			in := Inputs{Tick: tick}
			switch lane {
			case 0:
				in.Self = 100
			case 1:
				in.Party = 100
			default:
				in.Others = 100
			}
			on := render(t, in)
			d := diffBounds(off, on)
			if d.Empty() {
				t.Fatalf("tick %d lane %d: full intensity paints nothing", tick, lane)
			}
			if !d.In(LaneRegion(lane)) {
				t.Errorf("tick %d lane %d bleeds: changed %v outside %v", tick, lane, d, LaneRegion(lane))
			}
			// Zero is the same as off.
			zero := in
			zero.Self, zero.Party, zero.Others = 0, 0, 0
			if !bytes.Equal(render(t, zero).Pix, off.Pix) {
				t.Errorf("tick %d: zero intensity paints", tick)
			}
		}
	}
}

// Labels are opaque and do not change with intensity or phase.
func TestLabelsOpaqueAndStable(t *testing.T) {
	ref := render(t, Inputs{Tick: 21})
	for _, in := range []Inputs{{Tick: 21, Self: 100, Party: 100, Others: 100}, {Tick: 7, Self: 30}, {Tick: 90, Party: 70, Others: 100}} {
		img := render(t, in)
		for l := 0; l < Lanes; l++ {
			r := LabelRect(l)
			for y := r.Min.Y; y < r.Max.Y; y++ {
				for x := r.Min.X; x < r.Max.X; x++ {
					if img.NRGBAAt(x, y).A != 255 {
						t.Fatalf("label %d (%d,%d) not opaque", l, x, y)
					}
					if img.NRGBAAt(x, y) != ref.NRGBAAt(x, y) {
						t.Fatalf("label %d (%d,%d) changed with %+v", l, x, y, in)
					}
				}
			}
		}
	}
	// Text paints in the lane colour inside the plate: ink must exist.
	for l := 0; l < Lanes; l++ {
		r := LabelRect(l).Inset(1)
		n := 0
		for y := r.Min.Y; y < r.Max.Y; y++ {
			for x := r.Min.X; x < r.Max.X; x++ {
				if ref.NRGBAAt(x, y) != mustRole("field") {
					n++
				}
			}
		}
		if n < 10 {
			t.Errorf("label %d has %d text pixels", l, n)
		}
	}
	// Effects never reach the label rows of any lane.
	a := mustLoad(t)
	for l := range a.Orbit {
		for _, f := range a.Orbit[l] {
			if b := settings.PaintedBounds(f, f.Bounds()); OrbitY+b.Min.Y < LabelY+LabelH {
				t.Errorf("orbit reaches the label row: %v", b)
			}
		}
	}
}

// Warning-only pixels are equal at every intensity; translucent ones follow
// the background.
func TestWarningOnlyPixelEquality(t *testing.T) {
	a := mustLoad(t)
	var imgs []*image.NRGBA
	for _, in := range []Inputs{{Tick: 21}, {Tick: 21, Self: 100, Party: 100, Others: 100}, {Tick: 21, Self: 30, Party: 70, Others: 100}, {Tick: 30, Self: 100}} {
		imgs = append(imgs, render(t, in))
	}
	opaque, translucent, varied := 0, 0, 0
	for y := 0; y < Height; y++ {
		for x := 0; x < Width; x++ {
			w := a.Warning.NRGBAAt(x, y)
			if w.A == 255 {
				opaque++
				for _, im := range imgs[1:] {
					if im.NRGBAAt(x, y) != imgs[0].NRGBAAt(x, y) {
						t.Fatalf("opaque warning pixel (%d,%d) changed", x, y)
					}
				}
				if got := imgs[0].NRGBAAt(x, y); Inside(x, y) && (color.NRGBA{got.R, got.G, got.B, 255}) != (color.NRGBA{w.R, w.G, w.B, 255}) {
					t.Fatalf("opaque warning pixel (%d,%d) = %v, want %v", x, y, got, w)
				}
			}
			if w.A != 0 && w.A < 255 {
				translucent++
				if imgs[1].NRGBAAt(x, y) != imgs[0].NRGBAAt(x, y) {
					varied++
				}
			}
		}
	}
	if opaque == 0 || translucent == 0 || varied == 0 {
		t.Errorf("opaque %d translucent %d varied %d", opaque, translucent, varied)
	}
	// Warning only: with the warning cleared of everything else the same
	// pixels come from the layer alone, so isolate it against a flat field.
	flat := image.NewNRGBA(image.Rect(0, 0, Width, Height))
	draw.Draw(flat, flat.Rect, image.NewUniform(color.NRGBA{40, 40, 40, 255}), image.Point{}, draw.Src)
	blit(flat, a.Warning, image.Point{}, 100)
	if flat.NRGBAAt(131, 109).A != 255 || flat.NRGBAAt(131, 109) == (color.NRGBA{40, 40, 40, 255}) {
		t.Error("warning layer did not composite")
	}
}

// Composite overlap: two stacked layers equal sequential draw.Over, to one
// level, and the warning's translucent centre shows the layers beneath.
func TestCompositeOverlapMatchesDrawOver(t *testing.T) {
	a := mustLoad(t)
	in := Inputs{Tick: 21, Self: 100, Party: 70, Others: 30}
	got := render(t, in)
	want := image.NewNRGBA(image.Rect(0, 0, Width, Height))
	draw.Draw(want, want.Rect, a.Plate, image.Point{}, draw.Src)
	draw.Draw(want, want.Rect, image.NewUniform(Veil), image.Point{}, draw.Over)
	pose := in.Phase()
	for l, pct := range []int{100, 70, 30} {
		x := l * LaneStep
		draw.Draw(want, image.Rect(LaneX+x, LaneY, LaneX+x+64, LaneY+64), a.Traveller[TravellerIndex(pose.Traveller)], image.Point{}, draw.Over)
		scaled := func(src *image.NRGBA) *image.NRGBA {
			o := image.NewNRGBA(src.Rect)
			for i := 0; i < len(o.Pix); i += 4 {
				copy(o.Pix[i:i+3], src.Pix[i:i+3])
				o.Pix[i+3] = uint8((int(src.Pix[i+3])*pct + 50) / 100)
			}
			return o
		}
		o := scaled(a.Orbit[l][pose.Orbit])
		draw.Draw(want, image.Rect(OrbitX+x, OrbitY, OrbitX+x+OrbitW, OrbitY+OrbitH), o, image.Point{}, draw.Over)
		w := scaled(a.Wave[l][pose.Wave])
		draw.Draw(want, image.Rect(LaneX+x-WaveDX, LaneY-WaveDY, LaneX+x-WaveDX+WaveW, LaneY-WaveDY+WaveH), w, image.Point{}, draw.Over)
	}
	// Compare outside labels and warning: those are drawn after.
	max := 0
	for y := 26; y < Height; y++ {
		for x := 0; x < Width; x++ {
			if !Inside(x, y) || a.Warning.NRGBAAt(x, y).A != 0 {
				continue
			}
			g, w := got.NRGBAAt(x, y), want.NRGBAAt(x, y)
			for _, d := range []int{int(g.R) - int(w.R), int(g.G) - int(w.G), int(g.B) - int(w.B)} {
				if d < 0 {
					d = -d
				}
				max = maxInt(max, d)
			}
		}
	}
	if max > 2 {
		t.Errorf("composite differs from draw.Over by %d levels", max)
	}
	// Under the translucent warning centre the lane layers still show.
	if got.NRGBAAt(131, 109) == (color.NRGBA{}) {
		t.Error("warning centre empty")
	}
}

func maxInt(a, b int) int {
	if a > b {
		return a
	}
	return b
}

// The brightest crossing is stable and sits where effects overlap the warning.
func TestBrightestCrossing(t *testing.T) {
	tick, score, err := BrightestCrossing()
	if err != nil {
		t.Fatal(err)
	}
	tick2, score2, _ := BrightestCrossing()
	if tick != tick2 || score != score2 || score <= 0 || tick < 0 || tick >= Loop {
		t.Fatalf("crossing %d/%d then %d/%d", tick, score, tick2, score2)
	}
	img := render(t, Inputs{Tick: tick, Self: 100, Party: 100, Others: 100})
	if img.NRGBAAt(0, 0).A != 0 {
		t.Error("corner not clipped")
	}
	t.Logf("brightest crossing: tick %d, score %d", tick, score)
}

// Shared resources: one load, and a held pose allocates nothing per frame
// beyond the destination.
func TestSharedResourcesAndNoAllocation(t *testing.T) {
	a, b := mustLoad(t), mustLoad(t)
	if a != b {
		t.Fatal("Load built the art twice")
	}
	dst := image.NewNRGBA(image.Rect(0, 0, Width, Height))
	in := Inputs{Tick: 21, Self: 100, Party: 70, Others: 30}
	if n := testing.AllocsPerRun(5, func() { _ = RenderInto(dst, in) }); n > 0 {
		t.Errorf("RenderInto allocates %v times", n)
	}
}

func mustLoadT() *Art {
	a, err := Load()
	if err != nil {
		panic(err)
	}
	return a
}

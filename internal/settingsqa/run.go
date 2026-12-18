package settingsqa

import (
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"errors"
	"fmt"
	"image"
	"image/draw"
	"sort"

	"arcanesteampunk/internal/menu"
	"arcanesteampunk/internal/menu/settings"
	"arcanesteampunk/internal/uiparts/fonts"
	uis "arcanesteampunk/internal/uiparts/settings"
	"arcanesteampunk/internal/uiparts/settings/preview"
)

// Fault is a deliberate defect injected into a replay, to show the checks fail.
type Fault int

const (
	FaultNone Fault = iota
	// FaultWrongUndo makes Undo restore the defaults instead of the last Apply.
	FaultWrongUndo
	// FaultHeldLeak ignores device loss, so a held button keeps acting.
	FaultHeldLeak
)

func (f Fault) String() string {
	return [...]string{"none", "wrong-undo", "held-leak"}[f]
}

// Options choose what Run replays.
type Options struct {
	Rev      string // source revision the outputs are keyed by
	Profiles []*settings.Profile
	Scales   []int // whole-number frame scales; 1 is 640x360
	Fault    Fault
}

// DefaultScales are the capture matrix sizes: 640x360, 1280x720, 1920x1080.
var DefaultScales = []int{1, 2, 3}

// Key identifies one output: revision, case, state, phase, scale and device profile.
type Key struct {
	Rev, Case, State, Phase, Profile string
	Scale                            int
}

func (k Key) String() string {
	return joinKey(k.Rev, k.Case, k.State, k.Phase, fmt.Sprintf("x%d", k.Scale), k.Profile)
}

// Observation is what one mark produced.
type Observation struct {
	Key         Key
	Facts       map[string]string
	LayoutHash  string // the SettingsFrame in native pixels
	PreviewHash string // the 246x122 preview window, or its warning pass, scaled by Key.Scale
}

// Failure is one failed check.
type Failure struct {
	Check, Where, Detail string
}

func (f Failure) String() string { return f.Check + " @ " + f.Where + ": " + f.Detail }

// Report is the full output of one Run. Observations are sorted by key.
type Report struct {
	Observations []Observation
	Failures     []Failure
}

// Digest is one hash over every observation, for comparing repeated runs.
func (r Report) Digest() string {
	h := sha256.New()
	for _, o := range r.Observations {
		fmt.Fprintf(h, "%s|%s|%s\n", o.Key, o.LayoutHash, o.PreviewHash)
		keys := make([]string, 0, len(o.Facts))
		for k := range o.Facts {
			keys = append(keys, k)
		}
		sort.Strings(keys)
		for _, k := range keys {
			fmt.Fprintf(h, "%s=%s\n", k, o.Facts[k])
		}
	}
	return hex.EncodeToString(h.Sum(nil))
}

// Metrics measures with the recorded Liberation table and falls back to a fixed
// per-rune advance for strings the table lacks, as the layout tests do. A fixed
// fallback keeps the run independent of the host's fonts.
type Metrics struct{}

func try(f func() float64, fb float64) (v float64) {
	defer func() {
		if recover() != nil {
			v = fb
		}
	}()
	return f()
}

func fallback(s string, size float64) float64 { return float64(len([]rune(s))) * size * 0.5 }

func (Metrics) Advance(s string, size float64) float64 {
	return try(func() float64 { return fonts.Recorded.Advance(s, size) }, fallback(s, size))
}
func (Metrics) Ascent(size float64) float64 {
	return try(func() float64 { return fonts.Recorded.Ascent(size) }, size*0.9)
}
func (Metrics) Descent(size float64) float64 {
	return try(func() float64 { return fonts.Recorded.Descent(size) }, size*0.25)
}
func (Metrics) LineHeight(size float64) float64 {
	return try(func() float64 { return fonts.Recorded.LineHeight(size) }, size*1.25)
}

func hashJSON(v any) string {
	b, err := json.Marshal(v)
	if err != nil {
		panic(err)
	}
	s := sha256.Sum256(b)
	return hex.EncodeToString(s[:])
}

// Scale enlarges img by a whole factor with nearest sampling.
func Scale(img *image.NRGBA, n int) *image.NRGBA {
	if n == 1 {
		return img
	}
	b := img.Bounds()
	out := image.NewNRGBA(image.Rect(0, 0, b.Dx()*n, b.Dy()*n))
	for y := 0; y < out.Rect.Dy(); y++ {
		for x := 0; x < out.Rect.Dx(); x++ {
			si := img.PixOffset(b.Min.X+x/n, b.Min.Y+y/n)
			di := out.PixOffset(x, y)
			copy(out.Pix[di:di+4], img.Pix[si:si+4])
		}
	}
	return out
}

// PreviewInputs turns a session's preview state into the compositor's inputs.
func PreviewInputs(s *settings.Session) preview.Inputs {
	p := s.Preview()
	return preview.Inputs{
		Tick: p.Phase, Paused: s.M.ManualPause,
		ReduceFlashing: s.M.Value("accessibility.reduce_flashing") == 1,
		ReduceMotion:   s.M.Value("accessibility.reduce_motion") == 1,
		Self:           p.Self, Party: p.Party, Others: p.Others,
	}
}

func imageHash(img *image.NRGBA) string {
	s := sha256.Sum256(img.Pix)
	return hex.EncodeToString(s[:])
}

// Run replays every case under every profile and scale. It never reads a clock
// or random source, so two runs with equal options return equal Digests.
func Run(cases []Case, o Options) Report {
	if len(o.Profiles) == 0 {
		o.Profiles = []*settings.Profile{settings.Controller, settings.Keyboard}
	}
	if len(o.Scales) == 0 {
		o.Scales = DefaultScales
	}
	var rep Report
	for _, c := range cases {
		for _, p := range o.Profiles {
			runCase(&rep, c, p, o)
		}
	}
	sort.SliceStable(rep.Observations, func(i, j int) bool {
		return rep.Observations[i].Key.String() < rep.Observations[j].Key.String()
	})
	return rep
}

func runCase(rep *Report, c Case, p *settings.Profile, o Options) {
	s := c.session(p)
	v := menu.NewSettingsView(Metrics{})
	var prev settings.Buttons
	leaves := 0
	step := func(held settings.Buttons, disc bool) {
		if o.Fault == FaultHeldLeak {
			disc = false
		}
		in := settings.Input{Held: p.Mask(raw(p, held)), Disconnected: disc}
		if s.Step(in) != settings.DestNone {
			leaves++
		}
		if o.Fault == FaultWrongUndo && held&settings.X != 0 && prev&settings.X == 0 {
			for _, id := range []string{self, party, others} {
				_ = s.M.Set(id, defaultOf(id))
			}
		}
		prev = held
		v.Layout(s)
	}
	step(0, false) // the device is connected and idle before the case starts
	for _, st := range c.Steps {
		switch st.Apply {
		case ApplyFail:
			s.M.ApplyHook = func(map[string]int) error { return errors.New("simulated write failure") }
		case ApplyOK:
			s.M.ApplyHook = nil
		}
		for i := 0; i < st.Ticks; i++ {
			step(st.Press, st.Disconnected)
		}
		if st.Mark == "" {
			continue
		}
		f := Facts(s)
		f["leaves"] = itoa(leaves)
		f["error"] = btoa(s.Err() != nil)
		frame := v.Layout(s)
		addFrameFacts(f, frame)
		pi := PreviewInputs(s)
		native, err := preview.Render(pi)
		if err != nil {
			rep.Failures = append(rep.Failures, Failure{"preview-render", c.ID + "/" + st.Mark, err.Error()})
			continue
		}
		if st.DangerOnly {
			if native, err = WarningPass(native); err != nil {
				rep.Failures = append(rep.Failures, Failure{"warning-pass", c.ID + "/" + st.Mark, err.Error()})
				continue
			}
		}
		where := joinKey(o.Rev, c.ID, st.Mark, p.Name)
		for k, want := range st.Want {
			if got := f[k]; got != want {
				rep.Failures = append(rep.Failures, Failure{"expected-" + k, where, fmt.Sprintf("want %s, got %s", want, got)})
			}
		}
		for _, fl := range CheckFrame(frame) {
			fl.Where = where + " " + fl.Where
			rep.Failures = append(rep.Failures, fl)
		}
		phase := fmt.Sprintf("t%03d", pi.VisibleTick())
		layout := hashJSON(frame)
		for _, sc := range o.Scales {
			facts := f
			if c.ID == "alternatives" {
				facts, err = alternativeFacts(f, frame, sc, st.Mark)
				if err != nil {
					rep.Failures = append(rep.Failures, Failure{"alternatives", where, err.Error()})
					continue
				}
			}
			rep.Observations = append(rep.Observations, Observation{
				Key:   Key{Rev: o.Rev, Case: c.ID, State: st.Mark, Phase: phase, Scale: sc, Profile: p.Name},
				Facts: facts, LayoutHash: layout, PreviewHash: imageHash(Scale(native, sc)),
			})
		}
	}
}

func defaultOf(id string) int {
	for _, c := range settings.Fixture() {
		for _, r := range c.Rows {
			if r.ID == id {
				return r.Default
			}
		}
	}
	return 0
}

func previewRender(s *settings.Session) (*image.NRGBA, error) {
	return preview.Render(PreviewInputs(s))
}

// alternativeFacts keeps the original beside every trial at identical focus,
// phase and scale. The production slider sheet has five rows of four stops,
// followed by the same pixels in greyscale.
func alternativeFacts(base map[string]string, frame *menu.SettingsFrame, scale int, mark string) (map[string]string, error) {
	f := make(map[string]string)
	for k, v := range base {
		f[k] = v
	}
	for _, plate := range frame.Plates {
		if !plate.State.Focused || !plate.Edited {
			continue
		}
		f["diamond"] = hashJSON(plate)
		plate.Diamond = image.Point{}
		f["no-diamond"] = hashJSON(plate)
	}
	for _, size := range []float64{fonts.SizeLabel, fonts.SizeLabelAlt} {
		for _, label := range []string{"Other players’ effects", stressLabel} {
			ink, origin, err := fonts.Render(label, size)
			if err != nil {
				return nil, err
			}
			sample := image.NewNRGBA(image.Rect(0, 0, 200, 24))
			draw.DrawMask(sample, ink.Bounds().Add(image.Pt(4, 16).Sub(origin)), image.White, image.Point{}, ink, image.Point{}, draw.Src)
			f[fmt.Sprintf("label-%g-%s", size, label)] = fmt.Sprintf("%s %.2f %v", imageHash(Scale(sample, scale)), Metrics{}.Advance(label, size), fonts.Wrap(Metrics{}, label, size, fonts.LabelWidth))
		}
	}
	sheet, err := uis.ProofSheet(uis.SheetCount - 1)
	if err != nil || sheet == nil {
		return nil, fmt.Errorf("slider proof unavailable: %v", err)
	}
	for edge := uis.EdgeOriginal; edge < uis.EdgeCount; edge++ {
		for i, name := range []string{"colour", "grey"} {
			if mark == "original-alongside" && edge != uis.EdgeOriginal {
				continue
			}
			if mark == "m1-pairs" && i == 1 || mark == "greyscale" && i == 0 {
				continue
			}
			y := 24 + int(edge)*30 + i*(int(uis.EdgeCount)*30+4)
			row := sheet.Img.SubImage(image.Rect(70, y, 640, y+30)).(*image.NRGBA)
			copyRow := image.NewNRGBA(image.Rect(0, 0, 570, 30))
			draw.Draw(copyRow, copyRow.Bounds(), row, row.Bounds().Min, draw.Src)
			f[name+"-"+edge.String()] = imageHash(Scale(copyRow, scale))
		}
	}
	return f, nil
}

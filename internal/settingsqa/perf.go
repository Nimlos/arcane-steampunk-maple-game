package settingsqa

import (
	"runtime"
	"sort"
	"time"

	"arcanesteampunk/internal/menu"
	"arcanesteampunk/internal/menu/settings"
)

// FrameBudgetMs is the 60 Hz whole-frame budget.
const FrameBudgetMs = 1000.0 / 60

// Clock returns a monotonic reading in nanoseconds. Tests pass a fake.
type Clock func() int64

// WallClock is the default Clock.
func WallClock() Clock {
	t0 := time.Now()
	return func() int64 { return int64(time.Since(t0)) }
}

// PerfOptions control a sampling run.
type PerfOptions struct {
	Rev   string
	Ticks int // ticks per workload; 3600 is 60 s of game time
	Warm  int // warm-up ticks before each workload
	Opens int // open/close cycles for the retained-growth check
	Clock Clock
}

// Stat is p50/p95/p99 and max of one timed phase, in milliseconds.
type Stat struct {
	Workload, Phase string
	Samples         int
	P50, P95, P99   float64
	Max             float64
	OverBudget      int // samples above FrameBudgetMs
	AllocsPerTick   float64
}

// Missing is a metric this headless driver cannot measure. It is reported
// explicitly so an absent number is never read as zero.
type Missing struct{ Metric, Reason string }

// OpenGrowth is the heap and allocation change over repeated opens.
type OpenGrowth struct {
	Opens                    int
	HeapBefore, HeapAfter    uint64
	RetainedBytes            int64
	AllocsPerOpen            float64
	ColdOpenMs, WarmReopenMs float64
}

// PerfReport is one sampling run.
type PerfReport struct {
	Rev       string
	Go        string
	OSArch    string
	BudgetMs  float64
	Stats     []Stat
	Growth    OpenGrowth
	Missing   []Missing
	Resources []Missing // reference budgets that need a live game to count
}

// MissingMetrics lists what the checklist asks for that only the real game on a
// device can supply. It never changes with the run.
func MissingMetrics() []Missing {
	return []Missing{
		{"presented-frame p50/p95/p99", "needs the running game and a window; run the factory scenarios or play on the device"},
		{"draw submission p50/p95/p99", "measured around Draw in cmd/game, which this driver does not call"},
		{"missed frames", "needs presented-frame timing"},
		{"draw batches and spikes", "needs the Ebitengine renderer"},
		{"texture count and bytes", "needs the Ebitengine renderer; compare the raw RGBA8 budgets by hand"},
		{"GPU time", "not observable from CPU timers; Xvfb cannot establish Switch performance"},
		{"cold open to first complete frame in the game", "headless cold-open (CPU layout and composite) is reported under Growth.ColdOpenMs"},
	}
}

func percentile(sorted []float64, p float64) float64 {
	if len(sorted) == 0 {
		return 0
	}
	i := int(p*float64(len(sorted)-1) + 0.5)
	return sorted[i]
}

func summarise(workload, phase string, ms []float64, allocs float64) Stat {
	s := append([]float64(nil), ms...)
	sort.Float64s(s)
	st := Stat{Workload: workload, Phase: phase, Samples: len(s), AllocsPerTick: allocs}
	if len(s) == 0 {
		return st
	}
	st.P50, st.P95, st.P99, st.Max = percentile(s, .5), percentile(s, .95), percentile(s, .99), s[len(s)-1]
	for _, v := range s {
		if v > FrameBudgetMs {
			st.OverBudget++
		}
	}
	return st
}

type workload struct {
	name  string
	setup func(*settings.Session)
	input func(tick int) settings.Input
}

func tapAt(tick, every int, b settings.Buttons) settings.Buttons {
	if tick%every == 0 {
		return b
	}
	return 0
}

func workloads() []workload {
	return []workload{
		{"full-animation", func(s *settings.Session) {
			_ = s.M.Set("interface.self", 100)
			_ = s.M.Set("interface.party", 100)
			_ = s.M.Set("interface.others", 100)
		},
			func(int) settings.Input { return settings.Input{} }},
		{"rapid-edits-and-scroll", nil, func(t int) settings.Input {
			// Alternate Left and Right every other tick, and a Down or Up every 40.
			var h settings.Buttons
			if t%2 == 0 {
				h = settings.Left
				if (t/2)%2 == 1 {
					h = settings.Right
				}
			}
			if t%80 < 40 {
				h |= tapAt(t, 40, settings.Down) &^ (settings.Left | settings.Right)
			}
			return settings.Input{Held: h}
		}},
		{"modal", func(s *settings.Session) {
			s.Step(settings.Input{Held: settings.Left})
			s.Step(settings.Input{})
			s.Step(settings.Input{Held: settings.Close})
			s.Step(settings.Input{})
		}, func(int) settings.Input { return settings.Input{} }},
		{"still", func(s *settings.Session) {
			_ = s.M.Set("accessibility.reduce_motion", 1)
		}, func(int) settings.Input { return settings.Input{} }},
	}
}

// Sample runs the headless workloads and returns timing for Update (Session.Step),
// layout and preview composite, separately. All numbers are CPU time on this host.
func Sample(o PerfOptions) (PerfReport, error) {
	if o.Ticks <= 0 {
		o.Ticks = 3600
	}
	if o.Warm < 0 {
		o.Warm = 0
	}
	if o.Opens <= 0 {
		o.Opens = 30
	}
	if o.Clock == nil {
		o.Clock = WallClock()
	}
	rep := PerfReport{
		Rev: o.Rev, Go: runtime.Version(), OSArch: runtime.GOOS + "/" + runtime.GOARCH,
		BudgetMs: FrameBudgetMs, Missing: MissingMetrics(),
		Resources: []Missing{
			{"raw RGBA8 budgets", "900 KiB cabinet, 117.2 KiB plate, 672 KiB waves, 2.5 MiB shared actor sheet: count in the game with texture counters"},
		},
	}
	for _, w := range workloads() {
		s := settings.NewSession(settings.Controller)
		v := menu.NewSettingsView(Metrics{})
		s.Step(settings.Input{})
		if w.setup != nil {
			w.setup(s)
		}
		var upd, lay, pre []float64
		var m0, m1 runtime.MemStats
		for t := -o.Warm; t < o.Ticks; t++ {
			in := w.input(max(t, 0))
			if t == 0 {
				runtime.GC()
				runtime.ReadMemStats(&m0)
			}
			a := o.Clock()
			s.Step(in)
			b := o.Clock()
			v.Layout(s)
			c := o.Clock()
			if _, err := previewRender(s); err != nil {
				return rep, err
			}
			d := o.Clock()
			if t >= 0 {
				upd = append(upd, float64(b-a)/1e6)
				lay = append(lay, float64(c-b)/1e6)
				pre = append(pre, float64(d-c)/1e6)
			}
		}
		runtime.ReadMemStats(&m1)
		per := float64(m1.Mallocs-m0.Mallocs) / float64(o.Ticks)
		whole := make([]float64, len(upd))
		for i := range whole {
			whole[i] = upd[i] + lay[i] + pre[i]
		}
		rep.Stats = append(rep.Stats,
			summarise(w.name, "update", upd, 0),
			summarise(w.name, "layout", lay, 0),
			summarise(w.name, "preview-composite", pre, 0),
			summarise(w.name, "cpu-total", whole, per))
	}
	g, err := openGrowth(o)
	rep.Growth = g
	return rep, err
}

func openGrowth(o PerfOptions) (OpenGrowth, error) {
	g := OpenGrowth{Opens: o.Opens}
	open := func() error {
		s := settings.NewSession(settings.Controller)
		v := menu.NewSettingsView(Metrics{})
		s.Step(settings.Input{})
		v.Layout(s)
		_, err := previewRender(s)
		return err
	}
	t0 := o.Clock()
	if err := open(); err != nil {
		return g, err
	}
	g.ColdOpenMs = float64(o.Clock()-t0) / 1e6
	t0 = o.Clock()
	if err := open(); err != nil {
		return g, err
	}
	g.WarmReopenMs = float64(o.Clock()-t0) / 1e6
	var m0, m1 runtime.MemStats
	runtime.GC()
	runtime.ReadMemStats(&m0)
	for i := 0; i < o.Opens; i++ {
		if err := open(); err != nil {
			return g, err
		}
	}
	runtime.GC()
	runtime.ReadMemStats(&m1)
	g.HeapBefore, g.HeapAfter = m0.HeapAlloc, m1.HeapAlloc
	g.RetainedBytes = int64(m1.HeapAlloc) - int64(m0.HeapAlloc)
	g.AllocsPerOpen = float64(m1.Mallocs-m0.Mallocs) / float64(o.Opens)
	return g, nil
}

package settingsqa

import (
	"strings"
	"testing"
)

// fakeClock advances 1 ms per reading, except every 7th reading, which jumps
// 20 ms, so the percentiles and the over-budget count are exactly known.
func fakeClock() Clock {
	var n, t int64
	return func() int64 {
		n++
		if n%7 == 0 {
			t += 20e6
		} else {
			t += 1e6
		}
		return t
	}
}

func TestSampleReportsEveryWorkloadPhaseAndMissingMetrics(t *testing.T) {
	r, err := Sample(PerfOptions{Rev: "x", Ticks: 30, Warm: 3, Opens: 3, Clock: fakeClock()})
	if err != nil {
		t.Fatal(err)
	}
	seen := map[string]bool{}
	for _, s := range r.Stats {
		seen[s.Workload+"/"+s.Phase] = true
		if s.Samples != 30 {
			t.Errorf("%s/%s: %d samples", s.Workload, s.Phase, s.Samples)
		}
		if !(s.P50 <= s.P95 && s.P95 <= s.P99 && s.P99 <= s.Max) {
			t.Errorf("%s/%s: percentiles out of order %+v", s.Workload, s.Phase, s)
		}
	}
	for _, w := range []string{"full-animation", "rapid-edits-and-scroll", "modal", "still"} {
		for _, p := range []string{"update", "layout", "preview-composite", "cpu-total"} {
			if !seen[w+"/"+p] {
				t.Errorf("missing %s/%s", w, p)
			}
		}
	}
	var over int
	for _, s := range r.Stats {
		over += s.OverBudget
	}
	if over == 0 {
		t.Error("the fake 20 ms readings were not counted over budget")
	}
	names := ""
	for _, m := range r.Missing {
		if m.Reason == "" {
			t.Errorf("%s has no reason", m.Metric)
		}
		names += m.Metric + ";"
	}
	for _, want := range []string{"presented-frame", "draw submission", "texture", "GPU time"} {
		if !strings.Contains(names, want) {
			t.Errorf("unavailable list lacks %q", want)
		}
	}
	if r.Growth.Opens != 3 || r.Growth.ColdOpenMs <= 0 {
		t.Errorf("growth %+v", r.Growth)
	}
}

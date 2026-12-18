package settingsqa

import (
	"strings"
	"testing"

	"arcanesteampunk/internal/menu"
	"arcanesteampunk/internal/menu/settings"
)

func fails(r Report) []string {
	var s []string
	for _, f := range r.Failures {
		s = append(s, f.String())
	}
	return s
}

func TestReplayPassesEveryCase(t *testing.T) {
	r := Run(All(), Options{Rev: "test"})
	if len(r.Failures) > 0 {
		t.Fatalf("failures:\n%s", strings.Join(fails(r), "\n"))
	}
	if len(r.Observations) == 0 {
		t.Fatal("no observations")
	}
}

func TestRepeatedRunsAgree(t *testing.T) {
	a := Run(All(), Options{Rev: "r1"}).Digest()
	b := Run(All(), Options{Rev: "r1"}).Digest()
	if a != b {
		t.Fatalf("digests differ: %s %s", a, b)
	}
	if c := Run(All(), Options{Rev: "r2"}).Digest(); c == a {
		t.Fatal("digest ignores the revision")
	}
}

func TestOutputsAreKeyedByRevisionStatePhaseScaleProfile(t *testing.T) {
	r := Run(Functional()[:1], Options{Rev: "abc"})
	seen := map[string]bool{}
	for _, o := range r.Observations {
		k := o.Key
		if k.Rev != "abc" || k.Case == "" || k.State == "" || !strings.HasPrefix(k.Phase, "t") || k.Scale == 0 || k.Profile == "" {
			t.Fatalf("incomplete key %+v", k)
		}
		if seen[k.String()] {
			t.Fatalf("duplicate key %s", k)
		}
		seen[k.String()] = true
	}
	if want := len(Functional()[0].Steps); len(seen) == 0 || want == 0 {
		t.Fatal("nothing keyed")
	}
}

func TestCaptureSetCoversEveryScaleAndProfile(t *testing.T) {
	r := Run(Capture(), Options{Rev: "x"})
	type sp struct {
		scale   int
		profile string
	}
	got := map[sp]bool{}
	for _, o := range r.Observations {
		got[sp{o.Key.Scale, o.Key.Profile}] = true
	}
	for _, sc := range []int{1, 2, 3} {
		for _, p := range []string{"controller", "keyboard"} {
			if !got[sp{sc, p}] {
				t.Errorf("missing scale %d profile %s", sc, p)
			}
		}
	}
}

// Every state the review checklist's capture matrix names has a replayed mark.
func TestCaptureSetReplaysEveryMatrixState(t *testing.T) {
	got := map[string]bool{}
	for _, o := range Run(Capture(), Options{Rev: "x", Scales: []int{1}}).Observations {
		got[o.Key.Case+"/"+o.Key.State] = true
	}
	for set, states := range map[string][]string{
		"baseline and draft": {"baseline-and-draft/applied-100-70-30", "baseline-and-draft/edited-90-70-30",
			"baseline-and-draft/draft-0-0-0", "baseline-and-draft/draft-100-100-100"},
		"isolation": {"isolation/only-self", "isolation/only-party", "isolation/only-others",
			"isolation/warning-only-zero", "isolation/warning-only-full", "brightest-crossing/all-100-at-crossing"},
		"playback": {"playback/playing-t21", "playback/manual-pause", "playback/reduce-motion-only",
			"playback/reduce-flashing-only", "playback/both-reductions", "playback/resumed"},
		"navigation": {"navigation/chat-after-five-downs", "navigation/remembered-offset",
			"navigation/clean-category-edits-elsewhere", "navigation-unavailable/unavailable-focused",
			"navigation-empty/empty-keeps-category-focus", "navigation-stress-label/wrapped-label"},
		"alternatives": {"alternatives/m1-pairs", "alternatives/greyscale", "alternatives/original-alongside"},
		"recovery": {"recovery/defaults-confirmed", "recovery/defaults-dialog", "recovery/undo-dialog", "recovery/leave-dialog",
			"failed-apply-then-retry/failed-apply", "recovery/leave-cancelled", "recovery/restored-90"},
	} {
		for _, s := range states {
			if !got[s] {
				t.Errorf("%s: no capture of %s", set, s)
			}
		}
	}
}

// The isolated warning is the same at zero and full effects, and the held poses
// equal the playing frame at tick 21.
func TestCapturePairsMatch(t *testing.T) {
	hash := map[string]string{}
	for _, o := range Run(Capture(), Options{Rev: "x", Scales: []int{1}, Profiles: []*settings.Profile{settings.Controller}}).Observations {
		hash[o.Key.Case+"/"+o.Key.State] = o.PreviewHash
	}
	for _, p := range [][2]string{
		{"isolation/warning-only-zero", "isolation/warning-only-full"},
		{"playback/playing-t21", "playback/manual-pause"},
		{"playback/playing-t21", "playback/reduce-flashing-only"},
		{"playback/playing-t21", "playback/reduce-motion-only"},
		{"playback/playing-t21", "playback/both-reductions"},
	} {
		if hash[p[0]] == "" || hash[p[0]] != hash[p[1]] {
			t.Errorf("%s and %s differ: %.8s %.8s", p[0], p[1], hash[p[0]], hash[p[1]])
		}
	}
	if hash["isolation/warning-only-full"] == hash["baseline-and-draft/draft-100-100-100"] {
		t.Error("the warning pass still holds the scene")
	}
}

func TestWrongUndoFails(t *testing.T) {
	r := Run(Functional(), Options{Rev: "x", Fault: FaultWrongUndo})
	if !hasFailure(r, "undone-90") {
		t.Fatalf("wrong Undo not caught: %v", fails(r))
	}
}

func TestHeldInputLeakageFails(t *testing.T) {
	r := Run(Functional(), Options{Rev: "x", Fault: FaultHeldLeak})
	if !hasFailure(r, "no-leak") {
		t.Fatalf("held-input leak not caught: %v", fails(r))
	}
}

func hasFailure(r Report, state string) bool {
	for _, f := range r.Failures {
		if strings.Contains(f.Where, "/"+state+"/") {
			return true
		}
	}
	return false
}

func TestWarningLayerStableAndChangeCaught(t *testing.T) {
	f, res, err := CheckWarning()
	if err != nil || len(f) > 0 {
		t.Fatalf("clean warning failed: %v %v", err, f)
	}
	if res.Danger == 0 {
		t.Fatal("no opaque warning pixels compared")
	}
	if res.Background == 0 {
		t.Log("no translucent warning pixels in the art")
	}
	f, _, err = CheckWarningChanged()
	if err != nil || len(f) == 0 {
		t.Fatalf("changed warning not caught: %v %v", err, f)
	}
}

func TestClippedGripCaught(t *testing.T) {
	s := settings.NewSession(settings.Controller)
	s.Step(settings.Input{})
	for _, v := range []int{0, 50, 100} {
		_ = s.M.Set("interface.self", v)
		view := menu.NewSettingsView(Metrics{})
		fr := view.Layout(s)
		if f := CheckFrame(fr); len(f) > 0 {
			t.Fatalf("value %d: unexpected %v", v, f)
		}
		if f := CheckFrame(ClipGrip(fr)); len(f) == 0 {
			t.Fatalf("value %d: clipped grip not caught", v)
		}
	}
}

func TestMatchedAlternatives(t *testing.T) {
	for _, o := range Run(Capture(), Options{Rev: "pairs", Scales: []int{1, 2}}).Observations {
		if o.Key.Case != "alternatives" {
			continue
		}
		f := o.Facts
		if f["diamond"] == f["no-diamond"] {
			t.Fatal("missing edited plate contrast")
		}
		for _, label := range []string{"Other players’ effects", stressLabel} {
			if f["label-12-"+label] == "" || f["label-11.5-"+label] == "" {
				t.Fatal("missing font comparison", label)
			}
		}
		seen := map[string]bool{"": true}
		for _, mode := range []string{"colour", "grey"} {
			for _, edge := range []string{"original", "separator", "ticks", "both", "continuous"} {
				if o.Key.State == "original-alongside" && edge != "original" {
					continue
				}
				if o.Key.State == "m1-pairs" && mode == "grey" || o.Key.State == "greyscale" && mode == "colour" {
					continue
				}
				h := f[mode+"-"+edge]
				if seen[h] {
					t.Fatal("missing or duplicate slider row", mode, edge)
				}
				seen[h] = true
			}
		}
	}
}

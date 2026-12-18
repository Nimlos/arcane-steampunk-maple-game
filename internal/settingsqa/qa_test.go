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

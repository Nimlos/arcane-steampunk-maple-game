package travellerview

import (
	"testing"

	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/travellerframes"
)

func TestStudySheet(t *testing.T) {
	img, err := StudySheet()
	if err != nil {
		t.Fatal(err)
	}
	for i := range studyCells {
		origin := StudyRect(i).Min
		bottom := -1
		for x := range travellerframes.CellW {
			for y := range travellerframes.CellH {
				_, _, _, alpha := img.At(origin.X+x, origin.Y+y).RGBA()
				if alpha != 0 {
					bottom = max(bottom, y)
				}
			}
		}
		key := i % poseCount
		if i >= relaxedStart {
			key = (i - relaxedStart) % runKeys
		}
		grounded := key < 12 && key%6 < 4 || key >= launch && key < vertical
		if bottom < 0 || bottom >= travellerframes.AnchorY || (bottom == travellerframes.AnchorY-1) != grounded {
			t.Errorf("cell %d bottom %d, grounded %t", i, bottom, grounded)
		}
	}
}

func TestStudySwitch(t *testing.T) {
	r := newRig(t, mapOf(floor))
	check := func(want int) {
		t.Helper()
		before := r.a.Frame()
		for _, s := range []Study{Agile, Expressive, Current, Agile} {
			cell, ok := r.a.StudyCell(s)
			if want < 0 || s == Current {
				if ok {
					t.Fatalf("%v should use original", s)
				}
			} else if !ok || cell != want+(int(s)-1)*poseCount {
				t.Fatalf("%v got %d,%t want pose %d", s, cell, ok, want)
			}
		}
		if r.a.Frame() != before {
			t.Fatal("study changed original animation")
		}
	}
	check(-1)
	r.step(right, 1)
	check(launch)
	r.step(right, 12)
	r.step(left, 1)
	check(pivot)
	r.step(none, 1)
	check(brake)
	r.step(jump, 1)
	check(vertical)
	r.step(right, 16)
	check(vertical + 2)
	r.step(right, 24)
	check(absorb)
	r.step(right, 1)
	check(absorb)
	r.step(sim.Command{Jump: true, Move: 1}, 1)
	check(leap)
	r.step(none, 16)
	check(leap + 2)
	r.step(attack, 1)
	check(-1)
	r.step(sim.Command{Restart: true}, sim.RestartHoldTicks)
	check(-1)
}

func TestStudyDistance(t *testing.T) {
	for s, stride := range map[Study]int{Agile: 60, Expressive: 72, Relaxed: 72, Compact: 72} {
		r := newRig(t, mapOf(floor))
		r.w.Body.WalkSpeed = 2 * sim.Unit
		r.step(right, 6)
		start, ok := r.a.StudyCell(s)
		seen := map[int]bool{}
		for range stride / 2 {
			r.step(right, 1)
			cell, _ := r.a.StudyCell(s)
			seen[cell] = true
		}
		if end, _ := r.a.StudyCell(s); !ok || start != end || len(seen) != 12 {
			t.Errorf("%s stride %d to %d over %d keys", s, start, end, len(seen))
		}
	}
}

// A, D and E must change feet together, even across a reversal or landing.
func TestRunVariantsMatchCurrentRun(t *testing.T) {
	r := newRig(t, mapOf(floor))
	run, _ := atlas(t).Tag("Run")
	if run.Last-run.First+1 != runKeys {
		t.Fatal("run lengths differ")
	}
	for _, segment := range []struct {
		c sim.Command
		n int
	}{
		{none, 4}, {right, 37}, {left, 20}, {jump, 1}, {right, 49}, {attack, 1}, {right, 26}, {none, 10},
	} {
		for range segment.n {
			r.step(segment.c, 1)
			frame := r.a.Frame()
			running := frame >= run.First && frame <= run.Last
			for study, start := range map[Study]int{Relaxed: relaxedStart, Compact: compactStart} {
				cell, ok := r.a.StudyCell(study)
				if ok != running || ok && cell-start != frame-run.First {
					t.Fatalf("original frame %d, %s cell %d active %t", frame, study, cell, ok)
				}
			}
		}
	}
}

func TestCompactKeepsUpperBodyAndFootContact(t *testing.T) {
	img, err := StudySheet()
	if err != nil {
		t.Fatal(err)
	}
	for i := range runKeys {
		d, e := StudyRect(relaxedStart+i).Min, StudyRect(compactStart+i).Min
		changed := false
		for y := range travellerframes.CellH {
			for x := range travellerframes.CellW {
				if img.At(d.X+x, d.Y+y) == img.At(e.X+x, e.Y+y) {
					continue
				}
				if y < 29 || y == travellerframes.AnchorY-1 {
					t.Fatalf("pose %d changed upper body or planted sole at %d,%d", i, x, y)
				}
				changed = true
			}
		}
		if !changed {
			t.Errorf("pose %d has identical legs", i)
		}
	}
}

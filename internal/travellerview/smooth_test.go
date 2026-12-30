package travellerview

import (
	"image"
	"testing"

	"arcanesteampunk/docs/art"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/travellerframes"
	"arcanesteampunk/internal/tuning"
)

func TestSmoothStrip(t *testing.T) {
	sheet, err := StudySheet()
	if err != nil {
		t.Fatal(err)
	}
	// Each sixth sample must reproduce the selected D pose down to the
	// last pixel, including the wrap from the far to the near support.
	for key := range runKeys {
		old, next := StudyRect(relaxedStart+key).Min, StudyRect(smoothRun+key*6).Min
		for y := range travellerframes.CellH {
			for x := range travellerframes.CellW {
				if sheet.At(old.X+x, old.Y+y) != sheet.At(next.X+x, next.Y+y) {
					t.Fatalf("D key %d changed at %d,%d", key, x, y)
				}
			}
		}
	}
	for cell := smoothRun; cell < smoothRun+smoothCells; cell++ {
		rect := StudyRect(cell)
		bottom := -1
		for y := range rect.Dy() {
			for x := range rect.Dx() {
				if _, _, _, alpha := sheet.At(rect.Min.X+x, rect.Min.Y+y).RGBA(); alpha != 0 {
					bottom = y
					break
				}
			}
		}
		grounded := true
		switch {
		case cell < smoothWalk:
			grounded = (cell-smoothRun)%36 < 20
		case cell >= turn && cell < rise:
			grounded = (cell-turn)%36 < 20
		case cell >= rise && cell < touch:
			grounded = (cell-rise)%40 == 0
		}
		if bottom < 0 || bottom >= travellerframes.AnchorY || (bottom == travellerframes.AnchorY-1) != grounded {
			t.Errorf("cell %d: last pixel %d, grounded %t", cell, bottom, grounded)
		}
	}
}

func TestPlantedToeFollowsScreenRounding(t *testing.T) {
	for _, study := range []Study{Smooth, Spring} {
		t.Run(study.String(), func(t *testing.T) { checkToe(t, study) })
	}
}

func checkToe(t *testing.T, study Study) {
	sheet, err := StudySheet()
	if err != nil {
		t.Fatal(err)
	}
	for _, dir := range []int{-1, 1} {
		for _, speed := range []int{sim.Unit, 2 * sim.Unit, 640, 711} {
			r := newRig(t, mapOf(floor))
			r.w.Body.WalkSpeed = speed
			start := r.w.Player.X / sim.Unit
			for tick := range 44 {
				r.step(sim.Command{Move: dir}, 1)
				body := r.a.Body(study)
				if body.Sheet != "study" || body.Count != 1 || body != r.a.Body(study) {
					t.Fatalf("unexpected or changing drawing at tick %d: %+v", tick, body)
				}
				px := (r.w.Player.X + sim.Unit/2) / sim.Unit
				distance := (px - start) * dir
				step := 36
				if r.a.State() == Walk {
					step = 18
				}
				phase := distance % step
				if step == 18 && phase < 2 { // heel first
					continue
				}
				origin := StudyRect(body.Cells[0]).Min
				toe := -1
				for x := range 64 {
					if _, _, _, alpha := sheet.At(origin.X+x, origin.Y+55).RGBA(); alpha != 0 {
						toe = x
					}
				}
				if phase >= 20 {
					if toe != -1 {
						t.Fatalf("expected flight at %d", distance)
					}
				} else if toe+phase != 44 {
					t.Fatalf("dir %d speed %d distance %d: toe slipped to %d", dir, speed, distance, toe+phase)
				}
			}
		}
	}
}

func TestSmoothInterruptions(t *testing.T) {
	r := newRig(t, mapOf(floor))
	check := func(sheet string, cell int) {
		t.Helper()
		if got := r.a.Body(Smooth); got != single(sheet, cell) {
			t.Fatalf("got %+v, want %s %d", got, sheet, cell)
		}
	}
	r.step(right, 1)
	check("study", drive+3)
	r.step(none, 1)
	check("study", tap)
	r.step(sim.Command{Move: 1, Jump: true}, 1)
	check("study", forward)
	r.step(right, 18)
	check("study", forward+18)
	r.step(right, 1)
	check("study", forward+19)
	r.step(right, 21)
	check("study", forwardTouch)
	r.step(right, 1)
	check("study", recoverRun+r.a.stridePixel())
	r.step(jump, 1)
	check("study", rise)
	r.step(none, 40)
	check("study", touch)
	r.step(jump, 1)
	check("air", 40)
	r.step(sim.Command{Restart: true}, sim.RestartHoldTicks)
	check("", r.a.Frame())

	r = newRig(t, mapOf(floor))
	r.step(sim.Command{Jump: true, Move: 1}, 1)
	r.step(right, 39)
	r.step(left, 1)
	check("air", 36)
	r.step(left, 1)
	check("air", 37)
}

func TestMovingCombatLayers(t *testing.T) {
	for study, first := range map[Study]int{Smooth: smoothRun, Spring: springRun} {
		t.Run(study.String(), func(t *testing.T) { checkMovingLayers(t, study, first, false) })
	}
	t.Run("field", func(t *testing.T) { checkMovingLayers(t, Spring, springRun, true) })
}

func checkMovingLayers(t *testing.T, study Study, first int, field bool) {
	load, motion := art.MotionSheet, StudySheet
	if field {
		load, motion = art.TravellerSheet, FieldSheet
	}
	parts, err := load("combat-layers", LayerColumns, LayerRows)
	if err != nil {
		t.Fatal(err)
	}
	sheet, err := motion()
	if err != nil {
		t.Fatal(err)
	}
	for _, sk := range []sim.Skill{sim.NoSkill, sim.HeavyStrike, sim.Sweep} {
		for _, speed := range []int{sim.Unit, 640} {
			r := newRig(t, arena(500))
			r.w.Body.WalkSpeed = speed
			r.w.Progress.Skill = sk
			for tick := range 21 {
				r.step(sim.Command{
					Move:   1,
					Attack: tick == 0 && sk == sim.NoSkill,
					Skill:  tick == 0 && sk != sim.NoSkill,
				}, 1)
				got := r.a.Body(study)
				original := r.a.Body(Relaxed)
				if got.Count != 3 || got.Sheet != "combat-layers" || original.Sheet != "combat" ||
					got.Cells[2]/LayerColumns != original.Cells[0]/55 || got.Cells[0] >= LayerColumns*LayerRows {
					t.Fatalf("skill %v tick %d: gesture mismatch %+v vs %+v", sk, tick, got, original)
				}
				leg := got.Cells[1]
				src := image.Pt(leg%LayerColumns*64, leg/LayerColumns*64)
				want := first
				if r.a.State() == Walk {
					want = smoothWalk
				}
				ref := StudyRect(want + r.a.stridePixel()).Min
				for y := 42; y < 56; y++ {
					for x := range 64 {
						if parts.At(src.X+x, src.Y+y) != sheet.At(ref.X+x, ref.Y+y) {
							t.Fatalf("skill %v tick %d: boot changed at %d,%d", sk, tick, x, y)
						}
					}
				}
			}
		}
	}
}

func TestSmoothTurnKeepsTheSupportingStep(t *testing.T) {
	// Reverse at each position in a stride, including both flight phases.
	// The boot reflects with the body. Travel continues through the turn.
	for ticks := 10; ticks < 46; ticks++ {
		r := newRig(t, mapOf(floor))
		r.w.Body.WalkSpeed = 2 * sim.Unit
		r.step(right, ticks)
		reflected := (19 - ticks*2 + 2*runStridePx) % runStridePx
		for i := range 12 {
			r.step(left, 1)
			phase := (reflected + (i+1)*2) % runStridePx
			first := smoothRun
			if i < 6 {
				first = turn + i/2*runStridePx
			}
			if got := r.a.Body(Smooth); got != single("study", first+phase) || r.a.Facing() != -1 {
				t.Fatalf("reversed after %d ticks, age %d: %+v, want %d", ticks, i, got, first+phase)
			}
		}
		r.step(none, 1)
		stop := block
		if (reflected+24)%36 >= 20 {
			stop = catch
		}
		if got := r.a.Body(Smooth); got != single("study", stop) {
			t.Fatalf("release after turn at %d: %+v, want cell %d", ticks, got, stop)
		}
		r.step(right, 1)
		if r.a.Body(Smooth) != single("study", drive+2) {
			t.Fatal("turn leaked into next start")
		}
	}
}

func TestSmoothFallsBackOnLockedRetreatAndCeiling(t *testing.T) {
	r := newRig(t, arena(500))
	r.step(sim.Command{Move: 1, Attack: true}, 1)
	r.step(left, 1)
	if got := r.a.Body(Smooth); got != r.a.Body(Relaxed) || got.Sheet != "combat" || r.a.Facing() != 1 {
		t.Fatalf("lost backstep under locked swing: %+v", got)
	}
	r = newRig(t, mapOf(func(x, y int) bool { return floor(x, y) || y == 10 }))
	r.step(jump, 1)
	r.step(none, 5)
	if got := r.a.Body(Smooth); got != single("air", 48) {
		t.Fatalf("ceiling: %+v", got)
	}
}

func BenchmarkBody(b *testing.B) {
	a, _, err := travellerframes.Load()
	if err != nil {
		b.Fatal(err)
	}
	tu, err := tuning.Default()
	if err != nil {
		b.Fatal(err)
	}
	for _, s := range []Study{Relaxed, Smooth, Spring} {
		for _, swing := range []bool{false, true} {
			w := sim.New(tu, arena(500))
			an := New(a, w)
			for i := range 15 {
				c := sim.Command{Move: 1, Attack: swing && i == 6}
				w.Step(c)
				an.Observe(w, c)
			}
			label := "/Run"
			if swing {
				label = "/Strike"
			}
			b.Run(s.String()+label, func(b *testing.B) {
				b.ReportAllocs()
				for b.Loop() {
					an.Body(s)
				}
			})
		}
	}
}

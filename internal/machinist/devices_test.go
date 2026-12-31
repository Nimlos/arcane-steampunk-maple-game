package machinist

import (
	"image"
	"testing"

	"arcanesteampunk/internal/machinist/trial"
	"arcanesteampunk/internal/sim"
)

func TestReedbankEffects(t *testing.T) {
	r, err := trial.New()
	if err != nil {
		t.Fatal(err)
	}
	g := Game{Trial: r}
	if err := g.gear.load(); err != nil {
		t.Fatal(err)
	}
	r.Kit.Full = true
	r.Reset(trial.Escape, sim.Command{})
	for tick := 1; tick <= 150; tick++ {
		r.Step(trial.Demo(tick, true))
		g.fx.observe(&g)
		if g.stacked() != (tick >= 54 && tick < 66) {
			t.Fatalf("wheel and pod overlap at unexpected time on tick %d", tick)
		}
		for cue, span := range map[string][3]int{
			"exchange": {g.fx.swap, 54, 12},
			"shock":    {g.fx.shock, 66, 14},
			"collapse": {g.fx.burst, 102, collapseTicks},
			"dividend": {g.fx.tooth, 125, 18},
		} {
			want := 0
			if tick >= span[1] {
				want = max(0, span[1]+span[2]-tick)
			}
			if span[0] != want {
				t.Errorf("tick %d, %s has %d updates left, want %d", tick, cue, span[0], want)
			}
		}
	}
}

func TestEffectExposures(t *testing.T) {
	r, err := trial.New()
	if err != nil {
		t.Fatal(err)
	}
	pull := r.Kit.Tuning.Grenade.Pull
	if collapseCel(pull-1, pull) != 13 || collapseCel(pull, pull) != 14 {
		t.Fatal("expected a dark core until the pull ends, then a single flash")
	}
	for _, clip := range []struct {
		name                string
		length, first, last int
		cell                func(int) int
	}{
		{"Grand Assembly", assemblyTicks - launchTicks, 0, 7, assemblyCel},
		{"Gravity Grenade", collapseTicks, 11, 18, func(age int) int { return collapseCel(age, pull) }},
	} {
		prev := clip.first
		for i := range clip.length {
			next := clip.cell(i)
			if next < prev || next > prev+1 || i == 0 && next != clip.first {
				t.Fatalf("%s changed from cell %d to %d on tick %d", clip.name, prev, next, i)
			}
			prev = next
		}
		if prev != clip.last {
			t.Errorf("%s ended on cell %d", clip.name, prev)
		}
	}
}

func TestAssemblyUnfoldsFromBack(t *testing.T) {
	for _, dir := range []int{1, -1} {
		for _, distance := range []int{0, 144, -144} {
			ground := image.Pt(264+dir*distance, 272)
			launch := shoulder(264, 272, dir, 1)
			if launch.center != image.Pt(264-8*dir, 241) {
				t.Fatalf("unexpected shoulder position %v", launch.center)
			}
			for age, want := range []int{8, 8, 9, 9, 10, 10, 11, 11, 11, 12, 12, 12, 0} {
				cel, at := launch.unfold(ground, age)
				if cel != want {
					t.Fatalf("tick %d, got cel %d want %d", age, cel, want)
				}
				if age == 0 && at != launch.center || age == 6 && at.Y >= 215 || age == launchTicks && at != ground.Sub(image.Pt(0, 51)) {
					t.Fatalf("tick %d, wrong arc from %v to %v through %v", age, launch.center, ground, at)
				}
			}
		}
	}
}

func TestAssemblyHoldAndRelease(t *testing.T) {
	r, err := trial.New()
	if err != nil {
		t.Fatal(err)
	}
	r.Kit.Full = true
	g := Game{Trial: r}
	step := func(c sim.Command) { r.Step(c); g.fx.observe(&g) }
	r.Reset(trial.CatchBoth, sim.Command{})
	step(sim.Command{Assembly: true})
	if g.assemblyGesture() == 0 || g.fx.crab != 0 {
		t.Fatal("tap should prime the shoulder latch")
	}
	step(sim.Command{CancelAssembly: true})
	if g.assemblyGesture() != 0 || g.fx.crab != 0 {
		t.Fatal("cancelled hold started a summon")
	}
	step(sim.Command{Assembly: true})
	step(sim.Command{})
	if !r.Kit.Assembly.Built || r.Kit.Assembly.Remote || g.fx.crab != assemblyTicks || g.fx.launch.cel != 8 {
		t.Fatal("local release skipped the clasp")
	}
	r.Reset(trial.CatchBoth, sim.Command{})
	g.fx = effects{}
	step(sim.Command{Wheel: true})
	for range 18 {
		step(sim.Command{})
	}
	for range r.Kit.Tuning.Assembly.Hold - 1 {
		step(sim.Command{Assembly: true})
	}
	primed := g.fx.launch
	if primed.cel != 9 || g.fx.crab != 0 {
		t.Fatal("extended hold should open the clasp without launching")
	}
	step(sim.Command{Assembly: true})
	if !r.Kit.Assembly.Remote || g.fx.crab != assemblyTicks || g.fx.flash != 0 {
		t.Fatal("remote launch should start at the shoulder without a hit")
	}
	for age := 1; age <= assemblyTicks; age++ {
		step(sim.Command{Move: -1})
		if g.fx.launch != primed {
			t.Fatal("moving displaced the launched crab")
		}
		delay := r.Kit.Tuning.Assembly.StrikeDelay
		ground := image.Pt(408, 272)
		if age >= delay && age < delay+6 {
			cel, at := g.fx.crabPose(ground, delay)
			want := [...]int{13, 13, 14, 14, 14, 5}[age-delay]
			if cel != want || at != ground.Sub(image.Pt(0, 51)) {
				t.Fatalf("wrong loaded closure at +%d: cel %d at %v", age-delay, cel, at)
			}
		}
		switch {
		case age < delay:
			if g.fx.flash != 0 || r.World.Monsters[0].HP != 30 || r.World.Monsters[1].HP != 30 {
				t.Fatalf("early remote impact at age %d", age)
			}
		case age == delay:
			prev, _ := primed.unfold(ground, assemblyTicks-g.fx.crab-1)
			cel, _ := primed.unfold(ground, assemblyTicks-g.fx.crab)
			if prev != 3 || cel != 4 || len(g.fx.flashes) != 2 || g.fx.flash != impactTicks ||
				r.World.Monsters[0].HP != 4 || r.World.Monsters[1].HP != 4 {
				t.Fatalf("claws, damage and flashes out of sync at age %d", age)
			}
		case g.fx.flash != max(0, impactTicks-(age-delay)):
			t.Fatalf("unexpected flash at age %d", age)
		}
	}
	if g.fx.crab != 0 || g.assemblyGesture() != 0 {
		t.Fatal("summon outlasted the animation")
	}
	r.Reset(trial.CatchBoth, sim.Command{})
	step(sim.Command{Assembly: true})
	step(sim.Command{})
	delay := r.Kit.Tuning.Assembly.StrikeDelay
	for range delay {
		step(sim.Command{})
	}
	if cel, _ := g.fx.crabPose(image.Pt(264, 272), delay); cel != 4 || g.fx.crabHit {
		t.Fatal("an empty closure replayed the previous hit")
	}
}

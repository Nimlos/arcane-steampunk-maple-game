package machinist

import (
	"testing"

	"arcanesteampunk/internal/machinist/trial"
	"arcanesteampunk/internal/sim"
)

func TestDevicePrompts(t *testing.T) {
	r, err := trial.New()
	if err != nil {
		t.Fatal(err)
	}
	g := Game{Trial: r}
	g.Kit.Full = true
	g.Reset(trial.CatchBoth, sim.Command{})
	check := func(action, detail, crab string, color int) {
		t.Helper()
		a, d, c := g.wheelPrompt()
		if a != action || d != detail || c != color || g.assemblyPrompt() != crab {
			t.Fatalf("tick %d: %s %s, color %x, Assembly %s", g.Kit.Tick, a, d, c, g.assemblyPrompt())
		}
	}
	g.Step(sim.Command{Wheel: true})
	check("Flying", "Wait", "Busy", gold)
	for range 12 {
		g.Step(sim.Command{})
	}
	check("Swap", "Free", "Hold · 12 MP", mint)
	g.Step(sim.Command{})
	g.Step(sim.Command{Grenade: true})
	check("Swap", "Free", "Busy", mint)
	for range 18 {
		g.Step(sim.Command{})
	}
	g.Step(sim.Command{Skill: true})
	check("Swap", "After bite", "Busy", gold)
	if d, c := g.followUp(g.Kit.Grenade.Fuse, violet); d != "After bite" || c != gold {
		t.Fatal("grenade offered a burst during the cast")
	}
	for range 11 {
		g.Step(sim.Command{})
	}
	check("Swap", "Free", "Busy", mint)
	if d, c := g.followUp(g.Kit.Grenade.Fuse, violet); d != "Free" || c != violet {
		t.Fatal("grenade stayed locked after the bite")
	}
	for g.Kit.Wheel.Window > 13 {
		g.Step(sim.Command{})
	}
	check("Swap", "Free", "Hold · 12 MP", mint)
	g.Step(sim.Command{})
	check("Swap", "Free", "Tap · 12 MP", mint)
}

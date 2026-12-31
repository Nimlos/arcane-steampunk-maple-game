package machinist

import (
	"image"
	"testing"

	"arcanesteampunk/internal/hud"
	"arcanesteampunk/internal/machinist/trial"
	"arcanesteampunk/internal/sim"
)

func TestCopperReturn(t *testing.T) {
	for _, tc := range []struct {
		name      string
		mode      trial.Mode
		full, on  bool
		wantPulse bool
	}{
		{"pair", trial.CatchBoth, true, true, true},
		{"original", trial.CatchBoth, true, false, false},
		{"opening", trial.CatchBoth, false, true, false},
		{"close", trial.PickOne, true, true, false},
	} {
		t.Run(tc.name, func(t *testing.T) {
			r, err := trial.New()
			if err != nil {
				t.Fatal(err)
			}
			g := Game{Trial: r, newCopper: tc.on}
			g.Kit.Full = tc.full
			g.Reset(tc.mode, sim.Command{})
			const biteTick = 12
			const arrival = biteTick + copperFlight
			const end = arrival + copperPulse
			for tick := 1; tick <= end; tick++ {
				g.Step(sim.Command{Skill: tick == 1})
				g.feedback()
				c := g.fx.copperReturn
				if tick == biteTick && tc.wantPulse {
					b := g.Snap.Close
					if b == nil || len(b.Hits) != 2 || g.Kit.Refunded != 1 || g.World.Player.MP != 56 {
						t.Fatal("expected one immediate refund for both targets")
					}
					if c.bite != image.Pt(hud.Pixels(b.X), hud.Pixels(b.Y)) {
						t.Fatal("tooth did not start at the world bite")
					}
				}
				active := tc.wantPulse && tick >= biteTick && tick < end
				pulse := active && tick >= arrival
				if (c.left > 0) != active || (c.pulseCel() > 0) != pulse {
					t.Fatalf("tick %d, unexpected return %+v, pulse cel %d", tick, c, c.pulseCel())
				}
			}
		})
	}
}

func TestCopperArc(t *testing.T) {
	for _, dir := range []int{1, -1} {
		bite := image.Pt(264+dir*110, 264)
		pack := shoulder(264, 272, dir, 1).center
		if copperArc(bite, pack, dir, 0) != bite || copperArc(bite, pack, dir, 2*copperFlight).Y >= pack.Y-26 {
			t.Fatal("return should leave the bite and clear the hat")
		}
		pack = shoulder(264+dir*40, 211, dir, 1).center
		if copperArc(bite, pack, dir, 4*copperFlight) != pack {
			t.Fatal("return missed the moving pack")
		}
	}
}

func TestCopperPulseEndsOnSpend(t *testing.T) {
	r, err := trial.New()
	if err != nil {
		t.Fatal(err)
	}
	g := Game{Trial: r, newCopper: true}
	g.Reset(trial.Copper, sim.Command{})
	for tick := 0; tick < 30; tick++ {
		g.Step(sim.Command{Skill: tick == 0})
		g.feedback()
	}
	if g.fx.copperReturn.pulseCel() == 0 || g.World.Player.MP != 6 {
		t.Fatal("returned MP should be highlighted")
	}
	g.Step(sim.Command{Grenade: true})
	g.feedback()
	if g.fx.copperReturn.pulseCel() != 0 || g.World.Player.MP != 0 {
		t.Fatal("spent MP still highlighted")
	}
}

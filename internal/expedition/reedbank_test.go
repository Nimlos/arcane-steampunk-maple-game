package expedition

import (
	"testing"

	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/view"
)

// Use the upper path to the orchard and the lower path back to the pier.
func TestReedbankHighRoute(t *testing.T) {
	s, err := NewReedbank(mapTuning(t))
	if err != nil {
		t.Fatal(err)
	}
	if s.Vein || s.World.Progress.Level != 0 || s.World.Progress.Skill != sim.NoSkill {
		t.Fatal("expected a fresh trail with the vein hidden")
	}
	shots := playFrom(t, s, true, "reedbank")
	for _, stop := range []struct {
		key, room string
		x, y      int
	}{
		{"entry", "reedbank", 96, 272},
		{"gap", "reedbank", 431, 272},
		{"first-bank", "reedbank", 801, 224},
		{"second-bank", "reedbank", 956, 176},
		{"summit", "reedbank", 1136, 128},
		{"vein", "reedbank", 1216, 128},
		{"fourth-bank", "reedbank", 1391, 176},
		{"last-bank", "reedbank", 1583, 224},
		{"west-turn", "reedbank", 1631, 272},
		{"willow", "reedbank", 2481, 272},
		{"orchard", "orchard", 96, 256},
		{"back-reedbank", "reedbank", 2464, 272},
		{"east-approach", "reedbank", 1964, 272},
		{"footbridge", "reedbank", 1391, 272},
		{"grotto", "reedbank", 1169, 272},
		{"landing", "landing", 544, 256},
	} {
		c := shots[stop.key]
		p := c.Player
		if c.Room != stop.room || !p.Grounded || p.X/sim.Unit != stop.x || p.Y != stop.y*sim.Unit {
			t.Errorf("%s reached %s at (%d,%d), grounded=%t", stop.key, c.Room, p.X/sim.Unit, p.Y/sim.Unit, p.Grounded)
		}
	}
	if !s.Vein || shots["landing"].Visits != 3 {
		t.Error("the discovery should survive the orchard and the return to Glasswater")
	}

	// See the whole final patrol from the last shelf and the orchard side
	// before committing to either jump. The return passes under the ledges.
	for _, key := range []string{"last-bank", "east-approach"} {
		c := shots[key]
		if len(c.Monsters) != 3 {
			t.Fatalf("%s has %d patrols", key, len(c.Monsters))
		}
		m := c.Monsters[2]
		if m.Removed || m.MinX-m.Body.Width/2 < c.Camera*sim.Unit || m.MaxX+m.Body.Width/2 > (c.Camera+view.WorldWidth)*sim.Unit {
			t.Errorf("%s lost sight of the final patrol at camera x%d", key, c.Camera)
		}
	}
	for _, key := range []string{"outbound", "inbound"} {
		c := shots[key]
		if c.Room != "reedbank" || len(c.Monsters) != 3 {
			t.Fatalf("%s missing the last Dewclaw", key)
		}
		l, top, r, _ := c.Monsters[2].Bounds()
		if c.Player.Grounded || c.Player.X < l || c.Player.X >= r || c.Player.Y >= top {
			t.Errorf("%s missed the jump over the last Dewclaw", key)
		}
	}

	for range sim.RestartHoldTicks {
		s.Step(sim.Command{Restart: true})
	}
	if s.Map.ID != "reedbank" || s.World.Player.X != 96*sim.Unit || s.Vein || len(s.Visited) != 1 || s.World.Progress.Skill != sim.NoSkill {
		t.Fatal("restart did not return to a fresh Reedbank")
	}
}

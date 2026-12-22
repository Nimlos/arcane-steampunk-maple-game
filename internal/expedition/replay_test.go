package expedition

import (
	"os"
	"reflect"
	"slices"
	"testing"

	"arcanesteampunk/internal/replay"
	"arcanesteampunk/internal/sim"
)

// Replay the same keys the capture driver sends. Each continuation starts
// with all buttons released, on the previous script's final tick.
type checkpoint struct {
	Room, Origin            string
	Elapsed, Visits, Camera int
	Player                  sim.Player
	Progress                sim.Progress
	Monsters                []sim.Monster
}

func play(t *testing.T, clean bool, scripts ...string) map[string]checkpoint {
	t.Helper()
	return playFrom(t, freshTrip(t), clean, scripts...)
}

func playFrom(t *testing.T, s *Session, clean bool, scripts ...string) map[string]checkpoint {
	t.Helper()
	shots := map[string]checkpoint{}
	for _, name := range scripts {
		script, err := replay.Load(os.DirFS("testdata"), name+".json")
		if err != nil {
			t.Fatal(err)
		}
		marks := map[int]string{}
		for k, n := range script.Snapshots {
			marks[n] = k
		}
		for i, c := range script.Commands {
			if c.RemoveNearest || c.Restart || (clean && (c.Attack || c.Skill)) {
				t.Fatalf("invalid input %s tick %d", name, i+1)
			}
			s.Step(c)
			w := s.World
			if clean && (w.Hits != 0 || w.Player.HP != 100 || w.Progress.XP != 0) {
				t.Fatalf("failed clean route at %s tick %d", name, i+1)
			}
			if key := marks[i+1]; key != "" {
				shots[key] = checkpoint{s.Map.ID, s.Origin, s.Elapsed, len(s.Visited), s.CameraX(), w.Player, w.Progress, slices.Clone(w.Monsters)}
			}
		}
	}
	return shots
}

func TestRoundTrip(t *testing.T) {
	a := play(t, true, "outward", "return")
	if !reflect.DeepEqual(a, play(t, true, "outward", "return")) {
		t.Fatal("round trip diverged")
	}
	for _, p := range []struct {
		key, room string
		x         int
	}{
		{"station", "station", 144}, {"plaza", "plaza", 96}, {"terminal", "terminal", 96},
		{"boarding", "terminal", 576}, {"departure", "cabin", 96}, {"landing", "landing", 176},
		{"reedbank", "reedbank", 96}, {"orchard", "orchard", 96}, {"sluice", "sluice", 96},
		{"lookout", "sluice", 1201}, {"back-orchard", "orchard", 1184}, {"back-reedbank", "reedbank", 2464},
		{"back-pier", "landing", 544}, {"back-cabin", "cabin", 96}, {"back-quay", "terminal", 528},
		{"back-plaza", "plaza", 544}, {"home", "station", 528},
	} {
		got := a[p.key]
		if got.Room != p.room || got.Player.X != p.x*sim.Unit || !got.Player.Grounded {
			t.Errorf("%s reached %s at %d", p.key, got.Room, got.Player.X/sim.Unit)
		}
	}
	if a["home"].Visits != 8 || a["boarding"].Camera != 256 {
		t.Fatal("unexpected visits or camera")
	}
	for key, n := range map[string]int{"departure": 0, "countdown": 180, "windows": 480, "held": 780, "back-cabin": 0, "docked": 780} {
		got := a[key]
		from := "terminal"
		if key == "back-cabin" || key == "docked" {
			from = "landing"
		}
		if got.Room != "cabin" || got.Origin != from || got.Elapsed != n {
			t.Errorf("%s voyage from %s at %d", key, got.Origin, got.Elapsed)
		}
	}
}

func TestHuntAndRecover(t *testing.T) {
	a := play(t, false, "training", "recovery")
	if !reflect.DeepEqual(a, play(t, false, "training", "recovery")) {
		t.Fatal("training diverged")
	}
	for k, xp := range map[string]int{"after-hit": 10, "second": 20, "third": 30} {
		if a[k].Room != "reedbank" || a[k].Progress.XP != xp {
			t.Fatalf("%s XP %d", k, a[k].Progress.XP)
		}
	}
	// The transfer takes one last step on Reedbank. 379 steps on the
	// pier cost no respawn ticks, including the step that returns.
	if a["retreat"].Room != "landing" || a["resumed"].Room != "reedbank" || a["leaving"].Monsters[0].RespawnIn != 145 || a["resumed"].Monsters[0].RespawnIn != 144 {
		t.Fatal("inactive hunt advanced")
	}
	if a["third"].Progress.SkillPoints != 1 || a["third"].Progress.AttributePoints != 5 {
		t.Fatal("wrong level reward")
	}
	if a["risk"].Player.HP != 70 || a["recovery"].Player.HP != 100 || a["recovery"].Room != "plaza" || a["recovery"].Player.X != 320*sim.Unit {
		t.Fatal("expected recovery at the fountain")
	}
	for k, id := range map[string]string{"learned": "reedbank", "retry-quay": "terminal", "retry-cabin": "cabin", "retry-landing": "landing", "retry-hunt": "reedbank"} {
		g := a[k].Progress
		if a[k].Room != id || g.Skill != sim.Sweep || g.Level != 1 || g.XP != 30 || g.SkillPoints != 0 || g.AttributePoints != 5 {
			t.Errorf("%s progress %+v", k, g)
		}
	}
}

func TestFerryRoundTrip(t *testing.T) {
	s, err := NewTerminal(mapTuning(t))
	if err != nil {
		t.Fatal(err)
	}
	shots := playFrom(t, s, true, "ferry")
	for _, p := range []struct {
		key, room  string
		x, elapsed int
	}{
		{"terminal", "terminal", 96, 0}, {"board", "terminal", 576, 0},
		{"saloon", "cabin", 96, 0}, {"countdown", "cabin", 546, 180},
		{"telescope", "cabin", 591, 198}, {"crossing", "cabin", 311, 480},
		{"approach", "cabin", 311, 779}, {"open", "cabin", 311, 780},
		{"landing", "landing", 176, 0}, {"pier", "landing", 336, 0},
		{"inbound", "cabin", 96, 0}, {"midway", "cabin", 48, 480},
		{"held", "cabin", 48, 780}, {"quay", "terminal", 528, 0},
	} {
		c := shots[p.key]
		if c.Room != p.room || c.Elapsed != p.elapsed || c.Player.X/sim.Unit != p.x {
			t.Errorf("%s reached %s at x%d after %d voyage ticks", p.key, c.Room, c.Player.X/sim.Unit, c.Elapsed)
		}
	}
	if shots["board"].Camera != 256 || shots["eye"].Camera != 320 || shots["quay"].Visits != 3 {
		t.Fatal("incomplete terminal pan or missed transfer")
	}
	for range sim.RestartHoldTicks {
		s.Step(sim.Command{Restart: true})
	}
	if s.Map.ID != "terminal" || s.World.Player.X != 96*sim.Unit || s.World.Progress.Skill != sim.NoSkill || len(s.Visited) != 1 {
		t.Fatal("restart did not return to the ticket clock")
	}
}

func TestCityWalk(t *testing.T) {
	shots := play(t, true, "city")
	for _, p := range []struct {
		key, room string
		x         int
	}{
		{"loop", "station", 144}, {"trunk", "station", 352}, {"sunlit", "station", 576},
		{"stairs", "plaza", 96}, {"fountain", "plaza", 224}, {"recovery", "plaza", 320},
		{"lift", "plaza", 528}, {"pennant", "plaza", 592}, {"quay", "terminal", 96},
		{"back-plaza", "plaza", 544}, {"market", "plaza", 48}, {"home", "station", 528},
	} {
		got := shots[p.key]
		dx := got.Player.X - p.x*sim.Unit
		if got.Room != p.room || dx < -sim.Unit || dx > sim.Unit || !got.Player.Grounded {
			t.Errorf("%s reached %s at %d", p.key, got.Room, got.Player.X/sim.Unit)
		}
	}
}

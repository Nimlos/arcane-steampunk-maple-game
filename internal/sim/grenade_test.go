package sim

import "testing"

var grenadeTestTuning = GrenadeTuning{
	Cost: 6, Cooldown: 480, Range: 144, Flight: 18, Fuse: 72,
	Radius: 96, Damage: 15, Recovery: 19, Pull: 8, Hold: 24,
}

func TestGrenadeLobAndEarlyBurst(t *testing.T) {
	w := sweepWorld(t, 204, 300)
	w.Player.X, w.Player.MP = px(360), 6
	w.Player.Facing = -1
	var g Grenade
	cfg := grenadeTestTuning
	if !g.cast(w, cfg, false) || !g.Thrown || g.Armed || g.X != px(216) || g.FromX != px(360) || w.Player.MP != 0 {
		t.Fatalf("bad lob: %+v", g)
	}
	w.Player.X = px(72)
	for i := 1; i < cfg.Flight; i++ {
		g.tick()
		if g.cast(w, cfg, true) || g.Thrown || g.Armed || g.Burst || g.Fuse != 0 || g.X != px(216) {
			t.Fatalf("press in flight at +%d changed the lob: %+v", i, g)
		}
	}
	g.tick()
	if !g.Armed || g.Fuse != 72 || g.Flight != 0 || !g.cast(w, cfg, false) || !g.Burst || g.Thrown {
		t.Fatalf("couldn't collapse at landing: %+v", g)
	}
	if xp := g.resolve(w, cfg); xp != 0 || len(g.Hits) != 2 || g.Cooldown != 462 || w.Player.MP != 0 {
		t.Fatalf("wrong blast: %+v", g)
	}
	g.tick()
	g.resolve(w, cfg)
	if g.Armed || g.Burst || g.Hits != nil || w.Monsters[0].HP != 15 || w.Monsters[1].HP != 15 {
		t.Fatal("late blast or stale cue")
	}
}

func TestGrenadeFuseAndPull(t *testing.T) {
	w := sweepWorld(t, 330, 204)
	w.Player.X, w.Player.MP = px(264), 60
	for i := range w.Monsters {
		w.Monsters[i].Pause = 100
	}
	var g Grenade
	cfg := grenadeTestTuning
	for tick := 30; tick <= 126; tick++ {
		g.tick()
		switch tick {
		case 30:
			if !g.cast(w, cfg, true) || !g.Thrown || !g.Armed || g.Fuse != 72 {
				t.Fatalf("bad drop: %+v", g)
			}
			w.Player.X = px(408)
		case 102:
			if g.cast(w, cfg, true) {
				t.Fatal("tap accepted over the automatic burst")
			}
		}
		w.stepMonsters()
		w.spaceMonsters()
		g.resolve(w, cfg)
		if g.Burst != (tick == 102) || g.X != px(264) || w.Player.MP != 54 {
			t.Fatalf("bad fuse on %d: %+v", tick, g)
		}
		r, l := w.Monsters[0], w.Monsters[1]
		switch {
		case tick < 102:
			if r.Chasing || l.Chasing || r.HP != 30 || l.HP != 30 {
				t.Fatal("open petals hit a target")
			}
		case tick < 109:
			if r.X >= px(330) || r.X <= px(276) || l.X <= px(204) || l.X >= px(252) {
				t.Fatalf("shells did not slide inward on %d", tick)
			}
		case tick <= 125:
			if r.X != px(276) || l.X != px(252) || r.HP != 15 || l.HP != 15 || !r.Chasing || !l.Chasing {
				t.Fatalf("shells failed to settle on %d: %+v %+v", tick, l, r)
			}
		default:
			if r.X <= px(276) || l.X <= px(252) {
				t.Fatal("pursuit did not resume")
			}
		}
	}
}

func TestGrenadeCapAnchorsAndDefeats(t *testing.T) {
	w := sweepWorld(t, 396, 204, 300, 240, 344)
	w.Player.X = px(300)
	fixed := &w.Monsters[4]
	fixed.MinX, fixed.MaxX = fixed.X, fixed.X
	w.Monsters[3].HP = 15
	cfg := grenadeTestTuning
	var g Grenade
	g.cast(w, cfg, true)
	g.tick()
	g.cast(w, cfg, false)
	xp := g.resolve(w, cfg)
	if len(g.Hits) != 4 || g.Hits[3].TargetID != 1 || w.Monsters[1].HP != 30 || w.Monsters[1].Chasing {
		t.Fatalf("wrong four targets: %+v", g.Hits)
	}
	if xp != 10 || w.Kills != 1 || len(w.KilledAll) != 1 || w.KilledAll[0] != 3 || !w.Monsters[3].Removed {
		t.Fatalf("expected one credited defeat, xp=%d kills=%v", xp, w.KilledAll)
	}
	for range cfg.Hold {
		g.tick()
		if g.resolve(w, cfg) != 0 || fixed.X != px(344) || fixed.HP != 15 {
			t.Fatal("repeated credit or moved a fixed target")
		}
	}
}

func TestGrenadeInvalidThrowAndMiss(t *testing.T) {
	w := yardWorld(t)
	var g Grenade
	cfg := grenadeTestTuning
	w.Player.MP = 5
	if g.cast(w, cfg, true) || w.Player.MP != 5 || g.Cooldown != 0 {
		t.Fatal("charged a rejected drop")
	}
	w.Player.X, w.Player.MP = px(680), 12
	if g.cast(w, cfg, false) || w.Player.MP != 12 || g.Cooldown != 0 {
		t.Fatal("lob crossed a gap")
	}
	if !g.cast(w, cfg, true) {
		t.Fatal("expected a valid drop")
	}
	for i := 1; i < 480; i++ {
		g.tick()
		if i >= 72 && g.cast(w, cfg, false) {
			t.Fatalf("cast during cooldown at +%d", i)
		}
		g.resolve(w, cfg)
		if g.Burst != (i == 72) || len(g.Hits) != 0 || w.Player.MP != 6 {
			t.Fatalf("wrong miss at +%d: %+v", i, g)
		}
	}
	g.tick()
	if !g.cast(w, cfg, true) || w.Player.MP != 0 {
		t.Fatal("cooldown did not expire from the first throw")
	}
}

func TestGrenadeWall(t *testing.T) {
	w := sweepWorld(t, 264, 340)
	w.Map.Solid[9*w.Map.W+19] = true // x304–320
	w.Player.X = px(280)
	var g Grenade
	cfg := grenadeTestTuning
	g.cast(w, cfg, true)
	g.tick()
	g.cast(w, cfg, true)
	g.resolve(w, cfg)
	if len(g.Hits) != 1 || w.Monsters[1].Chasing || w.Monsters[1].HP != 30 {
		t.Fatal("grenade reached through a wall")
	}
}

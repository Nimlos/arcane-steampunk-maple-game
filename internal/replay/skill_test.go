package replay

import (
	"fmt"
	"slices"
	"testing"

	"arcanesteampunk/internal/hud"
	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/tuning"
)

// frame is the state of a replayed scenario at one of its snapshots.
type frame struct {
	Progress sim.Progress
	Choice   sim.Choice
	Player   sim.Player
	Phase    sim.AttackPhase
	Ready    bool
	Status   string
	Monsters []sim.Monster
	Kills    int
	Defeats  int
}

// replaySkill replays the scenario name on the shipped map with the shipped
// tuning and returns the state at each snapshot, the world at the end, and
// the tuning. It fails the test if a step spends a skill point other than on
// the tick a skill is learned, or changes a learned skill.
func replaySkill(t *testing.T, name string) (map[string]frame, *sim.World, tuning.Tuning) {
	t.Helper()
	s, err := Load(root, "scenarios/"+name+".json")
	if err != nil {
		t.Fatal(err)
	}
	if s.Card != 78 {
		t.Errorf("%s is for card %d, want 78", name, s.Card)
	}
	tu, err := tuning.Default()
	if err != nil {
		t.Fatal(err)
	}
	m, err := level.Default()
	if err != nil {
		t.Fatal(err)
	}
	w := sim.New(tu, m)
	at := map[int]frame{}
	record := func(tick int) {
		p := w.Player
		p.Swing.Hits = slices.Clone(p.Swing.Hits)
		at[tick] = frame{Progress: w.Progress, Choice: w.Choice, Player: p, Phase: w.AttackPhase(), Ready: w.SkillReady(), Status: hud.SkillStatus(w),
			Monsters: slices.Clone(w.Monsters), Kills: w.Kills, Defeats: w.Defeats}
	}
	record(0)
	for tick, c := range s.Commands {
		if c.RemoveNearest {
			t.Fatalf("tick %d uses the debug removal", tick+1)
		}
		before := w.Progress
		w.Step(c)
		// A restart is a fresh expedition: progress starts over (card 298).
		if g := w.Progress; !w.Restarted && (g.SkillPoints < before.SkillPoints && !(before.Skill == sim.NoSkill && g.Skill != sim.NoSkill && g.SkillPoints == before.SkillPoints-1) ||
			g.AttributePoints < before.AttributePoints || g.Skill != before.Skill && before.Skill != sim.NoSkill) {
			t.Fatalf("tick %d: progress went from %+v to %+v", tick+1, before, g)
		}
		record(tick + 1)
	}
	frames := map[string]frame{}
	for snap, n := range s.Snapshots {
		frames[snap] = at[n]
	}
	return frames, w, tu
}

// snap returns the frame of the snapshot name, failing the test without it.
func snap(t *testing.T, frames map[string]frame, name string) frame {
	t.Helper()
	f, ok := frames[name]
	if !ok {
		t.Fatalf("no snapshot %q", name)
	}
	return f
}

// TestSkillSweepSpringScenario replays scenarios/skill-sweep-spring.json:
// after the yard training, the gamepad opens the choice, moves to the sweep,
// cancels with the point kept, reopens, and learns the sweep with A held,
// which neither jumps nor spends twice. Then the player crosses the pipe to
// the spring and sweeps two of its ordinary monsters with the others out of
// reach: on the impact tick both lose the sweep's
// damage once and chase, and the others stay whole and roaming. A basic hit
// then wounds one further, and the second sweep defeats it, once, and leaves
// the other alive and chasing with its bar's health.
func TestSkillSweepSpringScenario(t *testing.T) {
	frames, _, tu := replaySkill(t, "skill-sweep-spring")
	level1 := sim.Progress{Level: 1, XP: tu.Progression.Level1XP, SkillPoints: sim.Level1SkillPoints, AttributePoints: sim.Level1AttributePoints}
	learned := level1
	learned.SkillPoints--
	learned.Skill = sim.Sweep
	for _, c := range []struct {
		snap     string
		open     bool
		selected sim.Skill
		progress sim.Progress
	}{
		{"level-1-prompt", false, sim.NoSkill, level1},
		{"choice-open", true, sim.HeavyStrike, level1},
		{"sweep-selected", true, sim.Sweep, level1},
		{"cancelled", false, sim.Sweep, level1},
		{"sweep-learned", false, sim.Sweep, learned},
		{"on-pipe", false, sim.Sweep, learned},
	} {
		f := snap(t, frames, c.snap)
		if f.Choice.Open != c.open || f.Choice.Selected != c.selected || f.Progress != c.progress {
			t.Errorf("%s: choice %+v, progress %+v; want open %v on %v with %+v", c.snap, f.Choice, f.Progress, c.open, c.selected, c.progress)
		}
	}
	if f := snap(t, frames, "sweep-learned"); !f.Player.Grounded || f.Player.Swing.Skill != sim.NoSkill {
		t.Errorf("sweep-learned: grounded %v, swing %v; want no jump and no skill swing from A", f.Player.Grounded, f.Player.Swing.Skill)
	}
	dmg := tu.Skills.Sweep.Damage
	full := tu.Monsters.Ordinary.HP
	before, impact := snap(t, frames, "before-sweep"), snap(t, frames, "sweep-impact")
	hits := impact.Player.Swing.Hits
	if impact.Phase != sim.AttackImpact || impact.Player.Swing.Skill != sim.Sweep || len(hits) != 2 {
		t.Fatalf("sweep-impact: phase %v with hits %+v, want two hits on the impact tick", impact.Phase, hits)
	}
	hit := map[int]bool{hits[0].Target: true, hits[1].Target: true}
	spring := 0
	for i, m := range impact.Monsters {
		if m.Marker.Area != "spring" {
			continue
		}
		spring++
		if before.Monsters[i].HP != full || before.Monsters[i].Chasing {
			t.Fatalf("before-sweep: spring monster %d has %d HP, chasing %v", i, before.Monsters[i].HP, before.Monsters[i].Chasing)
		}
		for _, name := range []string{"sweep-impact", "survivors-chase"} {
			m := snap(t, frames, name).Monsters[i]
			if hit[i] && (m.HP != full-dmg || !m.Chasing) || !hit[i] && (m.HP != full || m.Chasing) {
				t.Errorf("%s: monster %d (hit %v) has %d HP, chasing %v", name, i, hit[i], m.HP, m.Chasing)
			}
		}
	}
	if spring < 3 {
		t.Fatalf("the spring has %d monsters, want a third outside reach", spring)
	}
	// A roaming monster outside reach kept walking.
	chase := snap(t, frames, "survivors-chase")
	moved := false
	for i, m := range chase.Monsters {
		if m.Marker.Area == "spring" && !hit[i] && m.X != before.Monsters[i].X {
			moved = true
		}
	}
	if !moved {
		t.Error("no untouched spring monster roamed")
	}

	// The basic hit, then the second sweep: one lethal, one survivor.
	if f := snap(t, frames, "basic-impact"); f.Player.Swing.Skill != sim.NoSkill || !f.Player.Swing.Hit || !hit[f.Player.Swing.Target] {
		t.Errorf("basic-impact: swing %+v, want a basic hit on a survivor", f.Player.Swing)
	}
	if f := snap(t, frames, "sweep-ready"); !f.Ready {
		t.Error("sweep-ready: the sweep isn't ready")
	}
	second := snap(t, frames, "second-sweep-impact")
	h2 := second.Player.Swing.Hits
	if second.Phase != sim.AttackImpact || second.Player.Swing.Skill != sim.Sweep || len(h2) != 2 || h2[0].Killed == h2[1].Killed {
		t.Fatalf("second-sweep-impact: hits %+v, want one lethal and one survivor", h2)
	}
	kills := snap(t, frames, "second-sweep-wind-up").Kills
	// Repeated Sweeps drain MP until the recovered swing can't pay, then one
	// regrown MP makes the skill ready without a press.
	cost := tu.Skills.Sweep.MPCost
	if f := snap(t, frames, "need-mp"); f.Ready || f.Player.Swing.Active || f.Player.MP != cost-1 || f.Status != fmt.Sprintf("NEED %d MP", cost) {
		t.Errorf("need-mp: MP %d, swinging %v, status %q; want a recovered swing one MP short", f.Player.MP, f.Player.Swing.Active, f.Status)
	}
	if f := snap(t, frames, "mp-recovered"); !f.Ready || f.Player.MP != cost || f.Status != hud.ReadyStatus {
		t.Errorf("mp-recovered: MP %d, status %q; want exactly the cost and %s", f.Player.MP, f.Status, hud.ReadyStatus)
	}
	after := snap(t, frames, "after-second-sweep")
	if second.Kills != kills+1 || after.Kills != kills+1 {
		t.Errorf("the second sweep's defeat counted %d times by its impact and %d afterwards, want once", second.Kills-kills, after.Kills-kills)
	}
	for _, h := range h2 {
		m := after.Monsters[h.Target]
		if !hit[h.Target] {
			t.Errorf("the second sweep hit monster %d, which the first didn't", h.Target)
		}
		switch {
		case h.Killed && !m.Removed:
			t.Errorf("monster %d was defeated but is present", h.Target)
		case !h.Killed && (m.Removed || !m.Chasing || m.HP != h.HP || m.HP <= 0):
			t.Errorf("survivor %d: removed %v, chasing %v, %d HP; want present and chasing with %d", h.Target, m.Removed, m.Chasing, m.HP, h.HP)
		}
	}
	for i, m := range after.Monsters {
		if m.Marker.Area == "spring" && !hit[i] && (m.HP != full || m.Chasing) {
			t.Errorf("after-second-sweep: untouched monster %d has %d HP, chasing %v", i, m.HP, m.Chasing)
		}
	}
	if after.Defeats != 0 {
		t.Errorf("the player was defeated %d times", after.Defeats)
	}
}

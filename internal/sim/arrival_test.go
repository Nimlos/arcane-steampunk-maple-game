package sim

import (
	"testing"

	"arcanesteampunk/internal/level"
)

func TestArrivalCarriesTravellerAndLeavesMonsters(t *testing.T) {
	from, to := arena(t), shelfWorld(t)
	from.Progress = level1(from)
	if err := from.Learn(Sweep); err != nil {
		t.Fatal(err)
	}
	if err := from.Bind(Sweep, 4); err != nil {
		t.Fatal(err)
	}
	from.Player.HP, from.Player.Protected = 60, 12
	from.Player.MP, from.Player.ManaTicks = 8, 3
	from.Player.Knockback, from.Player.VY, from.Player.Swing.Active = 3, 10, true
	i := addMonster(t, from, level.KindOrdinary, px(448))
	from.Monsters[i].Chasing = true
	j := addMonster(t, to, level.KindOrdinary, px(448))
	to.Monsters[j].HP = 10
	k := addMonster(t, to, level.KindOrdinary, px(512))
	to.RemoveMonster(k)
	timer := to.Monsters[k].RespawnIn
	to.Choice.Open, to.Restarted, to.LeveledUp = true, true, true
	to.HitBy, to.Killed, to.KilledAll, to.Earned = j, k, []int{k}, 10

	to.Arrive(from, 288, 112, Command{})
	p := to.Player
	if p.X != px(288) || p.Y != px(112) || !p.Grounded || p.VY != 0 || p.Knockback != 0 || p.Swing.Active {
		t.Fatalf("bad arrival body: %+v", p)
	}
	if p.HP != 60 || p.Protected != 12 || p.MP != 8 || p.ManaTicks != 3 || to.Progress != from.Progress {
		t.Errorf("lost progress: %+v, player %+v", to.Progress, p)
	}
	if to.Choice.Open || to.Restarted || to.LeveledUp || to.HitBy != -1 || to.Killed != -1 || len(to.KilledAll) != 0 || to.Earned != 0 {
		t.Error("arrival replayed an old event")
	}
	if from.Monsters[i].Chasing || to.Monsters[j].HP != 10 || !to.Monsters[k].Removed || to.Monsters[k].RespawnIn != timer {
		t.Error("pursuit continued or local monsters changed during transfer")
	}
}

func TestArrivalRequiresFreshActions(t *testing.T) {
	from, to := arena(t), arena(t)
	from.Progress = level1(from)
	if err := from.Learn(Sweep); err != nil {
		t.Fatal(err)
	}
	held := Command{Attack: true, Skill: true, Jump: true}
	to.Arrive(from, 320, 160, held)
	to.Step(held)
	if !to.Player.Grounded || to.Player.Swing.Active {
		t.Error("a held action triggered on arrival")
	}
	to.Step(Command{})
	to.Step(held)
	if to.Player.Grounded || !to.Player.Swing.Active || to.Player.Swing.Skill != Sweep {
		t.Error("fresh actions failed to trigger")
	}
}

func TestRestartAcrossArrival(t *testing.T) {
	from, to := arena(t), arena(t)
	held := Command{Restart: true}
	for range RestartHoldTicks - 1 {
		from.Step(held)
	}
	to.Arrive(from, 320, 160, held)
	to.Step(held)
	if !to.Restarted {
		t.Fatal("restart hold was lost")
	}
	station := arena(t)
	station.Arrive(to, 144, 160, held)
	for range RestartHoldTicks {
		station.Step(held)
		if station.Restarted || station.RestartHeld != 0 {
			t.Fatal("repeated restart without release")
		}
	}
}

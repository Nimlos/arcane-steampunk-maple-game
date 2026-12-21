package sim

import (
	"fmt"

	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/tuning"
)

// Direction is which way damage goes in a duel.
type Direction int

const (
	// PlayerToMonster is the level-0 player's basic attack hurting a monster.
	PlayerToMonster Direction = iota
	// MonsterToPlayer is a monster's touch hurting the player.
	MonsterToPlayer
)

// Directions lists both directions, in the order CheckCombat checks them.
var Directions = []Direction{PlayerToMonster, MonsterToPlayer}

func (d Direction) String() string {
	if d == MonsterToPlayer {
		return "monster to player"
	}
	return "player to monster"
}

// CombatCause is why a duel failed.
type CombatCause int

const (
	// NoMonster means the map has no monster of the kind.
	NoMonster CombatCause = iota
	// NoRoom means the player has nowhere to stand on a monster's ground
	// beside it, within the attack's reach, with no terrain between them.
	NoRoom
	// NoDamage means the duel ran but the damage never happened.
	NoDamage
)

// DuelTicks bounds each duel: 2 seconds of game time.
const DuelTicks = 2 * TicksPerSecond

// CombatError reports a kind and direction of damage that failed COMBAT-001.
type CombatError struct {
	// Kind is the monster kind, one of level.MonsterKinds.
	Kind      string
	Direction Direction
	Cause     CombatCause
	// Marker is the first monster of the kind that the check tried, the one
	// Reason is about. It is the zero value when Cause is NoMonster.
	Marker level.Monster
	// Tried counts the monsters of the kind the check tried. All failed.
	Tried int
	// Tick is the duel's tick the failure was found on; 0 means the duel
	// never started.
	Tick int
	// Reason says what went wrong.
	Reason string
}

func (e *CombatError) Error() string {
	return fmt.Sprintf("%s monster, %s, tick %d: %s", e.Kind, e.Direction, e.Tick, e.Reason)
}

// CheckCombat is COMBAT-001: with the tuning t on the map m, the level-0
// player's basic attack damages a monster of each kind, and a monster of each
// kind damages the player by touch. Each duel runs in a fresh world, New(t,
// m), with the game's own Step. For each kind and direction it tries the
// map's monsters of that kind in the map's order, and the player on either
// side of each, until one duel passes. It returns a *CombatError for every
// kind and direction where none passed, in the order of level.MonsterKinds
// and Directions, or nil.
func CheckCombat(t tuning.Tuning, m *level.Map) []*CombatError {
	var errs []*CombatError
	for _, kind := range level.MonsterKinds {
		for _, dir := range Directions {
			if err := checkDuels(t, m, kind, dir); err != nil {
				errs = append(errs, err)
			}
		}
	}
	return errs
}

// checkDuels tries every monster of kind in m until one duel in direction
// dir passes, and returns the first monster's failure when none does.
func checkDuels(t tuning.Tuning, m *level.Map, kind string, dir Direction) *CombatError {
	var first *CombatError
	tried := 0
	for i, mk := range m.Monsters {
		if mk.Kind != kind {
			continue
		}
		tried++
		err := duelMonster(t, m, i, dir)
		if err == nil {
			return nil
		}
		if first == nil {
			first = err
		}
	}
	if first == nil {
		return &CombatError{Kind: kind, Direction: dir, Cause: NoMonster,
			Reason: fmt.Sprintf("the map has no %s monster", kind)}
	}
	first.Tried = tried
	return first
}

// duelMonster runs the duel with the monster at index i of m in direction
// dir, in a fresh world, New(t, m), with the player standing left of it
// facing right, then in another right of it facing left. It returns nil when
// either side passes, or the failure of the first side the player could stand
// on.
func duelMonster(t tuning.Tuning, m *level.Map, i int, dir Direction) *CombatError {
	mk := m.Monsters[i]
	fail := func(tick int, cause CombatCause, format string, args ...any) *CombatError {
		return &CombatError{Kind: mk.Kind, Direction: dir, Cause: cause, Marker: mk, Tick: tick,
			Reason: fmt.Sprintf(format, args...)}
	}
	var first *CombatError
	for _, face := range []int{1, -1} {
		w := New(t, m)
		if !w.standBeside(i, face) {
			continue
		}
		var err *CombatError
		if dir == PlayerToMonster {
			err = w.duelAttack(i, fail)
		} else {
			err = w.duelTouch(i, face, fail)
		}
		if err == nil {
			return nil
		}
		if first == nil {
			first = err
		}
	}
	if first == nil {
		first = fail(0, NoRoom, "the player has nowhere to stand on the %s monster's ground beside it, "+
			"within the attack's reach, with no terrain between them", mk.Kind)
	}
	return first
}

// standBeside sets up a duel with the monster at index i: it takes every
// other monster off the map for the duel, holds the monster still as at the
// end of its patrol, and stands the player on the monster's ground beside it,
// facing it in the direction face, with a gap of half the attack's reach
// between their bodies. It reports whether the player stands there on solid
// ground, clear of terrain, with no terrain between them and the monster.
func (w *World) standBeside(i, face int) bool {
	for j := range w.Monsters {
		if j != i {
			w.RemoveMonster(j)
			w.Monsters[j].RespawnIn = DuelTicks + 1
		}
	}
	m := &w.Monsters[i]
	m.Pause = DuelTicks + 1
	gap := max(w.Attack.Reach/2, 1)
	x := m.X - face*(m.Body.Width/2+w.Body.Width/2+gap)
	w.Player = Player{X: x, Y: m.Y, HP: w.Body.MaxHP, MP: w.Player.MP, ManaTicks: w.Player.ManaTicks, Facing: face}
	w.Player.Grounded = w.supported()
	return w.Player.Grounded && !w.Stuck() && !w.hidden(face, m)
}

// duelAttack swings once at the monster at index i and passes when the
// swing's impact hits it and takes health from it.
func (w *World) duelAttack(i int, fail func(int, CombatCause, string, ...any) *CombatError) *CombatError {
	m := &w.Monsters[i]
	kind, hp := m.Kind(), m.HP
	for tick := 1; tick <= DuelTicks; tick++ {
		w.Step(Command{Attack: tick == 1})
		s := w.Player.Swing
		if !s.Resolved {
			continue
		}
		switch {
		case !s.Hit:
			return fail(tick, NoDamage, "the level-0 basic attack's swing missed the %s monster on its impact tick", kind)
		case s.Target != i:
			return fail(tick, NoDamage, "the level-0 basic attack's swing hit monster %d instead of the %s monster", s.TargetID, kind)
		case m.HP >= hp:
			return fail(tick, NoDamage, "the level-0 basic attack hit the %s monster but took none of its %d health", kind, hp)
		}
		return nil
	}
	return fail(DuelTicks, NoDamage, "the level-0 basic attack's swing never reached its impact tick within %d ticks", DuelTicks)
}

// duelTouch walks the player into the monster at index i, in the direction
// face, and passes when its touch takes health from the player, or defeats
// them.
func (w *World) duelTouch(i, face int, fail func(int, CombatCause, string, ...any) *CombatError) *CombatError {
	kind := w.Monsters[i].Kind()
	for tick := 1; tick <= DuelTicks; tick++ {
		hp, defeats := w.Player.HP, w.Defeats
		w.Step(Command{Move: face})
		if w.HitBy < 0 {
			continue
		}
		switch {
		case w.HitBy != i:
			return fail(tick, NoDamage, "monster %d hit the player instead of the %s monster", w.Monsters[w.HitBy].Marker.ID, kind)
		case w.Player.HP >= hp && w.Defeats == defeats:
			return fail(tick, NoDamage, "the %s monster's touch hit the player but took none of their %d health", kind, hp)
		}
		return nil
	}
	return fail(DuelTicks, NoDamage, "the player walked into the %s monster for %d ticks and its touch never hit them", kind, DuelTicks)
}

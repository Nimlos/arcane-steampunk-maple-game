// Package sim is the game simulation. It runs in ticks and depends only on its
// commands, so the same commands always give the same state.
package sim

import (
	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/tuning"
)

// TicksPerSecond is how many times a second the game steps the simulation.
const TicksPerSecond = 60

// Unit is one pixel in the simulation's fixed-point lengths. Integers keep the
// simulation identical on every machine.
const Unit = 256

// Body is the player's size and movement in simulation units, made from the
// tuning data. A tuning speed in sub-pixels is already in units.
type Body struct {
	Width, Height int
	// WalkSpeed is how far the player walks in one tick.
	WalkSpeed int
	// JumpSpeed is the player's upward speed when a jump starts.
	JumpSpeed int
	// Gravity is the downward speed an airborne player gains each tick.
	Gravity int
	// MaxHP is the player's full health in hit points.
	MaxHP int
	// Protection is how many ticks a contact hit protects the player from
	// every monster's touch.
	Protection int
	// KnockbackSpeed is how far a contact hit shoves the player sideways on
	// each tick of the shove, and KnockbackTicks how many ticks it lasts.
	KnockbackSpeed, KnockbackTicks int
	// MaxMP is the player's full mana, and MPRecoveryTicks how many ticks
	// recover 1 MP.
	MaxMP, MPRecoveryTicks int
}

// NewBody converts the player's tuning to simulation units.
func NewBody(p tuning.Player) Body {
	return Body{
		Width:     p.WidthPx * Unit,
		Height:    p.HeightPx * Unit,
		WalkSpeed: p.WalkSpeed,
		JumpSpeed: p.JumpSpeed,
		Gravity:   p.Gravity,

		MaxHP:          p.MaxHP,
		Protection:     p.ProtectionTicks,
		KnockbackSpeed: p.KnockbackSpeed,
		KnockbackTicks: p.KnockbackTicks,

		MaxMP:           p.MaxMP,
		MPRecoveryTicks: p.MPRecoveryTicks,
	}
}

// Command is the player's input for one tick.
type Command struct {
	// Move is the walking direction: negative is left, positive is right.
	Move int
	// Up is held while requesting travel. The expedition checks its
	// rising edge and the active exit, outside the single-map simulation.
	Up bool
	// Jump reports whether the jump button is down. A jump starts on the tick
	// it goes down, so holding it changes nothing.
	Jump bool
	// Attack reports whether the attack button is down. A swing starts on any
	// tick it is down while no swing is under way, so a tap swings once and
	// holding it swings again on the first tick the next swing is ready. A
	// button held while the skill choice opens or closes swings only after
	// it is let go and pressed again.
	Attack bool
	// Skill reports whether the skill button is down. The learned skill
	// starts on the tick the button goes down, when no swing is under way
	// and the player has the MP for it, so each press uses it once at most.
	// A press that comes too early, or too poor, does nothing and spends no
	// MP, even if held. When the skill and the attack start on the same
	// tick, the skill wins.
	Skill bool
	// Guard is the right shoulder in the Machinist trial.
	Guard bool
	// Device controls are read only by the Machinist trial.
	Wheel, Grenade, Assembly, Drop, CancelAssembly bool
	// ZL and ZR report whether the controller's modifier buttons are down,
	// and Face the one chord face button that is down with them, if any.
	// Together they name a chord slot, as ChordSlot says. A chord uses the
	// bound skill on the tick Face goes down while the same modifiers were
	// already down on the tick before and no face was down; the controller
	// layer keeps the face button's ordinary actions off while a modifier
	// is held.
	ZL, ZR bool
	Face   Face
	// Menu reports whether the menu button is down. Going down, it opens the
	// skill choice when the player can choose, as World.CanChoose says.
	Menu bool
	// Confirm and Cancel report whether the choice's confirm and cancel
	// buttons are down. While the choice is open, confirm going down learns
	// the selected skill and cancel going down closes the choice. Move going
	// left or right selects the option on that side. They do nothing while
	// the choice is closed, except through Jump, Attack, and Move.
	Confirm, Cancel bool
	// RemoveNearest removes the present monster nearest the player after the
	// monsters move, as RemoveMonster does. It is a debug key: the removal
	// never counts as a defeat. It acts on every tick it is set.
	RemoveNearest bool
	// Restart reports whether the restart button is down. Held for
	// RestartHoldTicks ticks in a row, it restarts the expedition, before
	// anything else on that tick, and must go up before it counts again.
	Restart bool
}

// Player is the state of the player's body.
type Player struct {
	// X is the center of the player, and Y is the bottom of their feet.
	X, Y int
	// VY is the vertical speed. Negative is up.
	VY int
	// Grounded reports whether the player stands on terrain or a one-way top.
	Grounded bool
	// HP is the player's health in hit points, from Body.MaxHP down. It
	// never reaches 0: a hit that would take the last of it defeats the
	// player instead, as Defeats says.
	HP int
	// MP is the player's mana, from 0 to Body.MaxMP. A respawn keeps it.
	MP int
	// ManaTicks counts the ticks toward the next MP, below
	// Body.MPRecoveryTicks, and stays 0 while MP is full. A respawn keeps it.
	ManaTicks int
	// Protected counts the ticks the player is still protected from contact
	// hits. A hit sets it to Body.Protection; each Step first counts it down,
	// and the player can be hit again on the Step that brings it to 0.
	Protected int
	// Knockback counts the ticks the player is still being shoved, and
	// KnockbackDir is the shove's direction: -1 is left, 1 is right.
	Knockback, KnockbackDir int
	// Facing is the direction of the player's last horizontal input: -1 is
	// left, 1 is right. A new player faces right.
	Facing int
	// Swing is the player's melee swing. A respawn clears it.
	Swing Swing
}

// World is the whole simulation state.
type World struct {
	hitSequence uint64
	Player      Player
	// Body is the player's size and movement, from the tuning data.
	Body Body
	// Map is the expedition's terrain and placements. Step never changes it.
	Map *level.Map
	// Respawns counts the times the player fell off the map and started again.
	Respawns int
	// Monsters are the map's monsters, one per marker in the map's order.
	Monsters []Monster
	// Hits counts the contact hits the player has taken.
	Hits int
	// HitBy is the index in Monsters of the monster that hit the player on
	// the last Step, or -1 when none did.
	HitBy int
	// Defeats counts the times a contact hit took the last of the player's
	// health and sent them back to the spawn with full health.
	Defeats int
	// Attack is the player's melee attack, from the tuning data.
	Attack AttackBody
	// Kills counts the monsters the player's attacks defeated. A debug
	// removal never counts.
	Kills int
	// Killed is the index in Monsters of the monster an attack defeated on
	// the last Step, or -1 when none was. Each defeat shows on one Step only.
	Killed int
	// Progress is the player's XP, level, and unspent points. Only defeats by
	// the player's attacks change it, and the player's respawns keep it.
	Progress Progress
	// Build is the committed attributes and the worn gear this world fights
	// with. A fresh world starts with the zero Build.
	Build Build
	// Progression is how the player levels up, from the tuning data.
	Progression ProgressBody
	// Earned is the XP the last Step added to Progress, after the cap at the
	// level-1 threshold, and LeveledUp reports whether that Step reached
	// level 1. Each shows on one Step only.
	Earned    int
	LeveledUp bool
	// KilledAll lists the index in Monsters of every monster an attack
	// defeated on the last Step, closest first; Killed is its first. A sweep
	// can defeat several on one tick.
	KilledAll []int
	// Skills are the job skills' swings and MP costs, from the tuning data.
	Skills SkillBodies
	// Choice is the level-1 skill choice. While it is open, the world doesn't
	// tick.
	Choice Choice

	// RestartHeld counts the consecutive ticks the restart button has been
	// down toward a restart. Restarted reports that the last Step restarted
	// the expedition; it shows on one Step only.
	RestartHeld int
	Restarted   bool
	// SpringReached reports whether the player has stood in the spring on
	// this expedition, as StandsIn says. SpringCue counts the ticks the
	// arrival's cue still shows: it starts at SpringCueTicks on the first
	// arrival only, and the world keeps moving while it shows.
	SpringReached bool
	SpringCue     int

	// tuning is the tuning New built the world with. A restart builds the
	// fresh expedition from it.
	tuning tuning.Tuning
	// restartLatched reports that the restart button has stayed down since
	// the restart: it must go up before it counts again.
	restartLatched bool
	// prev is the command of the last Step, to tell a fresh press from a
	// held button.
	prev Command
	// attackHeld reports that the attack button was down while the choice
	// was open, and stays down: it can't swing until it goes up.
	attackHeld bool
}

// New starts a fresh expedition: a world tuned by t on the map m, with the
// player standing at the map's spawn at level 0 with no XP and no points, and
// a monster at each of the map's monster markers. It has learned no skill. A
// respawn during the expedition is not a fresh start: it keeps the player's
// Progress, their learned skill included.
func New(t tuning.Tuning, m *level.Map) *World {
	w := &World{Body: NewBody(t.Player), Attack: NewAttackBody(t.Attack), Map: m, HitBy: -1, Killed: -1,
		Progression: NewProgressBody(t.Progression), Skills: NewSkillBodies(t.Skills), tuning: t}
	w.Player.HP, w.Player.MP = w.Body.MaxHP, w.Body.MaxMP
	w.spawn()
	w.Monsters = w.newMonsters(t.Monsters)
	return w
}

// SpawnPoint is the map's spawn in units.
func (w *World) SpawnPoint() (x, y int) {
	return w.Map.Spawn.X * Unit, w.Map.Spawn.Y * Unit
}

// spawn puts the player at the spawn, standing still, facing right, with no
// shove and no swing. They keep their health, mana and its recovery count,
// and protection. Every monster that chased them roams again.
func (w *World) spawn() {
	w.place(w.SpawnPoint())
}

func (w *World) place(x, y int) {
	p := w.Player
	w.Player = Player{X: x, Y: y, HP: p.HP, MP: p.MP, ManaTicks: p.ManaTicks, Protected: p.Protected, Facing: 1}
	w.Player.Grounded = w.supported()
	w.stopPursuit()
}

func (w *World) stopPursuit() {
	for i := range w.Monsters {
		w.Monsters[i].Chasing = false
	}
}

// Arrive moves the traveller from another map to the given feet position
// in pixels. Leave each map's monsters and timers in place. The caller
// passes held controls before suppressing actions in a safe area.
func (w *World) Arrive(from *World, x, y int, held Command) {
	from.stopPursuit()
	w.Player = from.Player
	w.place(x*Unit, y*Unit)
	w.Progress, w.Build = from.Progress, from.Build
	w.clampHP()
	w.RestartHeld, w.restartLatched = from.RestartHeld, from.restartLatched
	w.prev, w.attackHeld = held, held.Attack
	w.Choice = Choice{}
	w.HitBy, w.Killed, w.KilledAll = -1, -1, nil
	w.Earned, w.LeveledUp, w.Restarted = 0, false, false
}

// HP returns the player's current and maximum health in hit points.
func (w *World) HP() (current, maximum int) {
	return w.Player.HP, w.MaxHP()
}

// MP returns the player's current and maximum mana.
func (w *World) MP() (current, maximum int) {
	return w.Player.MP, w.Body.MaxMP
}

// recoverMana counts one tick toward the next MP, up to the maximum.
func (w *World) recoverMana() {
	p := &w.Player
	if p.MP >= w.Body.MaxMP {
		p.ManaTicks = 0
		return
	}
	p.ManaTicks++
	if p.ManaTicks >= w.Body.MPRecoveryTicks {
		p.MP++
		p.ManaTicks = 0
	}
}

// Step runs one tick. A restart comes first: when c completes the restart
// button's hold, the world becomes a fresh expedition and the tick ends. While the skill choice is open, or on the tick it
// opens, the tick goes to the choice and nothing else moves. Otherwise the
// player's mana recovers, their protection, and swing count
// down and the swing
// takes c's skill and attack input, the player moves, then the monsters,
// which respawn when their time is up, then a monster is removed if c asks
// for it. Monsters separate before hit detection. Defeats earn
// their kinds' XP and may reach level 1, and last a surviving monster
// touching the player can hit them unless staggered. The spring's cue counts down, or
// starts when the player first stands in the spring.
func (w *World) Step(c Command) {
	w.step(c, combatStep{skill: w.Progress.Skill, resolve: w.resolveSwing, contact: w.contact})
}

// Every loadout shares movement, spacing, XP and contact order. A kit
// can claim the input before a basic swing, even on an otherwise idle tick.
type combatStep struct {
	skill   Skill
	prepare func(*World, Command) bool
	resolve func() int
	contact func()
}

func (w *World) step(c Command, combat combatStep) {
	w.Killed, w.KilledAll, w.Earned, w.LeveledUp, w.Restarted = -1, nil, 0, false, false
	defer func() { w.prev = c }()
	if w.stepRestart(c) {
		return
	}
	if w.stepChoice(c) {
		w.HitBy = -1
		return
	}
	if !c.Attack {
		w.attackHeld = false
	}
	attack := c.Attack && !w.attackHeld
	skill := combat.skill
	if !(c.Skill && !w.prev.Skill || w.SkillChordPressed(c)) {
		skill = NoSkill
	}
	if w.Player.Protected > 0 {
		w.Player.Protected--
	}
	w.recoverMana()
	if combat.prepare != nil {
		attack = combat.prepare(w, c) && attack
	}
	w.stepSwing(c.Move, attack, skill)
	w.stepPlayer(c)
	w.stepMonsters()
	if c.RemoveNearest {
		if i, ok := w.NearestMonster(); ok {
			w.RemoveMonster(i)
		}
	}
	w.spaceMonsters()
	w.earn(combat.resolve())
	combat.contact()
	w.stepSpring()
}

func (w *World) stepPlayer(c Command) {
	jumpPressed := c.Jump && !w.prev.Jump

	p, b := &w.Player, w.Body
	dx := 0
	switch {
	case c.Move < 0:
		dx = -b.WalkSpeed
	case c.Move > 0:
		dx = b.WalkSpeed
	}
	if p.Knockback > 0 {
		// The shove adds to the walk, so the player can steer against it.
		dx += p.KnockbackDir * b.KnockbackSpeed
		p.Knockback--
	}
	if dx != 0 {
		w.moveX(dx)
	}

	if p.Grounded && !w.supported() {
		// Walked off an edge.
		p.Grounded = false
	}
	if jumpPressed && p.Grounded {
		p.VY = -b.JumpSpeed
		p.Grounded = false
	}
	if p.Grounded {
		return
	}
	hit := w.moveY(p.VY)
	if !hit && p.VY >= 0 && w.supported() {
		// Came down exactly onto terrain.
		p.Grounded, hit = true, true
	}
	if hit {
		p.VY = 0
	} else {
		p.VY += b.Gravity
	}
	if p.Y-b.Height >= w.Map.PixelH()*Unit {
		// Fell off the bottom of the map.
		w.Respawns++
		w.spawn()
	}
}

// maxStep is the longest distance the player moves in one collision check. It
// is under a tile, so the player never passes through one.
func (w *World) maxStep() int { return w.tile() / 2 }

func (w *World) tile() int { return w.Map.TileSize * Unit }

// moveX moves the player dx units sideways, stopping at solid terrain or the
// map's edge.
func (w *World) moveX(dx int) {
	p, b, t := &w.Player, w.Body, w.tile()
	for dx != 0 {
		d := clamp(dx, w.maxStep())
		dx -= d
		p.X += d
		top, bottom := w.rows()
		if d > 0 {
			col := floorDiv(p.X+b.Width/2-1, t)
			if w.solidColumn(col, top, bottom) {
				p.X = col*t - b.Width/2
				return
			}
		} else {
			col := floorDiv(p.X-b.Width/2, t)
			if w.solidColumn(col, top, bottom) {
				p.X = (col+1)*t + b.Width/2
				return
			}
		}
	}
}

// moveY stops at solid terrain in either direction and at one-way tops
// crossed on descent. A landing grounds the player.
func (w *World) moveY(dy int) bool {
	p, b, t := &w.Player, w.Body, w.tile()
	for dy != 0 {
		d := clamp(dy, w.maxStep())
		dy -= d
		p.Y += d
		left, right := w.cols()
		if d > 0 {
			// A substep spans less than a tile. The only possible top
			// is in the row the feet reach, and only from at or above it.
			row := floorDiv(p.Y, t)
			if w.rowBlocks(row, left, right, p.Y-d <= row*t) {
				p.Y = row * t
				p.Grounded = true
				return true
			}
		} else {
			row := floorDiv(p.Y-b.Height, t)
			if w.rowBlocks(row, left, right, false) {
				p.Y = (row+1)*t + b.Height
				return true
			}
		}
	}
	return false
}

// Stuck reports whether the player's body overlaps solid terrain or a side
// wall of the map, where it can't move out.
func (w *World) Stuck() bool {
	_, _, ok := w.Overlap()
	return ok
}

// Overlap returns the first tile, row by row from the top and left to right,
// that the player's body overlaps and that blocks it: a solid tile, or a
// column outside the map, which is its side wall. ok is false when the body
// is clear. It uses the same tiles and bounds as the collisions in Step. A
// body past a side reports the wall's column next to the map, -1 or Map.W.
func (w *World) Overlap() (tx, ty int, ok bool) {
	top, bottom := w.rows()
	left, right := w.cols()
	// Every column outside the map is wall, so the ones next to it stand
	// for the rest.
	left = max(-1, min(left, w.Map.W))
	right = max(-1, min(right, w.Map.W))
	for ty := top; ty <= bottom; ty++ {
		for tx := left; tx <= right; tx++ {
			if w.solid(tx, ty) {
				return tx, ty, true
			}
		}
	}
	return 0, 0, false
}

// Bounds returns the player's body as a rectangle in units: the left and top
// edges, and the right and bottom edges just past the body. These are the
// edges the collisions use.
func (w *World) Bounds() (left, top, right, bottom int) {
	p, b := w.Player, w.Body
	return p.X - b.Width/2, p.Y - b.Height, p.X + b.Width/2, p.Y
}

// supported reports whether a surface is right under the player's feet.
func (w *World) supported() bool {
	left, right := w.cols()
	return w.Player.Y%w.tile() == 0 && w.rowBlocks(w.Player.Y/w.tile(), left, right, true)
}

// cols returns the first and last tile columns the player's body covers.
func (w *World) cols() (left, right int) {
	p, b, t := w.Player, w.Body, w.tile()
	return floorDiv(p.X-b.Width/2, t), floorDiv(p.X+b.Width/2-1, t)
}

// rows returns the first and last tile rows the player's body covers.
func (w *World) rows() (top, bottom int) {
	p, b, t := w.Player, w.Body, w.tile()
	return floorDiv(p.Y-b.Height, t), floorDiv(p.Y-1, t)
}

// solid reports whether the tile at (tx, ty) blocks the player. The map's
// sides are walls; above and below it is open air.
func (w *World) solid(tx, ty int) bool {
	if tx < 0 || tx >= w.Map.W {
		return true
	}
	return w.Map.SolidAt(tx, ty)
}

func (w *World) solidColumn(col, top, bottom int) bool {
	for ty := top; ty <= bottom; ty++ {
		if w.solid(col, ty) {
			return true
		}
	}
	return false
}

func (w *World) rowBlocks(row, left, right int, includeTops bool) bool {
	for tx := left; tx <= right; tx++ {
		if w.solid(tx, row) || includeTops && w.Map.TopAt(tx, row) {
			return true
		}
	}
	return false
}

func clamp(v, limit int) int {
	return max(-limit, min(v, limit))
}

// floorDiv divides a by b > 0, rounding toward minus infinity.
func floorDiv(a, b int) int {
	q := a / b
	if a%b != 0 && a < 0 {
		q--
	}
	return q
}

package tuning

import (
	"errors"
	"io/fs"
	"os"
	"path/filepath"
	"strings"
	"testing"
	"testing/fstest"
)

// attack is a valid "attack" key for the inline tuning files, with the values
// 22 to 26.
const attack = `"attack": {"reach_px": 22, "impact_ticks": 23, "hit_recovery_ticks": 25, "miss_recovery_ticks": 24, "damage": 26}`

// skills is a valid "skills" key for the inline tuning files, with the values
// 34 to 46.
const skills = `"skills": {
	"heavy_strike": {"reach_px": 34, "impact_ticks": 35, "hit_recovery_ticks": 37, "miss_recovery_ticks": 36, "damage": 38, "cooldown_ticks": 39, "mp_cost": 45},
	"sweep": {"reach_px": 40, "impact_ticks": 41, "hit_recovery_ticks": 43, "miss_recovery_ticks": 42, "damage": 44, "cooldown_ticks": 45, "mp_cost": 46}}`

// monsters is a valid "attack", "monsters", "progression", and "skills" key
// for the inline tuning files, so a test of the player's keys has a whole
// file.
const monsters = attack + `, "monsters": {
	"ordinary": {"width_px": 6, "height_px": 7, "walk_speed": 8, "turn_pause_ticks": 9, "respawn_ticks": 10, "contact_damage": 16, "hp": 27, "chase_speed": 28, "xp": 31},
	"tough": {"width_px": 11, "height_px": 12, "walk_speed": 13, "turn_pause_ticks": 14, "respawn_ticks": 15, "contact_damage": 17, "hp": 29, "chase_speed": 30, "xp": 32}},
	"progression": {"level_1_xp": 33}, ` + skills

// player is a valid "player" key for the inline tuning files, with the values
// 1 to 5 for the movement and 18 to 21 for health and contact.
const player = `"player": {"width_px": 1, "height_px": 2, "walk_speed": 3, "jump_speed": 4, "gravity": 5,
	"max_hp": 18, "protection_ticks": 19, "knockback_speed": 20, "knockback_ticks": 21,
	"max_mp": 46, "mp_recovery_ticks": 47}`

var customPlayer = Player{WidthPx: 1, HeightPx: 2, WalkSpeed: 3, JumpSpeed: 4, Gravity: 5,
	MaxHP: 18, ProtectionTicks: 19, KnockbackSpeed: 20, KnockbackTicks: 21, MaxMP: 46, MPRecoveryTicks: 47}

var customAttack = Attack{ReachPx: 22, ImpactTicks: 23, HitRecoveryTicks: 25, MissRecoveryTicks: 24, Damage: 26}

var customMonsters = Monsters{
	Ordinary: Monster{WidthPx: 6, HeightPx: 7, WalkSpeed: 8, TurnPauseTicks: 9, RespawnTicks: 10, ContactDamage: 16, HP: 27, ChaseSpeed: 28, XP: 31},
	Tough:    Monster{WidthPx: 11, HeightPx: 12, WalkSpeed: 13, TurnPauseTicks: 14, RespawnTicks: 15, ContactDamage: 17, HP: 29, ChaseSpeed: 30, XP: 32},
}

var customProgression = Progression{Level1XP: 33}

var customSkills = Skills{
	HeavyStrike: Skill{Attack: Attack{ReachPx: 34, ImpactTicks: 35, HitRecoveryTicks: 37, MissRecoveryTicks: 36, Damage: 38}, CooldownTicks: 39, MPCost: 45},
	Sweep:       Skill{Attack: Attack{ReachPx: 40, ImpactTicks: 41, HitRecoveryTicks: 43, MissRecoveryTicks: 42, Damage: 44}, CooldownTicks: 45, MPCost: 46},
}

func TestPlayableLoadsTuningFromJSON(t *testing.T) {
	got, err := Default()
	if err != nil {
		t.Fatal(err)
	}
	want := Tuning{
		Player: Player{WidthPx: 24, HeightPx: 48, WalkSpeed: 640, JumpSpeed: 1760, Gravity: 88,
			MaxHP: 100, ProtectionTicks: 60, KnockbackSpeed: 384, KnockbackTicks: 12, MaxMP: 80, MPRecoveryTicks: 15},
		Attack: Attack{ReachPx: 32, ImpactTicks: 8, HitRecoveryTicks: 24, MissRecoveryTicks: 21, Damage: 10},
		Monsters: Monsters{
			Ordinary: Monster{WidthPx: 20, HeightPx: 16, WalkSpeed: 128, TurnPauseTicks: 30, RespawnTicks: 300, ContactDamage: 10, HP: 30, ChaseSpeed: 256, XP: 10},
			Tough:    Monster{WidthPx: 40, HeightPx: 32, WalkSpeed: 192, TurnPauseTicks: 45, RespawnTicks: 600, ContactDamage: 25, HP: 80, ChaseSpeed: 320, XP: 25},
		},
		Progression: Progression{Level1XP: 30},
		Skills: Skills{
			HeavyStrike: Skill{Attack: Attack{ReachPx: 32, ImpactTicks: 8, HitRecoveryTicks: 24, MissRecoveryTicks: 21, Damage: 20}, CooldownTicks: 120, MPCost: 8},
			Sweep:       Skill{Attack: Attack{ReachPx: 64, ImpactTicks: 8, HitRecoveryTicks: 24, MissRecoveryTicks: 21, Damage: 10}, CooldownTicks: 120, MPCost: 6},
		},
	}
	if got != want {
		t.Errorf("Default() = %+v, want %+v", got, want)
	}

	// The values come from the file, not from the code.
	fsys := fstest.MapFS{"t.json": {Data: []byte(`{` + player + `, ` + monsters + `}`)}}
	got, err = Load(fsys, "t.json")
	if err != nil {
		t.Fatal(err)
	}
	if got.Player != customPlayer {
		t.Errorf("Load() = %+v, want %+v", got.Player, customPlayer)
	}
	if got.Attack != customAttack {
		t.Errorf("Load() = %+v, want %+v", got.Attack, customAttack)
	}
	if got.Monsters != customMonsters {
		t.Errorf("Load() = %+v, want %+v", got.Monsters, customMonsters)
	}
	if got.Progression != customProgression {
		t.Errorf("Load() = %+v, want %+v", got.Progression, customProgression)
	}
	if got.Skills != customSkills {
		t.Errorf("Load() = %+v, want %+v", got.Skills, customSkills)
	}
}

func TestLoadFileReadsFromDisk(t *testing.T) {
	path := filepath.Join(t.TempDir(), "tuning.json")
	if err := os.WriteFile(path, []byte(`{`+player+`, `+monsters+`}`), 0o644); err != nil {
		t.Fatal(err)
	}
	got, err := LoadFile(path)
	if err != nil {
		t.Fatal(err)
	}
	if got.Player != customPlayer {
		t.Errorf("LoadFile() = %+v, want %+v", got.Player, customPlayer)
	}
}

func TestInvalidJSONErrorIdentifiesFile(t *testing.T) {
	const valid = `"width_px": 24, "height_px": 48, "walk_speed": 512, "jump_speed": 1760, "gravity": 88, "max_hp": 100, "protection_ticks": 60, "knockback_speed": 384, "knockback_ticks": 12, "max_mp": 80, "mp_recovery_ticks": 15`
	tests := []struct {
		name, json string
		// want is a part of the message after the file name.
		want string
	}{
		{"syntax error", "{\n  \"player\": {" + valid + ",}\n}", "line 2, column"},
		{"truncated", `{"player": {` + valid, "unexpected end of file"},
		{"empty", "", "empty file"},
		{"wrong type", `{"player": {"width_px": "wide"}}`, "line 1, column"},
		{"unknown key", `{"player": {` + valid + `, "run_speed": 9}, ` + monsters + `}`, `unknown field "run_speed"`},
		{"missing key", `{"player": {"width_px": 24}, ` + monsters + `}`, "player.height_px: is 0"},
		{"negative", `{"player": {` + strings.Replace(valid, "88", "-1", 1) + `}, ` + monsters + `}`, "player.gravity: is -1"},
		{"trailing data", `{"player": {` + valid + `}, ` + monsters + `} {}`, "unexpected data"},
		{"missing attack", `{"player": {` + valid + `}}`, "attack.reach_px: is 0"},
		{"missing monsters", `{"player": {` + valid + `}, ` + attack + `}`, "monsters.ordinary.width_px: is 0"},
		{"missing attack damage", `{"player": {` + valid + `}, ` + strings.Replace(monsters, `, "damage": 26`, ``, 1) + `}`, "attack.damage: is 0"},
		{"zero impact", `{"player": {` + valid + `}, ` + strings.Replace(monsters, `"impact_ticks": 23`, `"impact_ticks": 0`, 1) + `}`, "attack.impact_ticks: is 0"},
		{"miss recovery before impact", `{"player": {` + valid + `}, ` + strings.Replace(monsters, `"miss_recovery_ticks": 24`, `"miss_recovery_ticks": 23`, 1) + `}`, "attack.miss_recovery_ticks: is 23, want more than attack.impact_ticks (23)"},
		{"hit recovery before impact", `{"player": {` + valid + `}, ` + strings.Replace(monsters, `"hit_recovery_ticks": 25`, `"hit_recovery_ticks": 5`, 1) + `}`, "attack.hit_recovery_ticks: is 5, want more than attack.impact_ticks (23)"},
		{"missing monster hp", `{"player": {` + valid + `}, ` + strings.Replace(monsters, `, "hp": 29`, ``, 1) + `}`, "monsters.tough.hp: is 0"},
		{"negative chase speed", `{"player": {` + valid + `}, ` + strings.Replace(monsters, `"chase_speed": 28`, `"chase_speed": -1`, 1) + `}`, "monsters.ordinary.chase_speed: is -1"},
		{"unknown monster kind", `{"player": {` + valid + `}, ` + strings.Replace(monsters, `"tough"`, `"boss"`, 1) + `}`, `unknown field "boss"`},
		{"renamed monster key", `{"player": {` + valid + `}, ` + strings.Replace(monsters, `"respawn_ticks": 15`, `"respawn": 15`, 1) + `}`, `unknown field "respawn"`},
		{"missing monster key", `{"player": {` + valid + `}, ` + strings.Replace(monsters, `, "respawn_ticks": 15`, ``, 1) + `}`, "monsters.tough.respawn_ticks: is 0"},
		{"missing contact damage", `{"player": {` + valid + `}, ` + strings.Replace(monsters, `, "contact_damage": 16`, ``, 1) + `}`, "monsters.ordinary.contact_damage: is 0"},
		{"negative contact damage", `{"player": {` + valid + `}, ` + strings.Replace(monsters, `"contact_damage": 17`, `"contact_damage": -5`, 1) + `}`, "monsters.tough.contact_damage: is -5"},
		{"missing max hp", `{"player": {` + strings.Replace(valid, `"max_hp": 100, `, ``, 1) + `}, ` + monsters + `}`, "player.max_hp: is 0"},
		{"zero protection", `{"player": {` + strings.Replace(valid, `"protection_ticks": 60`, `"protection_ticks": 0`, 1) + `}, ` + monsters + `}`, "player.protection_ticks: is 0"},
		{"zero knockback speed", `{"player": {` + strings.Replace(valid, `"knockback_speed": 384`, `"knockback_speed": 0`, 1) + `}, ` + monsters + `}`, "player.knockback_speed: is 0"},
		{"missing knockback ticks", `{"player": {` + strings.Replace(valid, `, "knockback_ticks": 12, "max_mp": 80, "mp_recovery_ticks": 15`, ``, 1) + `}, ` + monsters + `}`, "player.knockback_ticks: is 0"},
		{"missing ordinary xp", `{"player": {` + valid + `}, ` + strings.Replace(monsters, `, "xp": 31`, ``, 1) + `}`, "monsters.ordinary.xp: is 0"},
		{"negative tough xp", `{"player": {` + valid + `}, ` + strings.Replace(monsters, `"xp": 32`, `"xp": -4`, 1) + `}`, "monsters.tough.xp: is -4"},
		{"missing progression", `{"player": {` + valid + `}, ` + strings.Replace(monsters, `,
	"progression": {"level_1_xp": 33}`, ``, 1) + `}`, "progression.level_1_xp: is 0"},
		{"zero level 1 xp", `{"player": {` + valid + `}, ` + strings.Replace(monsters, `"level_1_xp": 33`, `"level_1_xp": 0`, 1) + `}`, "progression.level_1_xp: is 0"},
		{"fractional xp", `{"player": {` + valid + `}, ` + strings.Replace(monsters, `"xp": 31`, `"xp": 2.5`, 1) + `}`, "line "},
		{"unknown progression key", `{"player": {` + valid + `}, ` + strings.Replace(monsters, `"level_1_xp": 33`, `"level_1_xp": 33, "level_2_xp": 90`, 1) + `}`, `unknown field "level_2_xp"`},
		{"missing skills", `{"player": {` + valid + `}, ` + strings.Replace(monsters, `, `+skills, ``, 1) + `}`, "skills.heavy_strike.reach_px: is 0"},
		{"missing sweep cooldown", `{"player": {` + valid + `}, ` + strings.Replace(monsters, `, "cooldown_ticks": 45`, ``, 1) + `}`, "skills.sweep.cooldown_ticks: is 0"},
		{"zero heavy strike damage", `{"player": {` + valid + `}, ` + strings.Replace(monsters, `"damage": 38`, `"damage": 0`, 1) + `}`, "skills.heavy_strike.damage: is 0"},
		{"unknown skill", `{"player": {` + valid + `}, ` + strings.Replace(monsters, `"sweep"`, `"spin"`, 1) + `}`, `unknown field "spin"`},
		{"skill recovery before impact", `{"player": {` + valid + `}, ` + strings.Replace(monsters, `"miss_recovery_ticks": 42`, `"miss_recovery_ticks": 41`, 1) + `}`, "skills.sweep.miss_recovery_ticks: is 41, want more than skills.sweep.impact_ticks (41)"},
		{"heavy strike no harder than basic", `{"player": {` + valid + `}, ` + strings.Replace(monsters, `"damage": 38`, `"damage": 26`, 1) + `}`, "skills.heavy_strike.damage: is 26, want more than attack.damage (26)"},
		{"missing max_mp", `{"player": {` + strings.Replace(valid, `, "max_mp": 80`, ``, 1) + `}, ` + monsters + `}`, "player.max_mp: is 0"},
		{"zero max_mp", `{"player": {` + strings.Replace(valid, `"max_mp": 80`, `"max_mp": 0`, 1) + `}, ` + monsters + `}`, "player.max_mp: is 0"},
		{"negative max_mp", `{"player": {` + strings.Replace(valid, `"max_mp": 80`, `"max_mp": -1`, 1) + `}, ` + monsters + `}`, "player.max_mp: is -1"},
		{"missing mp_recovery_ticks", `{"player": {` + strings.Replace(valid, `, "mp_recovery_ticks": 15`, ``, 1) + `}, ` + monsters + `}`, "player.mp_recovery_ticks: is 0"},
		{"zero mp_recovery_ticks", `{"player": {` + strings.Replace(valid, `"mp_recovery_ticks": 15`, `"mp_recovery_ticks": 0`, 1) + `}, ` + monsters + `}`, "player.mp_recovery_ticks: is 0"},
		{"negative mp_recovery_ticks", `{"player": {` + strings.Replace(valid, `"mp_recovery_ticks": 15`, `"mp_recovery_ticks": -1`, 1) + `}, ` + monsters + `}`, "player.mp_recovery_ticks: is -1"},
		{"missing heavy_strike cost", `{"player": {` + valid + `}, ` + strings.Replace(monsters, `, "mp_cost": 45`, ``, 1) + `}`, "skills.heavy_strike.mp_cost: is 0"},
		{"zero heavy_strike cost", `{"player": {` + valid + `}, ` + strings.Replace(monsters, `"mp_cost": 45`, `"mp_cost": 0`, 1) + `}`, "skills.heavy_strike.mp_cost: is 0"},
		{"negative heavy_strike cost", `{"player": {` + valid + `}, ` + strings.Replace(monsters, `"mp_cost": 45`, `"mp_cost": -2`, 1) + `}`, "skills.heavy_strike.mp_cost: is -2"},
		{"heavy_strike cost above maximum", `{"player": {` + valid + `}, ` + strings.Replace(monsters, `"mp_cost": 45`, `"mp_cost": 81`, 1) + `}`, "skills.heavy_strike.mp_cost: is 81, want at most player.max_mp (80)"},
		{"missing sweep cost", `{"player": {` + valid + `}, ` + strings.Replace(monsters, `, "mp_cost": 46`, ``, 1) + `}`, "skills.sweep.mp_cost: is 0"},
		{"zero sweep cost", `{"player": {` + valid + `}, ` + strings.Replace(monsters, `"mp_cost": 46`, `"mp_cost": 0`, 1) + `}`, "skills.sweep.mp_cost: is 0"},
		{"negative sweep cost", `{"player": {` + valid + `}, ` + strings.Replace(monsters, `"mp_cost": 46`, `"mp_cost": -2`, 1) + `}`, "skills.sweep.mp_cost: is -2"},
		{"sweep cost above maximum", `{"player": {` + valid + `}, ` + strings.Replace(monsters, `"mp_cost": 46`, `"mp_cost": 81`, 1) + `}`, "skills.sweep.mp_cost: is 81, want at most player.max_mp (80)"},
		{"zero monster value", `{"player": {` + valid + `}, ` + strings.Replace(monsters, `"turn_pause_ticks": 14`, `"turn_pause_ticks": 0`, 1) + `}`, "monsters.tough.turn_pause_ticks: is 0"},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			const file = "data/broken.json"
			_, err := Load(fstest.MapFS{file: {Data: []byte(tt.json)}}, file)
			if err == nil {
				t.Fatal("no error")
			}
			var te *Error
			if !errors.As(err, &te) || te.File != file {
				t.Fatalf("error %q does not name the file %s", err, file)
			}
			msg := err.Error()
			if !strings.HasPrefix(msg, file+": ") || !strings.Contains(msg, tt.want) {
				t.Errorf("error is %q, want %q, then a message with %q", msg, file+": ", tt.want)
			}
		})
	}
}

func TestMissingFileErrorIdentifiesFile(t *testing.T) {
	_, err := Load(fstest.MapFS{}, "nope.json")
	if err == nil || !strings.HasPrefix(err.Error(), "nope.json: ") || !errors.Is(err, fs.ErrNotExist) {
		t.Errorf("error is %v, want one that names nope.json and wraps fs.ErrNotExist", err)
	}
	_, err = LoadFile(filepath.Join(t.TempDir(), "gone.json"))
	if err == nil || !strings.Contains(err.Error(), "gone.json: ") {
		t.Errorf("error is %v, want one that names gone.json", err)
	}
}

// TestErrorsSayWhere checks that an error splits into the place in the file
// and the reason, so a tool can report them apart.
func TestErrorsSayWhere(t *testing.T) {
	const valid = `"width_px": 24, "height_px": 48, "walk_speed": 512, "jump_speed": 1760, "gravity": 88, "max_hp": 100, "protection_ticks": 60, "knockback_speed": 384, "knockback_ticks": 12, "max_mp": 80, "mp_recovery_ticks": 15`
	tests := []struct {
		name, json, where, reason string
	}{
		{"syntax error", "{\n  \"player\": {,}\n}", "line 2, column 14", "invalid character"},
		{"bad value", `{"player": {` + strings.Replace(valid, "88", "0", 1) + `}, ` + monsters + `}`, "player.gravity", "is 0, want a whole number above 0"},
		{"bad monster value", `{"player": {` + valid + `}, ` + strings.Replace(monsters, `"respawn_ticks": 10`, `"respawn_ticks": -3`, 1) + `}`, "monsters.ordinary.respawn_ticks", "is -3, want a whole number above 0"},
		{"empty", "", "", "empty file"},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			_, err := Parse("t.json", []byte(tt.json))
			var te *Error
			if !errors.As(err, &te) {
				t.Fatalf("got %v, want an *Error", err)
			}
			if te.Where != tt.where || !strings.Contains(te.Err.Error(), tt.reason) {
				t.Errorf("got where %q, reason %q; want %q, %q", te.Where, te.Err, tt.where, tt.reason)
			}
		})
	}
}

func TestCostEqualToMaximumMPIsAccepted(t *testing.T) {
	b := `{` + player + `, ` + strings.Replace(monsters, `"mp_cost": 45`, `"mp_cost": 46`, 1) + `}`
	if _, err := Parse("t.json", []byte(b)); err != nil {
		t.Fatal(err)
	}
}

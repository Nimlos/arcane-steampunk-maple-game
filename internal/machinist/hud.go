package machinist

import (
	"fmt"

	"arcanesteampunk/internal/machinist/trial"
	"arcanesteampunk/internal/sim"

	"github.com/hajimehoshi/ebiten/v2"
)

const (
	panel  = 0x292340
	line   = 0x574462
	violet = 0xcaa7ff
)

func (g *Game) control(key, pad string) string {
	if g.onPad {
		return pad
	}
	return key
}

func (g *Game) hud(d *ebiten.Image) {
	rect(d, 0, 0, 640, 34, ink)
	rect(d, 0, 33, 640, 1, gold)
	g.label(d, 10, 4, 20, gold, "Machinist")
	if g.Mode.Passive() {
		g.passiveHeader(d)
	} else if g.Mode.Hunting() {
		for i, m := range [...]trial.Mode{trial.Hunt, trial.Pair, trial.Trio} {
			x, c := 137+i*101, cream
			if g.Mode == m {
				c = gold
				rect(d, x-10, 4, 88, 26, panel)
				rect(d, x-10, 30, 88, 3, gold)
			}
			name := [...]string{"Hunt", "Pair", "Trio"}[i]
			g.label(d, x, 7, 15, c, g.control(fmt.Sprintf("%d   %s", m+1, name), name))
		}
		g.label(d, 452, 8, 14, cream, g.control("7–8   Passives", "LB   Next"))
	} else {
		for i, name := range [...]string{"Nearest", "Catch both", "Hunt", "Escape", "Banks", "Pair"} {
			x := [...]int{113, 194, 294, 354, 427, 494}[i]
			c := cream
			if g.Mode == trial.Mode(i) {
				c = gold
				width := [...]int{79, 98, 58, 71, 65, 53}[i]
				rect(d, x-5, 4, width, 26, panel)
				rect(d, x-5, 30, width, 3, gold)
			}
			if !g.onPad {
				name = fmt.Sprintf("%d %s", i+1, name)
			}
			g.label(d, x, 7, 14, c, name)
		}
	}
	g.label(d, -10, 8, 14, mint, g.control("Tab   Help", "Back   Help"))
	rect(d, 0, 288, 640, 72, ink)
	rect(d, 0, 288, 640, 1, gold)
	p := g.World.Player
	g.label(d, 10, 292, 15, coral, fmt.Sprintf("HP  %d", p.HP))
	g.drawMana(d, p.MP)
	k := &g.Kit
	status := g.control("R   Retry      E   Watch escape", "Start   Retry      RS   Watch escape")
	if g.Mode.Passive() {
		status = g.passiveHint()
	} else if g.Mode.Hunting() {
		status = g.control("L   Snap    I   Grenade    K   Wheel    Tab   Stats", "Top   Snap    LT+R   Grenade    Right   Wheel")
	}
	if g.noticeTicks > 0 {
		status = g.notice
	}
	if g.Mode.Passive() && g.demo && g.tick == passiveSteps {
		if g.Mode == trial.Glass {
			status = fmt.Sprintf("Lost %d HP    ·    Your turn next", g.World.Body.MaxHP-p.HP)
		} else {
			status = fmt.Sprintf("+1 MP    ·    %d XP    ·    Your turn next", g.World.Progress.XP)
		}
	}
	if g.demo && !g.Mode.Passive() {
		switch {
		case g.tick < 30:
			status = "1    Throw past the pack"
		case g.tick < 54:
			status = "2    Drop at your feet"
		case g.tick < 72:
			status = "3    Swap as the press falls"
		case g.tick < 102:
			status = "4    Step back toward the pair"
		case g.tick < 125:
			status = "5    Snap as they meet"
		default:
			status = "Both caught!    Your turn next."
		}
	}
	g.label(d, 165, 292, 15, cream, status)
	kit := "Opening"
	if k.Full {
		kit = "Full kit"
	}
	if g.demo {
		kit = "Demo"
	}
	g.label(d, -10, 292, 15, gold, kit)
	v, n, a := &k.Wheel, &k.Grenade, &k.Assembly
	g.slot(d, 0, g.control("L", "Top"), "Snap Shut", g.castPrompt("3 / 5 MP"), g.Snap.Recovery, sim.SnapRecovery, gold)
	switch {
	case v.Window > 0:
		name, detail, color := g.wheelPrompt()
		g.slot(d, 1, g.control("K", "Right"), name, detail, 0, 1, color)
	default:
		g.slot(d, 1, g.control("K", "Right"), "Wheel", g.castPrompt(price(k.Tuning.Wheel.Cost)), v.Cooldown, k.Tuning.Wheel.Cooldown, gold)
	}
	if n.Fuse > 0 {
		detail, color := g.followUp(n.Fuse, violet)
		g.slot(d, 2, g.control("I", "LT+R"), "Burst", detail, 0, 1, color)
	} else if n.Flight > 0 {
		g.slot(d, 2, g.control("I", "LT+R"), "Flying", "Wait", 0, 1, violet)
	} else {
		g.slot(d, 2, g.control("I", "LT+R"), "Grenade", g.castPrompt(price(k.Tuning.Grenade.Cost)), n.Cooldown, k.Tuning.Grenade.Cooldown, violet)
	}
	if k.Full {
		g.slot(d, 3, g.control("U", "LT+T"), "Assembly", g.assemblyPrompt(), a.Cooldown, k.Tuning.Assembly.Cooldown, mint)
	} else {
		g.slot(d, 3, g.control("F", "Up"), "Try full kit", "", 0, 1, mint)
	}
	if (g.Ready || g.demo) && !g.Mode.Passive() {
		hint := [trial.Modes]string{
			"Tap Snap Shut to bite the nearest shell.",
			"One tap can catch both shells.", "",
			"Wheel   ·   Drop grenade   ·   Swap   ·   Step back   ·   Snap",
			g.control("K to throw onto the bank   ·   K to swap   ·   Down + K for ground",
				"Right to throw onto the bank   ·   Right again to swap"),
		}[g.Mode]
		if g.demo {
			hint = g.control("Replay    K   ·   Down + I   ·   K   ·   Left   ·   L", "Replay    Right   ·   Down + LT + Right   ·   Right   ·   Left   ·   Top")
		}
		rect(d, 90, 44, 460, 25, ink)
		g.label(d, 103, 47, 14, cream, hint)
	}
	if g.paused {
		g.controls(d)
	}
}

func price(n int) string { return fmt.Sprintf("%d MP", n) }

func (g *Game) occupied() bool {
	return g.Snap.GuardTicks > 1 || !g.World.SwingRecovered() || g.Kit.Assembly.Held > 0
}

func (g *Game) castPrompt(detail string) string {
	if g.Snap.Age > 0 || g.Snap.Recovery > 1 || g.Kit.Recovery > 1 || g.occupied() {
		return "Busy"
	}
	return detail
}

// Show when a fresh press can trigger a placed device. Timers advance
// before the next input. The claw unlocks these actions on closure.
func (g *Game) followUp(left, color int) (string, int) {
	switch {
	case left <= 1:
		return "Ending", gold
	case g.Snap.Age > 0:
		return "After bite", gold
	case g.occupied():
		return "Busy", gold
	default:
		return "Free", color
	}
}

func (g *Game) wheelPrompt() (string, string, int) {
	v := &g.Kit.Wheel
	if v.Flight > 0 {
		return "Flying", "Wait", gold
	}
	if !v.CanSwap(g.World) {
		return "Blocked", "No landing", coral
	}
	detail, color := g.followUp(v.Window, mint)
	return "Swap", detail, color
}

func (g *Game) assemblyPrompt() string {
	k := &g.Kit
	cost := price(k.Tuning.Assembly.Cost)
	if k.Assembly.Held > 0 {
		return "Building"
	}
	if k.WheelLanding() {
		return "Hold · " + cost
	}
	if k.Wheel.Available() && k.Wheel.Window > k.Tuning.Assembly.Hold {
		return g.castPrompt("Hold · " + cost)
	}
	if !g.World.Player.Grounded {
		return g.castPrompt("Land to tap")
	}
	return g.castPrompt("Tap · " + cost)
}

func (g *Game) slot(d *ebiten.Image, i int, key, name, cost string, left, total, c int) {
	x := 8 + i*157
	rect(d, x, 316, 152, 37, panel)
	if left > 0 {
		cost = fmt.Sprintf("%.1fs", float64(left)/60)
		rect(d, x, 351, 152, 2, line)
		rect(d, x, 351, 152*(total-left)/total, 2, c)
	} else {
		rect(d, x, 351, 152, 2, c)
	}
	g.label(d, x+6, 325, 14, c, key)
	if g.onPad {
		g.label(d, x+54, 318, 14, cream, name)
		g.label(d, x+54, 334, 12, c, cost)
	} else {
		g.label(d, x+24, 318, 15, cream, name)
		g.label(d, x+24, 334, 12, c, cost)
	}
}

func (g *Game) controls(d *ebiten.Image) {
	rect(d, 45, 20, 550, 320, gold)
	rect(d, 47, 22, 546, 316, ink)
	rect(d, 53, 28, 534, 35, panel)
	kit := "Opening"
	if g.Kit.Full {
		kit = "Full kit"
	}
	g.label(d, 65, 33, 18, gold, "Machinist    /    "+kit)
	audio := "Sound on"
	if !g.sound.enabled() {
		audio = "Muted"
	}
	g.label(d, 342, 36, 14, cream, audio)
	g.label(d, -65, 36, 14, mint, g.control("Tab   Resume", "Back   Resume"))
	keys := [][]string{
		{"Move  /  Jump", "Arrows  /  Space", "Stick  /  Bottom"},
		{"Strike  /  Guard during throw", "J  /  G", "Left  /  RB"},
		{"Snap Shut", "L", "Top"},
		{"Trade Places   ·   Throw, then swap", "K    + Down for ground", "Right    + Down for ground"},
		{"Gravity Grenade   ·   Tap twice to burst", "I    + Down to drop", "LT + Right    + Down to drop"},
		{"Grand Assembly   ·   Hold for wheel", "U", "LT + Top"},
		{"Switch kit  /  Drill  /  Retry", "F  /  1–9  /  R", "Up  /  LB  /  Start"},
		{"Passives  /  Compare", "7, 8  /  C", "LB  /  LT + Left"},
		{"Watch escape or passive  /  Sound", "E  /  M", "Right stick  /  Left stick"},
	}
	start, spacing := 70, 22
	if g.Mode.Hunting() {
		s := g.Stats
		sec := s.Ticks / sim.TicksPerSecond
		g.label(d, 66, 68, 14, mint, fmt.Sprintf("%02d:%02d     Kills  %d     Double catches  %d     MP denials  %d     Deaths  %d",
			sec/60, sec%60, s.Kills, s.DoubleCatches, s.DeniedMP, s.Defeats))
		rect(d, 64, 90, 510, 1, line)
		start, spacing = 93, 19
	}
	for i, r := range keys {
		y := start + i*spacing
		g.label(d, 66, y, 14, cream, r[0])
		g.label(d, 359, y, 14, gold, g.control(r[1], r[2]))
	}
	rect(d, 64, 273, 510, 1, line)
	g.label(d, 66, 279, 14, mint, "Full kit     +1 MP  ·  "+g.copperVersion()+"       5 shield  ·  "+g.glassVersion())
	if !g.standalone {
		g.label(d, 66, 302, 14, gold, g.control("Esc   End trial", "Right face   End trial"))
	}
	if g.sound != nil {
		music := "On"
		if g.sound.musicOff {
			music = "Off"
		}
		if g.standalone {
			g.label(d, 66, 302, 14, gold, "V   Sound edits    "+g.sound.mixName())
		}
		g.label(d, 359, 302, 14, gold, "B   Music    "+music)
	}
}

//go:build combatstudy

package main

import (
	"fmt"
	"strings"

	"arcanesteampunk/internal/hud"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/spikes/02-combat"
)

const (
	studyInk  = 0x142137
	studyBlue = 0x20354b
	studyText = 0xc3d3de
	studyLine = 0x486074
)

func (g *attackStudy) hint(key, pad string) string {
	if g.padHints {
		return pad
	}
	return key
}

func (g *attackStudy) status() (string, int) {
	r := g.round
	switch {
	case r.Disc.Turned:
		return "Turn", gold
	case r.Disc.Flying && r.Disc.Returning:
		return "Returning", mint
	case r.Disc.Flying:
		return "Outbound", gold
	case !r.World.SwingRecovered():
		if r.World.AttackPhase() == sim.AttackWindUp {
			return "Wind-up", gold
		}
		return "Recovery", studyText
	case !r.Affordable():
		return "Low MP", 0xffae88
	case r.Held || g.waitForRelease:
		return "Release", gold
	}
	return "Ready", mint
}

func (g *attackStudy) result() string {
	r := g.round
	c := r.Cast
	if g.hideResult {
		return g.hint("H   Show result", "Guide  ·  Result off")
	}
	if c.Dir == 0 {
		switch r.Setup {
		case combat.Crossing, combat.LowPair:
			if r.Move == combat.Disc {
				if r.Setup == combat.LowPair {
					return "Try jumping at release"
				}
				return "Jump left after release"
			}
			return "Turn to face the rear foe"
		case combat.JustIn, combat.JustOut:
			return "Run right as you cast"
		case combat.Hunt:
			return "Hunt across Glasswater"
		}
		return [...]string{"Strike the nearest foe", "Catch a group", "Guide the return"}[r.Move]
	}
	if !c.Released {
		return "Preparing"
	}
	if r.Move == combat.Disc {
		if c.Blocked {
			return fmt.Sprintf("%d out / %d back  ·  Blocked", c.Hits-c.Back, c.Back)
		}
		return fmt.Sprintf("%d out   /   %d back", c.Hits-c.Back, c.Back)
	}
	if c.Hits == 0 {
		return "Miss"
	}
	if c.Hits == 1 {
		return "1 target hit"
	}
	return fmt.Sprintf("%d targets hit", c.Hits)
}

// Hide the answer in the setup selector as well as the result line.
func (g *attackStudy) setupName() string {
	if g.hideResult {
		switch g.round.Setup {
		case combat.JustIn:
			return "Edge A"
		case combat.JustOut:
			return "Edge B"
		}
	}
	return g.round.Setup.String()
}

func (g *attackStudy) drawStudyHUD(b blockout) {
	r := g.round
	b.rect(0, 0, 640, 31, studyInk)
	b.rect(0, 30, 640, 1, copper)
	for i := range combat.Moves {
		x, col := 6+int(i)*126, studyText
		if i == r.Move {
			b.plaque(x, 4, 123, 23, 4, gold)
			col = studyInk
		}
		key := fmt.Sprintf("%d  ", i+1)
		if g.padHints {
			key = ""
		}
		b.label(x+61, 15, 15, col, key+i.String())
	}
	b.rect(393, 6, 1, 18, studyLine)
	b.label(457, 15, 14, ivory, g.hint("C", "Right")+"  "+g.setupName())
	b.rect(521, 6, 1, 18, studyLine)
	mode := g.hint("B", "Down") + "  Trial"
	if g.original {
		mode = g.hint("B", "Down") + "  Original"
	}
	if r.Move == combat.Disc {
		mode = "Prototype"
	}
	b.label(581, 15, 14, gold, mode)

	// Review information stays at the edges of the field. The first
	// accepted skill press is tick zero even when the player waited.
	var flags []string
	if g.paused {
		flags = append(flags, "Paused")
	} else if g.demo {
		flags = append(flags, "Replay")
	}
	if (g.paused || g.bounds) && r.Cast.Dir != 0 {
		flags = append(flags, fmt.Sprintf("Tick %d", r.Cast.Tick))
	}
	if g.effects != 100 {
		flags = append(flags, fmt.Sprintf("FX %d%%", g.effects))
	}
	if g.muted || g.sound == nil {
		flags = append(flags, "Muted")
	}
	if len(flags) != 0 {
		line := strings.Join(flags, "   ·   ")
		w := int(engineMetrics{}.Advance(line, 14)) + 26
		b.plaque(320-w/2, 39, w, 22, 4, studyInk)
		b.label(320, 50, 14, ivory, line)
	}

	b.rect(0, 278, 640, 82, studyInk)
	b.rect(0, 278, 640, 2, copper)
	b.rect(0, 278, 640, 1, gold)
	bar := func(y int, name string, tint, now, max int) {
		b.label(24, y, 13, ivory, name)
		b.rect(42, y-4, 86, 8, studyLine)
		b.rect(43, y-3, hud.Fill(now, max, 84), 6, tint)
		b.label(148, y, 14, ivory, fmt.Sprint(now))
	}
	hp, maxHP := r.World.HP()
	mp, maxMP := r.World.MP()
	bar(294, "HP", 0xec8b76, hp, maxHP)
	bar(314, "MP", 0x71d6dc, mp, maxMP)
	b.rect(172, 287, 1, 34, studyLine)
	state, col := g.status()
	b.plaque(189, 289, 36, 30, 5, col)
	b.label(207, 304, 16, studyInk, g.hint("L", "Top"))
	b.label(292, 295, 15, col, state)
	prompt := fmt.Sprintf("Tap  ·  %d MP", r.Cost())
	switch {
	case (r.Held || g.waitForRelease) && r.Ready():
		prompt = "Tap again to cast"
	case !r.Affordable():
		prompt = fmt.Sprintf("Need %d MP", r.Cost())
	case r.Rejected > 0:
		prompt = "Early tap"
	case r.Disc.Flying && r.World.SwingRecovered():
		prompt = "Basic ready"
	case !r.Ready():
		prompt = fmt.Sprintf("%d MP per cast", r.Cost())
	}
	b.label(292, 314, 13, ivory, prompt)
	b.rect(363, 287, 1, 34, studyLine)
	b.label(459, 295, 15, gold, r.Move.String())
	b.label(459, 314, 14, ivory, g.result())
	b.rect(552, 287, 1, 34, studyLine)
	b.label(596, 295, 14, studyText, g.hint("T", "Up")+"  Replay")
	b.label(596, 314, 14, studyText, g.hint("R", "+")+"  Reset")

	b.rect(0, 327, 640, 33, studyBlue)
	b.rect(0, 327, 640, 1, studyLine)
	line := g.hint("A / D   Move        Space   Jump        J   Basic        P   Pause        F   Effects        Tab   Guide",
		"Stick   Move      Bottom   Jump      Left   Basic      LB / RB   Skill      ZL   Pause      −   Guide")
	if g.paused {
		line = g.hint("P   Resume         .   Step         B   Compare         V   Bounds         T   Replay         Tab   Guide",
			"ZL   Resume         ZR   Step         Down   Compare         Up   Replay         −   Guide")
		if r.Move == combat.Disc {
			line = g.hint("P   Resume         .   Step         F   Effects         V   Bounds         T   Replay         Tab   Guide",
				"ZL   Resume         ZR   Step         Up   Replay         −   Guide")
		}
	}
	if g.guide {
		sound := "On"
		if g.muted || g.sound == nil {
			sound = "Off"
		}
		result := "On"
		if g.hideResult {
			result = "Off"
		}
		line = fmt.Sprintf("%s   Effects %d%%         %s   Sound %s         %s   Result %s",
			g.hint("F", "Up"), g.effects, g.hint("M", "Down"), sound, g.hint("H", "Right face"), result)
	}
	b.label(320, 343, 14, ivory, line)
	if g.guide {
		g.drawStudyGuide(b)
	}
}

func (g *attackStudy) drawStudyGuide(b blockout) {
	b.plaque(49, 39, 542, 283, 8, gold)
	b.plaque(51, 41, 538, 279, 7, studyInk)
	b.label(320, 62, 20, gold, "Glasswater  ·  Combat study")
	b.label(320, 86, 14, ivory, "Tap for each skill. Hold basic to repeat. A miss still costs MP.")
	rows := [][2]string{
		{"1 / 2 / 3  ·  LB / RB", "Change move and reset the encounter"},
		{"C  ·  Right face", "Next setup, including the free hunt"},
		{"L  ·  Top face", "Use the selected skill"},
		{"T  ·  D-pad up", "Replay the starting cast from full health"},
		{"B  ·  D-pad down", "Compare Heavy Strike or Palm Wave effects"},
		{"P / .  ·  ZL / ZR", "Pause or resume, then step one tick at a time"},
		{"F / M / V / H", "Effects, mute, bounds or hide the result"},
		{"R  ·  Start", "Reset the current setup"},
	}
	for i, row := range rows {
		y := 110 + 21*i
		if i%2 == 0 {
			b.rect(63, y-10, 514, 21, studyBlue)
		}
		b.label(146, y, 14, mint, row[0])
		b.label(399, y, 14, ivory, row[1])
	}
	b.label(320, 282, 14, studyText, "Try the disc in Crossing. Jump left after release to pull it behind you.")
	b.label(320, 303, 14, gold, "Tab or Back to close")
}

package vanguard

import (
	"fmt"
	"image/color"

	"arcanesteampunk/internal/level"
	"arcanesteampunk/internal/sim"
	"arcanesteampunk/internal/vanguard/trial"

	"github.com/hajimehoshi/ebiten/v2"
	"github.com/hajimehoshi/ebiten/v2/text/v2"
	"github.com/hajimehoshi/ebiten/v2/vector"
)

const (
	ink       = 0x15162f
	panelBlue = 0x242344
	slate     = 0x33335c
	rail      = 0x4c4667
	gold      = 0xffcf78
	cream     = 0xfff3d9
	mint      = 0x7ff5d4
	lilac     = 0xe7beff
	plum      = 0x823be2
	coral     = 0xff8877
	sky       = 0x78cdff
	quietText = 0xc3c1dc
)

func pigment(c int) color.NRGBA {
	return color.NRGBA{R: byte(c >> 16), G: byte(c >> 8), B: byte(c), A: 255}
}

func rect(d *ebiten.Image, x, y, w, h, c int) {
	if w <= 0 || h <= 0 {
		return
	}
	vector.FillRect(d, float32(x), float32(y), float32(w), float32(h), pigment(c), false)
}

func (a *images) label(d *ebiten.Image, x, y, size, c int, msg string) {
	var op text.DrawOptions
	op.GeoM.Translate(float64(x), float64(y))
	op.ColorScale.ScaleWithColor(pigment(c))
	text.Draw(d, msg, &text.GoTextFace{Source: a.font, Size: float64(size)}, &op)
}

func (a *images) center(d *ebiten.Image, x, y, size, c int, msg string) {
	face := &text.GoTextFace{Source: a.font, Size: float64(size)}
	a.label(d, x-int(text.Advance(msg, face)/2), y, size, c, msg)
}

func diamond(d *ebiten.Image, x, y, r, c int) {
	for n := -r; n <= r; n++ {
		half := r - max(n, -n)
		rect(d, x-half, y+n, 1+2*half, 1, c)
	}
}

// A dark enamel plate with brass corner joints. Keep the landings clear.
func plate(d *ebiten.Image, x, y, w, h int) {
	rect(d, x+2, y+3, w-4, h, ink)
	rect(d, x-1, y+4, w+2, h-8, ink)
	rect(d, x, y, w, h, ink)
	rect(d, x+2, y+2, w-4, h-4, 0x966331)
	rect(d, x+3, y+3, w-6, h-6, panelBlue)
	for _, i := range []int{x + 3, x + w - 4} {
		for _, j := range []int{y + 3, y + h - 4} {
			diamond(d, i, j, 2, gold)
		}
	}
}

func (g *Game) key(k, pad string) string {
	if g.pad {
		return pad
	}
	return k
}

func (g *Game) binding(a sim.VanguardMove) string {
	switch a {
	case sim.KeelCut:
		return g.key("L", "Top")
	case sim.LiftStep:
		return g.key("K", "Right")
	case sim.Breakwater:
		return g.key("I", "ZL + Right")
	default:
		return g.key("U", "ZL + Top")
	}
}

func (g *Game) kitName() string {
	if g.Kit.Opening {
		return "Opening kit"
	}
	return "Full kit"
}

func (g *Game) lesson() (string, string) {
	switch g.Mode {
	case trial.Catch:
		return "Catch the claw", "Tap " + g.key("G", "R") + " at the white notch. Then press Down + " + g.binding(sim.KeelCut) + "."
	case trial.Flank:
		if g.Kit.Opening {
			return "Caught between claws", "Guard the first strike, then jump the second."
		}
		return "Caught between claws", "Catch the front claw. Double cut or hit both sides?"
	case trial.Wall:
		return "Hold the line", "Catch one strike. Press Down + " + g.binding(sim.Breakwater) + " to block the next two."
	case trial.Banks:
		return "Over the water", "Jump right and press " + g.binding(sim.LiftStep) + " in the air. Cut on landing."
	default:
		return "Reedbank Trail", "Take the whole bank at your pace. Try a running cut with " + g.binding(sim.KeelCut) + "."
	}
}

func (g *Game) panel(d *ebiten.Image) {
	rect(d, 0, 0, 640, 32, ink)
	rect(d, 0, 31, 640, 1, gold)
	g.label(d, 12, 3, 20, gold, "Vanguard")
	for i := range trial.Modes {
		x, c := 113+int(i)*83, quietText
		if g.Mode == i {
			rect(d, x, 0, 80, 31, slate)
			rect(d, x, 29, 80, 3, gold)
			c = cream
		}
		g.center(d, x+40, 7, 14, c, g.key(fmt.Sprintf("%d  ", i+1), "")+i.Name())
	}
	g.center(d, 584, 7, 14, mint, g.key("Tab   Guide", "Back   Guide"))
	g.hud(d)
	switch {
	case g.paused:
		g.guide(d)
	case g.ready:
		title, line := g.lesson()
		plate(d, 88, 66, 464, 102)
		g.center(d, 320, 75, 24, gold, title)
		g.center(d, 320, 107, 15, cream, line)
		g.center(d, 320, 136, 15, mint, g.key("Enter   Begin        E   Watch        F   Switch kit", "Start   Begin       RS   Watch       Up   Switch kit"))
	case g.watch:
		rect(d, 193, 44, 254, 26, ink)
		g.center(d, 320, 48, 15, gold, "Demonstration      "+g.key("R", "Start")+"   Try it")
		rect(d, 193, 69, 254*g.Tick/g.DemoTicks(), 2, mint)
		g.watchCue(d)
	default:
		g.hint(d)
	}
}

func (g *Game) watchCue(d *ebiten.Image) {
	b := g.buttons
	msg := ""
	switch {
	case b.Guard:
		msg = g.key("G", "R") + "    Guard"
	case g.fx.turn > 0:
		msg = "Feather Edge    ·    Early turn"
	case g.World.Player.Swing.Active:
		msg = g.key("J", "Left") + "    Running swing"
	case g.Kit.Action != 0:
		msg = g.binding(g.Kit.Action) + "    " + moveName[g.Kit.Action]
		if g.Kit.Heavy {
			msg = "Down + " + msg
		}
	case !g.World.Player.Grounded:
		msg = g.key("Space", "Bottom") + "    Jump"
	case g.fx.noticeTicks > 0:
		msg = g.fx.notice
	}
	if msg != "" {
		rect(d, 193, 73, 254, 24, panelBlue)
		g.center(d, 320, 76, 15, cream, msg)
	}
}

func (g *Game) hint(d *ebiten.Image) {
	k, f := &g.Kit, &g.fx
	msg, tone := "", cream
	switch {
	case g.neutral:
		msg = "Release the controls"
	case f.rejected > 0 && f.noticeTicks > 0:
		msg, tone = f.notice, coral
	case g.Mode == trial.Catch && g.World.Monsters[0].Removed:
		msg = "Clear"
		if g.Stats.Doubles > 0 {
			msg = "Double hit"
		}
		msg += "    ·    " + g.key("R  Retry      2  Flank", "Start  Retry      L  Next")
		tone = mint
	case k.Weight > 0 && !g.World.Player.Grounded:
		msg, tone = "Weight stored    ·    Land to spend it", lilac
	case k.Weight > 0:
		msg = "Down + skill    ·    Spend weight"
		if g.Mode == trial.Catch {
			msg = "Caught!    Down + " + g.binding(sim.KeelCut) + "    Double cut"
		}
		if g.Mode == trial.Flank && !g.Kit.Opening && k.Cooldown[sim.Deadweight] <= 1 {
			msg = g.key("Down + L   Cut       Down + U   Slam", "Down + Top   or   Down + ZL + Top")
		}
		if g.Mode == trial.Wall && k.Cooldown[sim.Breakwater] <= 1 {
			msg = "Down + " + g.binding(sim.Breakwater) + "    Two blocks"
		}
		tone = lilac
	case f.noticeTicks > 0:
		msg = f.notice
	default:
		if g.Mode <= trial.Wall && g.Stats.Catches == 0 {
			msg = "Watch the claw"
		}
		for i, c := range g.Claws {
			if !c.Warning() || k.Slab > 0 && c.Dir == -k.SlabDir {
				continue
			}
			if g.GuardCue(i) {
				msg, tone = g.key("G", "R")+"    Guard now", mint
				break
			}
			if g.World.Monsters[i].Kind() == level.KindTough && k.GuardReady() && c.Blow(i).Reaches(g.World) {
				msg, tone = "Heavy claw    ·    Guard or use a skill", gold
			}
		}
	}
	if msg != "" {
		rect(d, 156, 47, 328, 26, ink)
		g.center(d, 320, 50, 16, tone, msg)
	}
}

var moveName = [...]string{"", "Keel Cut", "Lift Step", "Breakwater", "Deadweight"}

func (g *Game) hud(d *ebiten.Image) {
	rect(d, 0, 306, 640, 54, ink)
	rect(d, 0, 306, 640, 1, gold)
	p, k := &g.World.Player, &g.Kit
	for i, b := range []struct {
		name           string
		n, limit, tone int
	}{
		{"HP", p.HP, g.World.MaxHP(), coral}, {"MP", p.MP, g.World.Body.MaxMP, sky},
	} {
		y := 308 + i*24
		g.label(d, 10, y, 14, b.tone, b.name)
		g.label(d, 43, y, 14, cream, fmt.Sprintf("%d / %d", b.n, b.limit))
		rect(d, 10, y+17, 98, 4, rail)
		rect(d, 10, y+17, 98*b.n/b.limit, 4, b.tone)
	}
	// The lower meter follows one defence state, never an XP bar.
	key, tip, bar, tone := g.key("G", "R")+"   Guard", "Tap to catch", 94, mint
	switch {
	case k.Weight > 0:
		key = "Weight"
		tip = fmt.Sprintf("%.1f s", float64((k.Weight+5)/6)/10)
		bar = 94 * k.Weight / sim.BallastTicks
		tone = lilac
	case k.Guard > 0:
		tip = "Braced"
		bar = 94 * (sim.GuardLimit - k.Guard) / sim.GuardLimit
	case k.BraceWait > 0:
		tip = "Release"
		bar = 94 * (12 - k.BraceWait) / 12
	case k.Slab > 0:
		tip = fmt.Sprintf("Ward   × %d", k.Slab)
		bar = 94 * k.SlabTicks / 120
	}
	rect(d, 116, 311, 103, 45, panelBlue)
	g.center(d, 167, 313, 15, tone, key)
	g.center(d, 167, 331, 13, cream, tip)
	rect(d, 120, 350, 94, 3, rail)
	rect(d, 120, 350, bar, 3, tone)
	for i := sim.KeelCut; i <= sim.Deadweight; i++ {
		x := 224 + int(i-1)*104
		t, cd := i.Timing(), k.Cooldown[i]
		c, bg, width := gold, panelBlue, 98
		detail := fmt.Sprintf("%d MP", t.Cost)
		switch {
		case k.Opening && i == sim.Deadweight:
			c, detail, width = quietText, "Full kit", 0
		case cd > 0:
			c, detail, width = quietText, fmt.Sprintf("%.1f s", float64((cd+5)/6)/10), 98*(t.Cooldown-cd)/t.Cooldown
		case p.MP < t.Cost:
			c = coral
		case k.Weight > 0:
			c = lilac
		}
		if k.Action == i {
			bg = slate
		}
		rect(d, x, 311, 101, 45, bg)
		g.center(d, x+50, 312, 15, cream, moveName[i])
		size := 13
		if g.pad && i >= sim.Breakwater {
			size = 12
		}
		g.center(d, x+50, 331, size, c, g.binding(i)+"   "+detail)
		rect(d, x+1, 350, width, 2, c)
	}
	if !g.paused && (g.ready || k.Opening) {
		rect(d, 522, 39, 110, 20, ink)
		g.center(d, 577, 41, 13, lilac, g.kitName())
	}
	if g.Mode == trial.Flank && !g.paused {
		name := "Near"
		if g.Late {
			name = "Late"
		}
		rect(d, 8, 39, 109, 20, ink)
		g.center(d, 62, 41, 13, gold, g.key("C", "LS")+"   Rear   "+name)
	}
}

func (g *Game) guide(d *ebiten.Image) {
	plate(d, 35, 39, 570, 260)
	g.label(d, 54, 47, 21, gold, "Vanguard    ·    "+g.kitName())
	if g.standalone {
		g.label(d, 448, 51, 14, mint, g.key("Tab    Resume", "Back    Resume"))
	} else {
		g.label(d, 340, 51, 14, mint, g.key("Tab   Resume     Esc   Return to profile", "Back   Resume     Right   To profile"))
	}
	lines := []string{
		"Move, jump and hold for free swings.",
		"Guard one frontal hit. Time it to store weight for 3 seconds.",
		"Hold Down with a grounded skill to spend the catch.",
		"Cut twice on the nearest target. Step strikes in place.",
		"Ward stops two blows. Deadweight also hits behind you.",
	}
	keys := []string{g.key("A / D    Space    J", "Stick    Btm    Left"), g.key("G    Guard", "R    Guard"), "Down + skill", g.key("L    /    K", "Top    /    Right"), g.key("I    /    U", "ZL + Right / Top")}
	for i, line := range lines {
		g.label(d, 54, 77+20*i, 14, gold, keys[i])
		g.label(d, 186, 77+20*i, 14, cream, line)
	}
	extra := "Equal Pressure restores up to 2 MP. Feather Edge speeds a turn after a running hit."
	if g.Kit.Opening {
		extra = "Try the core three skills. The full kit adds Deadweight and two passives."
	}
	g.center(d, 320, 180, 13, lilac, extra)
	rect(d, 51, 201, 538, 1, rail)
	s := g.Stats
	g.center(d, 320, 205, 14, mint, fmt.Sprintf("%d:%02d     Kills  %d     Damage taken  %d     Defeats  %d     Low MP  %d", s.Ticks/3600, s.Ticks/60%60, s.Kills, s.Damage, s.Defeats, s.Denials))
	g.center(d, 320, 223, 13, mint, fmt.Sprintf("Blocks  %d     Catches  %d     Doubles  %d     Rear hits  %d     MP back  %d     Turns  %d", s.Blocks, s.Catches, s.Doubles, s.Waves, s.Refunds, s.Turns))
	g.center(d, 320, 245, 14, cream, g.key("1–5   Drills      R   Retry      E   Watch      F   Kit      C   Rear timing", "L   Next      Start   Retry      RS   Watch      Up   Kit      LS   Rear timing"))
	music, fx := "On", "On"
	if g.noScore || g.quiet {
		music = "Off"
	}
	if g.quiet {
		fx = "Off"
	}
	g.center(d, 320, 266, 14, quietText, fmt.Sprintf("M   Sound %s       B   Music %s       V   Effects %d%%", fx, music, g.effectLevel()))
}

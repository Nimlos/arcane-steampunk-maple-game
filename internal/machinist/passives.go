package machinist

import (
	"arcanesteampunk/internal/machinist/trial"

	"github.com/hajimehoshi/ebiten/v2"
)

const (
	passiveLead   = 30
	passiveSteps  = 118
	passiveResult = 60
)

func (g *Game) copperVersion() string {
	if g.newCopper {
		return "B   Returning spark"
	}
	return "A   Original"
}

func (g *Game) glassVersion() string {
	if g.Kit.EnhancedGlass {
		return "B   Hold + push"
	}
	return "A   Original"
}

func (g *Game) passiveHeader(d *ebiten.Image) {
	version := g.copperVersion()
	if g.Mode == trial.Glass {
		version = g.glassVersion()
	}
	for i, name := range []string{"7   Copper Dividend", "8   Bubble Glass"} {
		x, color := 127+i*165, cream
		if g.Mode == trial.Copper+trial.Mode(i) {
			color = gold
			rect(d, x-9, 4, 150, 26, panel)
			rect(d, x-9, 30, 150, 3, gold)
		}
		if g.onPad {
			name = name[4:]
		}
		g.label(d, x, 7, 15, color, name)
	}
	g.label(d, 452, 8, 14, cream, g.control("1–6   Drills", "LB   Next"))
	rect(d, 72, 44, 496, 29, ink)
	rect(d, 72, 44, 166, 29, panel)
	g.label(d, 84, 49, 15, gold, version)
	g.label(d, 252, 50, 14, mint, g.control("C   Compare       E   Replay       R   Try it", "LT + Left   Compare    RS   Replay    Start   Try"))
}

func (g *Game) passiveHint() string {
	if g.Mode == trial.Copper {
		return g.control("L   Catch both     ·     I   Throw at 6 MP", "Top   Catch both     ·     LT + Right   Throw at 6 MP")
	}
	return g.control("Run right + L     ·     Hold G during the throw", "Run right + Top     ·     Hold RB during the throw")
}

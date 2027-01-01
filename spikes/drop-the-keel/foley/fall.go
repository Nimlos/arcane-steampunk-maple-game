package foley

import (
	"math"
	"math/rand/v2"
)

// Fall lifts Deadweight on commitment. The blade turns flat on tick 9
// and drives the air down. Leave nine ms for Quake to own floor contact.
func Fall(take int) []float64 {
	out := make([]float64, 224*quakeMS)
	rng := rand.New(rand.NewPCG(719, [...]uint64{1, 2, 3}[take]))
	turn := [...]float64{0, -3, 3}[take]
	tune := [...]float64{1, 1.04, .96}[take]
	var thrust, current, spinePhase, bevelPhase float64
	var lung, rib, hollow, foam, spine, lip, grit keelBand
	for i := range out {
		t := float64(i) / quakeMS
		a, b, c := 2*rng.Float64()-1, 2*rng.Float64()-1, 2*rng.Float64()-1
		lift := keelRamp(t, 0, 17) - keelRamp(t, 40+turn, 126)
		heave := keelRamp(t, 64+turn, 176+turn) - keelRamp(t, 194+turn, 224)
		edge := keelWindow(t, 87, 152+turn, 214)
		draw := keelRamp(t, 7, 95+turn)
		plunge := keelRamp(t, 97+turn, 203)

		// Air displaced by the flat. The narrow throat follows the deeper
		// resonance down and carries it on a small speaker.
		low := lung.filter(a, tune*(82+99*draw-96*plunge), 3)
		mid := rib.filter(b, tune*(194+374*draw-350*plunge), 10)
		body := (.48*math.Tanh(low) + .48*math.Tanh(mid)) * (.76*lift + 1.51*heave)
		wake := hollow.filter(a, tune*(376+671*draw-573*plunge), 8)
		air := foam.filter(c, 1350+820*draw-1560*plunge, 1)
		flow := (.255*wake + .16*air) * (.8*lift + edge)
		thrust += .133 * (body + flow - thrust)
		current += .172 * (thrust - current)

		// Strain at the grip excites the same steel modes that Quake hits.
		bend := 1 + .072*draw - .169*plunge
		flat := spine.filter(b, 641*bend, 19)
		bevel := lip.filter(c, 1823*bend, 31)
		bright := grit.filter(a, 3170*bend, 32)
		spinePhase += 2 * math.Pi * 641 * bend / keelRate
		bevelPhase += 2 * math.Pi * 1823 * bend / keelRate
		drawSteel := (.12*math.Sin(spinePhase+.27*flat) + .069*math.Sin(bevelPhase+.14*air)) * keelWindow(t, 12+turn, 123, 192)
		ring := (.086*flat+.081*bevel+.041*bright)*(.44*lift+edge) + drawSteel
		out[i] = (current + ring) * keelRamp(224-t, 0, 8)
	}
	return quakeFinish(out)
}

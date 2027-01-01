package foley

import (
	"math"
	"math/rand/v2"
)

const quakeMS = 48 // mono samples per millisecond at 48 kHz

// Fall starts when Deadweight is accepted. Leave a breath before the blade
// reaches the floor on tick 14, even if the cast hits no creatures.
func Fall() []float64 {
	out := make([]float64, 224*quakeMS)
	rng := rand.New(rand.NewPCG(719, 83))

	// Liquid spits out through the lift pipes. The smaller pockets let go last.
	quakeRush(out, rng, 0, 45, 122, 760, 2130, 3.2, .095)
	quakeRush(out, rng, 19, 75, 135, 3200, 1170, 1.3, .11)
	for i, t := range [...]float64{14, 31, 49, 61, 70, 77, 82} {
		hz := 712 + float64(i)*161 + rng.Float64()*120
		quakeMode(out, t, hz, -.29*hz, 8, .14)
	}

	// The blade tips over, presents its whole face, then squeezes the last
	// cushion of air out from under it. Save all the flex for contact.
	quakeRush(out, rng, 72, 152, 204, 1190, 375, 1.4, .21)
	quakeRush(out, rng, 80, 183, 223, 630, 137, .87, .33)
	quakeRush(out, rng, 146, 200, 224, 246, 93, 1.75, .26)
	quakeRush(out, rng, 164, 198, 219, 825, 2140, .85, .12)
	return quakeFinish(out)
}

// Quake plays once on floor contact. Rotate takes 0–2 on impact. The stored
// catch lifts a second row at the same instant, with no second blade strike.
func Quake(take int, heavy bool) []float64 {
	out := make([]float64, 384*quakeMS)
	strike := rand.New(rand.NewPCG(719, 14))

	// Broad steel. The lip bites first and the loaded blade flexes flat.
	quakeRush(out, strike, 0, .64, 9, 4200, 920, 1, .51)
	quakeRush(out, strike, .3, 2.4, 17, 2140, 640, 1.9, .32)
	quakeMode(out, 0, 3170, 84, 6, .18)
	quakeMode(out, .18, 1823, 56, 15, -.23)
	quakeMode(out, .4, 1072, 32, 28, .23)
	quakeMode(out, .6, 641, 21, 33, -.22)
	quakeMode(out, 1.1, 324, 18, 55, .28)
	quakeMode(out, 1.6, 116, 35, 54, .38)

	// The pressure wave lags the edge. Reinforce the low mids for small
	// speakers while leaving the first scrape of the target's shell clear.
	quakeMode(out, 3, 65, 49, 84, .64)
	quakeMode(out, 4, 203, 54, 57, .25)
	quakeRush(out, strike, 10, 58, 263, 140, 62, 1.9, .31)
	quakeRush(out, strike, 20, 70, 225, 344, 153, 1.5, .16)
	quakeRush(out, strike, 0, 6, 32, 546, 331, 3, .25)
	quakeMode(out, 1, 396, 68, 17, .30)

	quakeRow(out, rand.New(rand.NewPCG(97, uint64(take))), false)
	if heavy {
		quakeMode(out, 1, 152, -16, 29, .20)
		quakeRush(out, strike, 0, 121, 299, 173, 722, 5.2, .15)
		quakeRow(out, rand.New(rand.NewPCG(211, uint64(take))), true)
	}
	return quakeFinish(out)
}

// Paving stones peel up in a rolling cluster. Each stone dislodges smaller,
// drier chips as it settles. The returning row runs up in pitch underneath.
func quakeRow(out []float64, rng *rand.Rand, rear bool) {
	for i, t := range [...]float64{29, 58, 97, 146, 201, 268} {
		n := float64(i)
		hz := 369 - n*41
		if rear {
			hz = 179 + n*61
		}
		hz *= .92 + .16*rng.Float64()
		t += (1 + n) * rng.Float64() * 2.4
		force := .30 - .037*n
		quakeRush(out, rng, t, t+6, t+32, hz*1.35, hz*.78, 3, force)
		quakeMode(out, t+1, hz, .17*hz, 17, force)
		for range 4 {
			chip := t + 3 + 54*rng.Float64()
			pitch := 810 + 1840*rng.Float64()
			quakeRush(out, rng, chip, chip+.67, chip+12, pitch, pitch*.49, 2.1, force*.28)
			quakeMode(out, chip, pitch*.69, 0, 4, force*.20)
		}
	}
}

// One damped resonance, relaxing from hz+bend to hz as pressure drops.
// All timings are milliseconds.
func quakeMode(out []float64, start, hz, bend, decay, gain float64) {
	phase := 0.
	fall := math.Exp(-1 / (decay * quakeMS))
	amp := 1.
	for i := int(start * quakeMS); i < len(out) && amp > .001; i++ {
		out[i] += gain * amp * math.Sin(phase)
		phase += 2 * math.Pi * (hz + bend*amp*amp*amp) / (1000 * quakeMS)
		amp *= fall
	}
}

// Moving band of noise. Scale by bandwidth so the low end keeps its weight.
func quakeRush(out []float64, rng *rand.Rand, start, crest, end, from, to, q, gain float64) {
	var x1, x2, y1, y2 float64
	for i := int(start * quakeMS); i < len(out) && i < int(end*quakeMS); i++ {
		t := float64(i) / quakeMS
		hz := from + (to-from)*(t-start)/(end-start)
		s, c := math.Sincos(2 * math.Pi * hz / (1000 * quakeMS))
		k := s / (2*q + s)
		x := 2*rng.Float64() - 1
		y := math.Sqrt(3*k)*(x-x2) + 2*c*(1-k)*y1 + (2*k-1)*y2
		x1, x2, y1, y2 = x, x1, y, y1
		env := min((t-start)/(crest-start), (end-t)/(end-crest))
		out[i] += gain * y * (.5 - .5*math.Cos(math.Pi*env))
	}
}

func quakeFinish(out []float64) []float64 {
	var dc, peak float64
	for i, x := range out {
		x = math.Tanh(x)
		dc += .003 * (x - dc)
		out[i] = (x - dc) * min(1, float64(len(out)-1-i)/(18*quakeMS))
		peak = max(peak, math.Abs(out[i]))
	}
	for i := range out {
		out[i] *= .54 / peak
	}
	return out
}

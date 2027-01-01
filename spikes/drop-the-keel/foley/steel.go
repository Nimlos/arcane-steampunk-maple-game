package foley

import (
	"math"
	"math/rand/v2"
)

// Flex sounds once per connected stroke. The claw supplies the crunch.
// Keep the first few milliseconds for steel, then let its spine carry the load.
func Flex(take int, heavy bool) []float64 {
	rng := rand.New(rand.NewPCG(53827, uint64(take)))
	tune := [...]float64{1, .982, 1.024}[take]
	drag := [...]float64{1, 1.08, .93}[take]
	load := 1.
	// Trim each take to the K-weighted energy of its predecessor.
	drive := [...]float64{1.018, 1.016, 1.005}[take]
	if heavy {
		load = 1.2
		drive = [...]float64{1.052, 1.025, 1.019}[take]
		tune *= .88
		drag *= 1.1
	}
	out := make([]float64, 210*keelRate/1000)

	// A shock runs along the bevel before the broader, slower waves in
	// the slab arrive. The load bends them down and then comes off again.
	for _, m := range [...]struct{ hz, lag, decay, gain float64 }{
		{108, 1.8, 47, .55 * load}, {280, 1.1, 47, .40}, {309, .9, 40, -.28},
		{552, .6, 47, .25}, {929, .4, 55, -.26}, {1427, .15, 41, .21},
		{1976, .1, 52, -.24}, {2021, .05, 29, -.17}, {2784, .03, 26, .18}, {4221, 0, 13, -.15},
	} {
		hz := tune * m.hz
		gain := m.gain
		decay := math.Exp(-1000 / (keelRate * m.decay))
		phase := 0.
		for i := int(m.lag * keelRate / 1000); i < len(out); i++ {
			t := float64(i) * 1000 / keelRate
			bend := 1 + .028*keelRamp(t, 0, 32*drag) - .013*keelRamp(t, 38*drag, 75*drag)
			phase += 2 * math.Pi * hz / (keelRate * bend)
			out[i] += gain * math.Sin(phase)
			gain *= decay
		}
	}

	// A short, irregular rake across the edge. Higher friction dies away
	// first, leaving a slower shudder audible under the shell response.
	var burr, edge, flat, spine keelBand

	// The bearing point travels up the cutting edge. A pair of narrow,
	// inharmonic bands catch on the changing grain and die off together
	// just ahead of the second stroke.
	var rail, lip, tear keelBand
	travel := [...]float64{1, 1.14, .91}[take]
	rasp := [...]float64{1.07, .95, 1}[take]
	for i := range out {
		t := float64(i) * 1000 / keelRate
		x := 2*rng.Float64() - 1
		y := 2*rng.Float64() - 1
		slip := keelRamp(t, 2, 63*drag)
		shear := burr.filter(x, 4970-2330*slip, 1.45)
		scrape := edge.filter(x, (2630-1170*slip)*tune, 5)
		flex := flat.filter(y, (478-190*slip)*tune, 3.8)
		bend := spine.filter(y, (178-69*slip)*tune, 2.1)
		draw := keelRamp(t, 9, 92*travel)
		dragHz := (2720 - 600*draw) * (1 + .11*keelWindow(t, 29, 53*travel, 86*travel))
		rip := tear.filter(x, (3510-1810*keelRamp(t, 0, 87*travel))*tune, 11)
		high := lip.filter(x, dragHz*tune, 56)
		low := rail.filter(x, (1570+195*draw)*tune, 69)
		pressure := 1 + .19*math.Tanh(flex) + .18*math.Tanh(bend)
		tension := pressure * keelWindow(t, 11, 84, 153)
		skid := keelWindow(t, 1.5, 12*travel, 128)
		bite := keelWindow(t, 0, .4, 7)
		pull := keelWindow(t, .2, 4, 46*drag)
		roll := keelWindow(t, 1.5, 26, 125*drag)
		out[i] = out[i]*keelRamp(t, 0, .22) +
			1.1*shear*bite + (.09*shear+.12*scrape)*pull +
			.09*rip*skid + rasp*(.106*low+.118*high)*tension +
			(.245*flex+.29*load*bend)*roll
	}
	return keelFinish(out, drive)
}

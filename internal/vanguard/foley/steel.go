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
	if heavy {
		load = 1.08
		tune *= .93
		drag *= 1.1
	}
	out := make([]float64, 210*keelRate/1000)

	// A shock runs along the bevel before the broader, slower waves in
	// the slab arrive. The load bends them down and then comes off again.
	for _, m := range [...]struct{ hz, lag, decay, gain float64 }{
		{252, .95, 55, .205}, {417, .73, 42, -.163},
		{556, .65, 53, .24}, {896, .4, 68, -.194}, {1387, .15, 57, .146},
		{1976, .1, 34, -.22}, {2098, .05, 25, -.19}, {2784, .03, 26, .18}, {4221, 0, 13, -.15},
	} {
		hz := tune * m.hz
		gain := m.gain
		decay := math.Exp(-1000 / (keelRate * m.decay))
		phase := 0.
		for i := int(m.lag * keelRate / 1000); i < len(out); i++ {
			t := float64(i) * 1000 / keelRate
			bend := 1 + .028*keelRamp(t, 0, 29*drag) - .013*keelRamp(t, 38*drag, 75*drag)
			phase += 2 * math.Pi * hz / (keelRate * bend)
			out[i] += gain * math.Sin(phase)
			gain *= decay
		}
	}

	// A short, irregular rake across the edge. Higher friction dies away
	// first, leaving a slower shudder audible under the shell response.
	var burr, edge, flat, spine, rail, lip, tear keelBand
	var grain, rasping, seam keelBand
	var slab, neck, shoulder, hilt float64
	var smooth, dc float64
	step := 2 * math.Pi * tune / keelRate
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

		// Two narrow bands follow the bearing point along the edge.
		draw := keelRamp(t, 9, 92*travel)
		dragHz := (2720 - 600*draw) * (1 + .11*keelWindow(t, 29, 53*travel, 86*travel))
		rip := tear.filter(x, (3510-1810*keelRamp(t, 0, 87*travel))*tune, 11)
		high := lip.filter(x, dragHz*tune, 56)
		low := rail.filter(x, (1570+195*draw)*tune, 69)
		pressure := 1 + .19*math.Tanh(flex) + .18*math.Tanh(bend)
		tension := pressure * keelWindow(t, .7, 15, 63)
		skid := keelWindow(t, .8, 8*travel, 67)
		bite := keelWindow(t, 0, .4, 10.5)
		pull := keelWindow(t, .2, 4, 32*drag)

		// Shift the pressure from the cutting edge to the hilt. The
		// lowest vibrations take longer to arrive than the bright scrape.
		strain := keelRamp(t, 4, 69*drag)
		ease := keelRamp(t, 61*drag, 135*travel)
		grind := grain.filter(x, (550-211*strain-98*ease)*tune, 5)
		slab += step * (154 - 44*strain - 27*ease + 14*math.Tanh(bend))
		neck += step * (381 - 94*strain - 31*ease + 36*math.Tanh(flex))
		shoulder += step * (471 - 58*strain - 72*ease + 37*math.Tanh(grind))
		hilt += step * (259 - 68*strain - 40*ease + 19*math.Tanh(grind))
		bass := .303*math.Sin(slab) + .226*math.Sin(hilt) + .158*bend
		body := .27*math.Sin(neck) - .188*math.Sin(shoulder) + .245*grind + .227*flex
		// Limit the two registers separately so the slower oscillation
		// can't swallow the mids. Let go before the 167 ms return.
		recoil := .575*math.Tanh(1.85*bass*load) + .628*math.Tanh(1.9*body)
		weight := keelRamp(t, 3, 26) * (1 - .23*keelRamp(t, 29, 79) - .77*keelRamp(t, 113, 166))

		// Friction makes the steel chatter in time with the slower waves.
		grit := (.018*scrape + .009*shear) * (.92 + .4*math.Tanh(flex)) * keelWindow(t, 1.5, 31*drag, 151)
		ringing := rasping.filter(y, (1170-268*strain+70*ease)*tune, 28)
		ringing += .85 * seam.filter(x, (762-212*strain+64*ease)*tune, 31)
		chatter := (.88 + .26*math.Sin(slab) + .19*math.Tanh(flex)) * keelWindow(t, 4, 61, 155)

		cut := 1.05*shear*bite + (.086*shear+.14*scrape)*pull
		dragEdge := .061*rip*skid + rasp*(.076*low+.093*high)*tension
		// Keep headroom for the shell that starts on this same tick.
		steel := out[i]*keelRamp(t, 0, .22) + cut + dragEdge +
			.081*ringing*chatter + grit + recoil*weight
		smooth += .51 * (steel - smooth)
		dc += .008 * (smooth - dc)
		fade := min(1, float64(len(out)-1-i)/480)
		out[i] = .58 * math.Tanh(smooth-dc) * fade
	}
	return out
}

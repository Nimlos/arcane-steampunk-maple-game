package foley

import "math/rand/v2"

// Fall carries Deadweight from the first lift to just shy of the ground.
// Rotate takes 0–2 on acceptance. Quake owns the impact at tick 14.
func Fall(take int) []float64 {
	out := make([]float64, 224*quakeMS)
	rng := rand.New(rand.NewPCG(719, [...]uint64{15, 135, 147}[take]))
	turn := [...]float64{0, -2, 2}[take]
	shape := [...]float64{1, 1.035, .97}[take]
	var pressure float64
	var pipe, vent, body, wave, edge, spine, lip, rim keelBand
	for i := range out {
		t := float64(i) / quakeMS
		draw := keelRamp(t, 3, 118)
		pass := keelRamp(t, 132+turn, 211+turn)
		wind := 2*rng.Float64() - 1
		air := 2*rng.Float64() - 1

		// Pressure drains from the glass down to the boots as she plants.
		drain := pipe.filter(wind, 900-612*draw, 5-2*draw)
		hiss := vent.filter(air, 2130-1280*draw, 1.4)
		lift := (.121*drain + .059*hiss) * keelWindow(t, 0, 30+turn, 145)

		// Let the upper edge pass first. The broad face follows through
		// the shoulder on tick 9, pushing a deeper wave ahead of the floor.
		shear := edge.filter(wind, shape*(680+560*draw-1000*pass), 1.05)
		bow := body.filter(air, shape*(446-217*pass), 2.6)
		wake := wave.filter(wind, shape*(223-123*pass), 1.97)
		rush := .16 * shear * keelWindow(t, 71, 146+turn, 200)
		rush += .46 * bow * keelWindow(t, 78, 177+turn, 222)
		rush += .36 * wake * keelWindow(t, 103, 189+turn, 224)
		pressure += (.134 - .067*pass) * (rush - pressure)

		// Turbulence sings along the same steel that will hit the floor.
		bend := 1.04 - .09*pass
		steel := spine.filter(wind, 641*bend, 23)
		bevel := lip.filter(wind, 1823*bend, 29)
		glint := rim.filter(air, 3170*bend, 32)
		ring := (.074*steel + .071*bevel) * keelWindow(t, 22, 136+turn, 203)
		ring += .052 * glint * keelWindow(t, 78, 147+turn, 192)
		out[i] = lift + pressure + ring
	}
	return quakeFinish(out)
}

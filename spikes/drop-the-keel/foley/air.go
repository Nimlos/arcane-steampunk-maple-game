package foley

import (
	"math"
	"math/rand/v2"
)

// Swing starts on the accepted command. Both draws cross on tick eight.
// Drain the loaded stroke sooner to clear the lift into its second cut.
func Swing(take int, heavy bool) []float64 {
	if heavy {
		return bladeAir(take, 8, 234, .844, 1.08, 7)
	}
	return bladeAir(take, 8, 308, 1, 1, 2)
}

// Return starts five ticks before the second contact. The blade is already
// moving. Its shorter approach passes closer, with a deeper wake.
func Return(take int) []float64 {
	return bladeAir(take, 5, 217, .89, 1.15, 127)
}

// Thrust leads with the point. Keep the thinner slipstream trailing the dash.
// A planted thrust turns more of the blade broadside.
func Thrust(take int, heavy bool) []float64 {
	if heavy {
		return bladeAir(take, 5, 244, .91, .91, 34)
	}
	return bladeAir(take, 3, 242, 1.09, .79, 35)
}

// The steel moving through air, heard even on a complete miss. Takes 0–2
// are mono at 48 kHz. Only the contact voice bows the steel against a shell.
func bladeAir(take, ticks, length int, pitch, breadth float64, seed uint64) []float64 {
	rng := rand.New(rand.NewPCG(seed, uint64(take)))
	pitch *= [...]float64{1, .965, 1.036}[take]
	cross := float64(ticks) * 1000 / 60
	crest := cross - min(19, cross*.244) + [...]float64{0, -2, 2}[take]
	end := float64(length)
	out := make([]float64, length*keelRate/1000)
	var bleed, lip, flank, plume, nose, wake, film, body, air1, air2, air3, air4 keelBand
	var low, dc, phase, fine, rumble, spine, seam, bevel float64
	force := .391 + .112*keelRamp(8-float64(ticks), 1.5, 5)
	for i := range out {
		t := float64(i) * 1000 / keelRate
		distance := keelRamp(t, .48*crest, end-8)
		pull := keelRamp(t, 0, .78*crest)
		arc := keelRamp(t, .65*crest, cross+39)
		lift := keelWindow(t, 0, .245*crest, .93*crest)
		rush := keelWindow(t, .1*crest, crest-5, cross+10)
		front := keelWindow(t, .24*crest, crest+1, cross+19)
		trail := keelWindow(t, crest-5, cross+(end-cross)*.24, end)
		far := keelWindow(t, 0, .76*crest, end)
		air := 2*rng.Float64() - 1
		grit := 2*rng.Float64() - 1
		spray := 2*rng.Float64() - 1
		fine += .014 * (air - fine)
		rumble += .004 * (grit - rumble)

		// Narrow, pressurised intake giving way to turbulent sheets on both faces.
		hiss := bleed.filter(air, 2480-960*pull, 2)
		slice := lip.filter(grit, 2605+1390*pull-3330*distance, .86)
		wind := flank.filter(spray, 919+540*pull-1016*arc, .91)
		sweep := plume.filter(spray, pitch*(797+837*pull-1149*distance), 5.5)

		// The leading vortex pushes close, then drops past the ear. Keep its
		// rough second mode out in front of the wake on smaller speakers.
		f := pitch * (170 + 43*pull - 140*arc)
		phase += 2 * math.Pi * f * (1 + .87*fine + 1.39*rumble) / keelRate
		draft := nose.filter(spray, 1.14*f, 1.67)
		drag := wake.filter(air, pitch*(333-174*arc), 2.6)
		swell := body.filter(grit, pitch*(434-212*arc), 1.16)
		whistle := film.filter(grit, pitch*(1310-912*distance), 23)
		curl := math.Sin(phase+.19*drag) + .75*math.Sin(phase*1.94+.49*draft) + .22*math.Sin(phase*3.1+.64*swell)

		// The broad face spins away as the lip comes through. Let the steel
		// and a little of its slipstream hiss on past the contact.
		dip := (.7 + .3*pitch) * (1.055 - .385*distance)
		rad := 2 * math.Pi * dip / keelRate
		spine += 641 * rad * (1 + .087*fine)
		seam += 1823 * rad * (1 + .122*rumble)
		bevel += 3170 * rad * (1 + .052*fine)
		ring := .157*math.Sin(spine+.34*drag) + .159*math.Sin(seam+.21*wind) + .112*math.Sin(bevel+.23*slice)
		glow := .108*air1.filter(air, 576*dip, 22) + .081*air2.filter(grit, 1237*dip, 56)
		rasp := .101*air3.filter(spray, 2457*dip, 61) + .052*air4.filter(air, 4090*dip, 87)

		intake := (.139*hiss + .194*wind + .184*whistle + .115*sweep + 1.41*rasp + .89*ring + .15*swell) * lift
		edge := (.128*slice + .163*wind + .098*sweep + .894*rasp + .79*ring) * rush
		mass := (.384*draft + .393*drag + .249*swell + 1.19*curl) * front * breadth
		airfoil := (.427*drag + .25*swell + .359*draft + .427*curl + .105*wind + .124*slice + .089*sweep + .93*glow + .91*ring) * trail
		shimmer := (.84*glow + .82*rasp + .89*ring + .157*whistle + .091*wind + .186*curl) * far
		x := (intake + edge + mass + airfoil + shimmer) * (1 - .297*keelWindow(t, cross-11, cross+6, cross+29))
		low += .52 * (x - low)
		dc += .0053 * (low - dc)
		out[i] = .64 * math.Tanh(force*(low-dc)) * min(1, float64(len(out)-1-i)/480)
	}
	return out
}

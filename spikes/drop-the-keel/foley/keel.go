package foley

import (
	"math"
	"math/rand/v2"
)

const keelRate = 48000

// Swing renders a Keel Cut at command acceptance, including a complete miss.
// Takes 0–2 are mono at 48 kHz. For the quicker return stroke start 50 ms
// into a fresh heavy take, five ticks before contact, with a short fade-in.
func Swing(take int, heavy bool) []float64 {
	rng := rand.New(rand.NewPCG(33791, uint64(take)))
	colour := [...]float64{1, .956, 1.039}[take]
	turn := [...]float64{0, 4, -3}[take]
	length := [...]int{294, 305, 286}[take]
	load := 1.0
	if heavy {
		load = .78
		length -= 48
	}

	out := make([]float64, length*keelRate/1000)
	var lift, edge, belly, wake keelBand
	for i := range out {
		t := float64(i) * 1000 / keelRate
		rise := keelRamp(t, 3, 83+turn)
		fall := keelRamp(t, 78+turn, 161+turn)
		curl := keelRamp(t, 167, float64(length)-25)
		air := 2*rng.Float64() - 1
		trail := 2*rng.Float64() - 1

		// The liquid escaping the blade draws the air up into a narrow
		// whistle. The whistle loses focus as the edge turns broadside.
		whistle := lift.filter(air, colour*(610+515*rise-703*fall), 12-10*fall)
		hiss := edge.filter(air, colour*(1450+1390*rise-2140*fall), 1.32)
		drain := .32 * whistle * keelWindow(t, 0, 66+turn, 119+turn)
		rush := .36 * hiss * keelWindow(t, 38, 97+turn, 143)

		// Shift the weight down through the low mids. A pocket of quiet
		// at tick eight gives the flex and the struck creature room.
		vortex := belly.filter(trail, load*colour*(405+195*rise-430*fall+295*curl), 2.4-1.42*fall)
		wind := wake.filter(air, load*(292-141*fall+67*curl), 1.45)
		drop := .83 * vortex * keelWindow(t, 45, 108+turn, 155)
		swell := .48 * wind * keelWindow(t, 68, 109+turn, 179)
		tail := (.19*wind + .13*vortex) * keelWindow(t, 128, 174+turn, float64(length))
		out[i] = drain + rush + drop + swell + tail
	}
	return keelFinish(out, .60)
}

// Flex renders the steel under resistance. Play once per connected stroke
// alongside the creature's own reaction. Takes 0–2 are mono at 48 kHz.
func Flex(take int, heavy bool) []float64 {
	rng := rand.New(rand.NewPCG(53827, uint64(take)))
	tune := [...]float64{1, .982, 1.024}[take]
	release := [...]float64{1, 1.08, .93}[take]
	if heavy {
		tune *= .83
		release *= 1.13
	}
	out := make([]float64, 210*keelRate/1000)
	// The spine bows, then unloads. The higher, inharmonic modes of
	// the edge die out first, ahead of the second scrape of the shell.
	for _, mode := range [...]struct{ hz, decay, gain float64 }{
		{302, 37, .82}, {837, 26, .48}, {1657, 17, .41},
		{2692, 9, .34}, {4068, 6, .24},
	} {
		phase := rng.Float64() * math.Pi
		for i := range out {
			t := float64(i) * 1000 / keelRate
			bend := 1 - .103*keelRamp(t, 1, 22) + .043*keelRamp(t, 24, 55)
			phase += 2 * math.Pi * mode.hz * tune * bend / keelRate
			out[i] += mode.gain * math.Sin(phase) * math.Exp(-t/(mode.decay*release))
		}
	}
	var bite, drag keelBand
	for i := range out {
		t := float64(i) * 1000 / keelRate
		grain := 2*rng.Float64() - 1
		edge := bite.filter(grain, 3450*tune, 1.45)
		pull := drag.filter(grain, 418*tune, 2.35)
		out[i] = out[i]*keelRamp(t, 0, 1.8) +
			.37*edge*keelWindow(t, 0, 3, 19*release) +
			.40*pull*keelWindow(t, 2, 12, 72*release)
	}
	return keelFinish(out, .68)
}

func keelRamp(t, a, b float64) float64 {
	x := max(0, min(1, (t-a)/(b-a)))
	return x * x * (3 - 2*x)
}

func keelWindow(t, start, peak, end float64) float64 {
	return keelRamp(t, start, peak) - keelRamp(t, peak, end)
}

// Band-pass with bandwidth compensation for a uniform noise source.
type keelBand struct{ x1, x2, y1, y2 float64 }

func (b *keelBand) filter(x, hz, q float64) float64 {
	s, c := math.Sincos(2 * math.Pi * hz / keelRate)
	k := s / (2*q + s)
	y := math.Sqrt(3*k)*(x-b.x2) + 2*c*(1-k)*b.y1 + (2*k-1)*b.y2
	b.x2, b.x1 = b.x1, x
	b.y2, b.y1 = b.y1, y
	return y
}

func keelFinish(out []float64, drive float64) []float64 {
	var low, dc float64
	for i, x := range out {
		low += .51 * (x - low)
		dc += .008 * (low - dc)
		fade := min(1, float64(len(out)-1-i)/480)
		out[i] = .54 * math.Tanh(drive*(low-dc)) * fade
	}
	return out
}

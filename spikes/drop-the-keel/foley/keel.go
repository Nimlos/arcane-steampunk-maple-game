package foley

import "math"

const keelRate = 48000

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

package foley

import (
	"math"
	"math/rand/v2"
)

// Render the mono one-shots once at load time. The guard has no sustain.
const ballastRate = 48000

// A damped resonator lets the pressure noise follow the moving liquid.
type ballastFilter struct{ low, band float64 }

func (f *ballastFilter) pass(x, hz, damping float64) float64 {
	step := 2 * math.Sin(math.Pi*hz/ballastRate)
	f.low += step * f.band
	f.band += step * (x - f.low - damping*f.band)
	return f.band
}

// Brace drains lift down the hose on a fresh guard. It never implies contact.
func Brace() []float64 {
	pcm := make([]float64, ballastRate*220/1000)
	rng := rand.New(rand.NewPCG(11, 408))
	var hose, throat ballastFilter
	for i := range pcm {
		t := float64(i) / ballastRate
		air := rng.Float64()*2 - 1
		rush := hose.pass(air, 1950-6200*t, .68)
		liquid := throat.pass(air, 540-1350*t, .16)
		whistle := math.Sin(2 * math.Pi * t * (915 + 1580*t))
		env := (1 - math.Exp(-t/.015)) * math.Exp(-t/.098)
		pcm[i] = env * (.18*rush + .15*liquid + .024*whistle)
	}
	// Small, upward chirps pass through the narrowing tube in uneven groups.
	for _, ms := range [...]int{13, 30, 39, 68, 87, 94, 122} {
		hz := 380 + 490*rng.Float64()
		tail := pcm[ms*ballastRate/1000:]
		for i := range tail {
			t := float64(i) / ballastRate
			tail[i] += .053 * (1 - math.Exp(-t/.002)) * math.Exp(-t/.012) *
				math.Sin(2*math.Pi*hz*t*(1+12*t))
		}
	}
	return ballastFade(pcm)
}

// Block closes the latch on the confirmed impact. Rotate takes 0–2 on
// contact. A perfect catch stores the load in one continuous brass ring.
func Block(take int, perfect bool) []float64 {
	pcm := make([]float64, ballastRate*260/1000)
	rng := rand.New(rand.NewPCG(73, uint64(take)))
	flex := [...]float64{1, .966, 1.029}[take]
	var latch, strain ballastFilter
	for i := range pcm {
		t := float64(i) / ballastRate
		noise := rng.Float64()*2 - 1
		edge := latch.pass(noise, 3570, .66)
		grip := strain.pass(noise, (685-1250*t)*flex, .45)
		// Inharmonic bolt and jaw modes close first. The casing bends
		// down into the boot, still audible above a small speaker's bass cut.
		phase := 2 * math.Pi * t
		click := .23*math.Exp(-t/.008)*edge +
			.10*math.Exp(-t/.014)*math.Sin(phase*2425) +
			.075*math.Exp(-t/.025)*math.Sin(phase*1433*flex)
		bend := 2 * math.Pi * flex * (239*t + 1.7*(1-math.Exp(-t/.021)))
		load := (1 - math.Exp(-t/.004)) * math.Exp(-t/(.047*flex))
		body := load * (.22*math.Sin(bend) + .09*math.Sin(bend*2.39) + .27*grip)
		if perfect {
			// Pressure opens the brass resonance without another attack.
			brass := 2 * math.Pi * (139*t - .60*(1-math.Exp(-t/.022)))
			rise := (1 - math.Exp(-t/.018)) * math.Exp(-t/.068)
			body += rise * (.19*math.Sin(brass) + .13*math.Sin(2*brass) +
				.095*math.Sin(4.01*brass) + .075*math.Sin(8.08*brass) +
				.043*math.Sin(12.19*brass))
		}
		pcm[i] = .54 * math.Tanh((click+body)/.54)
	}
	return ballastFade(pcm)
}

// Vent returns lift to the blade only when the stored catch expires.
func Vent() []float64 {
	pcm := make([]float64, ballastRate*235/1000)
	rng := rand.New(rand.NewPCG(23, 91))
	var valve, lift ballastFilter
	for i := range pcm {
		t := float64(i) / ballastRate
		air := rng.Float64()*2 - 1
		hiss := valve.pass(air, 2180+6800*t, .74)
		wisp := lift.pass(air, 780+3050*t, .12)
		env := (1 - math.Exp(-t/.009)) * math.Exp(-t/.070)
		pcm[i] = env * (.127*hiss + .061*wisp)
	}
	return ballastFade(pcm)
}

func ballastFade(pcm []float64) []float64 {
	// Keep the latch precise with a quarter-millisecond onset and let
	// each pressure tail reach silence over the last 25 ms.
	for i := range pcm {
		pcm[i] *= min(1, float64(i)/12, float64(len(pcm)-1-i)/1200)
	}
	return pcm
}

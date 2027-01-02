package foley

import (
	"math"
	"slices"
	"testing"

	"arcanesteampunk/internal/sim"
)

func TestSwordTakes(t *testing.T) {
	const tick = keelRate / sim.TicksPerSecond
	for _, c := range []struct {
		name    string
		draw    func(int) []float64
		contact int // ticks until the edge arrives, zero for the impact itself
	}{
		{"swing", func(n int) []float64 { return Swing(n, false) }, sim.KeelCut.Timing().Impact},
		{"loaded", func(n int) []float64 { return Swing(n, true) }, sim.KeelCut.Timing().Impact},
		{"return", Return, 5},
		{"thrust", func(n int) []float64 { return Thrust(n, false) }, sim.LiftStep.Timing().Impact},
		{"plant", func(n int) []float64 { return Thrust(n, true) }, sim.LiftStepPlant},
		{"fall", Fall, sim.Deadweight.Timing().Impact},
		{"flex", func(n int) []float64 { return Flex(n, false) }, 0},
		{"loaded flex", func(n int) []float64 { return Flex(n, true) }, 0},
	} {
		t.Run(c.name, func(t *testing.T) {
			var takes [3][]float64
			for i := range takes {
				w := c.draw(i)
				if len(w) == 0 || w[0] != 0 || w[len(w)-1] != 0 {
					t.Fatalf("take %d needs silent endpoints", i)
				}
				if !slices.Equal(w, c.draw(i)) {
					t.Fatalf("take %d changed on reload", i)
				}
				for j, prev := range takes[:i] {
					if slices.Equal(prev, w) {
						t.Fatalf("take %d repeats take %d", i, j)
					}
				}
				takes[i] = w

				// Measure the loudest game tick. Air leads the edge and
				// steel answers immediately on a confirmed contact.
				var loudest float64
				crest := -1
				for start := 0; start < len(w); start += tick {
					var power float64
					for _, x := range w[start:min(start+tick, len(w))] {
						if math.IsNaN(x) || math.Abs(x) >= 1 {
							t.Fatalf("take %d would overflow signed PCM", i)
						}
						power += x * x
					}
					if power > loudest {
						loudest, crest = power, start/tick
					}
				}
				first, last := max(c.contact-4, 0), c.contact-1
				if c.contact == 0 {
					last = 1
				}
				if crest < first || crest > last {
					t.Fatalf("take %d crests at tick %d for contact at %d", i, crest, c.contact)
				}
				if c.name == "fall" && len(w) >= c.contact*tick {
					t.Fatalf("take %d overlaps the ground strike", i)
				}
			}
		})
	}
}

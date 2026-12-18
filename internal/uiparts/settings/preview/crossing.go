package preview

import "image"

func luma(pix []uint8, i int) int {
	return (299*int(pix[i]) + 587*int(pix[i+1]) + 114*int(pix[i+2])) / 1000
}

// BrightestCrossing finds the tick of the loop, with all three lanes at 100%,
// where the effects add the most light under the warning's painted pixels. It
// returns the tick and the score (summed luma added). The first tick wins a
// tie. It reads no clock: it steps every tick of the loop.
func BrightestCrossing() (tick, score int, err error) {
	a, err := Load()
	if err != nil {
		return 0, 0, err
	}
	bare := image.NewNRGBA(image.Rect(0, 0, Width, Height))
	lit := image.NewNRGBA(image.Rect(0, 0, Width, Height))
	best := -1
	for t := 0; t < Loop; t++ {
		if err := renderInto(bare, Inputs{Tick: t}, Layers{}); err != nil {
			return 0, 0, err
		}
		if err := renderInto(lit, Inputs{Tick: t, Self: 100, Party: 100, Others: 100}, Layers{}); err != nil {
			return 0, 0, err
		}
		s := 0
		for i := 0; i < len(lit.Pix); i += 4 {
			if a.Warning.Pix[i+3] == 0 || lit.Pix[i+3] == 0 {
				continue
			}
			if d := luma(lit.Pix, i) - luma(bare.Pix, i); d > 0 {
				s += d
			}
		}
		if s > best {
			best, tick = s, t
		}
	}
	return tick, best, nil
}

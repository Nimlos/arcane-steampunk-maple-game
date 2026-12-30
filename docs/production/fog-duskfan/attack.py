"""Bramble Flick. Start on wing spread and fade on interruption."""

from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 687632, plank, grit)
    # Membrane stretches taut in short, increasingly close creases.
    g.air(0, 340, 210, 390, .24, crest=.27)
    for at in (0, 114, 191, 234, 259):
        g.grain(at, 39, grit, .31, g.roll(.84, 1.4), g.roll(4, 54), 2800)
        g.air(at, 22, 1850, 680, .12, crest=.09)
    g.grain(264, 228, grit, .38, -.51, 125, 950, rise=90)

    # The curled tail unwinds into a dry snap with a hollow tongue click.
    g.air(500, 207, 135, 352, .32, crest=.64, q=2)
    g.grain(500, 183, grit, .52, -.67, 129, 2100, rise=121)
    g.grain(700, 54, plank, .63, 1.85, 5, 3850, rise=.5)
    g.ring(700, 57, 535, 216, .48, rise=.5)
    g.air(707, 17, 2900, 1130, .22, crest=.1)
    g.air(700, 234, 138, 91, .35, crest=.2, q=2)
    g.air(718, 341, 745, 235, .25, crest=.15)
    g.air(884, 310, 338, 172, .13, crest=.42)
    return g.finish()

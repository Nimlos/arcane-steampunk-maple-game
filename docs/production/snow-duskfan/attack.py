"""White Fold. Fade on interruption. The snow scatters even on a miss."""

from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 687632, plank, grit)

    # The hollow call quickens as the wings press against the throat.
    for start in (0, 62, 115, 160, 198, 232, 262):
        throat = g.roll(292, 334) - start * .23
        g.ring(start, 83, throat * 1.24, throat, .32, rise=3)
        g.air(start, 54, 920, 405, .17, crest=.14, q=3)
    for start in (142, 308):
        g.air(start, 152, 465, 186, .35, crest=.85)
        g.grain(start, 152, grit, .40, speed=-.83, offset=139, cutoff=1200, rise=48)

    # A short hush separates the fold from the plunging wall of air.
    g.air(500, 298, 173, 91, .39, crest=.56, q=2)
    g.air(500, 285, 512, 196, .36, crest=.59)
    g.grain(700, 338, grit, .88, speed=.49, cutoff=980)
    g.ring(700, 194, 166, 98, .51, rise=4)
    g.air(700, 158, 370, 215, .42, crest=.09)
    g.air(715, 310, 1840, 581, .12, crest=.16)
    g.air(902, 298, 187, 348, .15, crest=.27)
    return g.finish()

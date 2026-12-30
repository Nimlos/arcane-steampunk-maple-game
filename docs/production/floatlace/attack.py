"""Bladder Vent. Fade the entire voice if the leaves release early."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 46972, plank, grit)
    # Each intake narrows to a bubble as the skin stretches taut.
    for start, pitch in ((0, 282), (236, 349)):
        g.air(start, 204, 330, 1080, .13, crest=.61, q=2.4)
        g.ring(start, 159, 146, pitch, .23, rise=19, decay=2.6)
        g.ring(start + 117, 82, pitch, pitch * 2.2, .14, rise=6)
        g.ring(start + 160, 51, 509, 967, .075)
    # Leaves seal and squeeze just before the vent opens.
    g.grain(500, 70, grit, .36, speed=1.28, offset=8)
    g.ring(500, 92, 465, 244, .16)
    g.air(505, 186, 212, 630, .092, crest=.81, q=3)
    g.ring(700, 160, 223, 101, .42, decay=4.8)
    g.ring(700, 99, 492, 219, .38, decay=3.5)
    g.air(700, 185, 870, 365, .23, crest=.21)
    g.air(700, 185, 2720, 1160, .118, crest=.51)
    # The emptied floats recoil out of step.
    g.ring(885, 148, 260, 145, .099, rise=8)
    g.ring(938, 127, 363, 201, .066, rise=6)
    return g.finish()

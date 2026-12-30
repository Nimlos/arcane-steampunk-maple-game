"""Anchor Dart. The reel and spring sound even when the pin misses."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 567182, plank, grit)
    # Pawl catches twice as the guide draws the cable taut.
    for ms, gain in ((0, .35), (43, .22)):
        g.grain(ms, 38, plank, gain, 1.53, cutoff=2600)
        g.ring(ms, 65, 1563, 1255, gain * .46)
        g.ring(ms, 105, 432, 354, gain * .74)
    g.air(45, 490, 260, 727, .12, crest=.72, q=3)
    g.ring(62, 544, 155, 286, .22, rise=318, decay=.42)
    g.grain(500, 148, grit, .32, -.68, offset=120)
    g.ring(500, 185, 322, 391, .19, rise=9, decay=1.6)

    # Keel recoil, then a short, bending pair of cable partials.
    g.grain(700, 178, plank, .53, .68, cutoff=1150)
    g.ring(700, 256, 169, 99, .61)
    g.ring(700, 161, 380, 215, .42)
    g.air(700, 215, 1360, 360, .16, crest=.16)
    g.ring(745, 402, 493, 224, .29, rise=3)
    g.ring(745, 264, 1031, 466, .135, rise=2)
    return g.finish()

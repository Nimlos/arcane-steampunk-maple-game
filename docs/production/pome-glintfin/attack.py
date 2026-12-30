"""Pip Spit. Fade the entire gulp on interruption. The pop is seed release."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 129441, plank, grit)
    # Dropping jaw draws in water. Two pockets of air escape at the lip.
    g.ring(0, 250, 438, 199, .25, rise=7, decay=3)
    g.air(0, 292, 1140, 278, .21, crest=.38, q=3)
    g.ring(92, 181, 157, 111, .21, rise=13)
    for start, hz in ((259, 365), (394 - take * 9, 541)):
        g.ring(start, 83, hz, hz * 2.25, .22, rise=3)
        g.air(start, 58, 603, 1920, .11, crest=.19)
    # Cheeks squeeze shut and drive the pip through the surface.
    g.air(500, 198, 285, 1210, .21, crest=.74, q=2.8)
    g.grain(500, 185, grit, .24, -.77, 152, 970, rise=91)
    g.grain(700, 97, plank, .58, 1.36, 3, 2460, rise=.6)
    g.ring(700, 163, 508, 244, .38)
    g.ring(700, 204, 139, 103, .32)
    g.air(700, 205, 2150, 430, .23, crest=.06)
    g.air(772, 331, 667, 204, .10, crest=.31, q=2.2)
    return g.finish()

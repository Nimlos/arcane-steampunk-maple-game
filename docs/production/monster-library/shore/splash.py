"""Fish defeat. One gulp and a folded fin, then mud or open water."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 81743, plank, grit, duration=800)
    mud = take == 1
    scale = .84 if mud else 1.18
    g.ring(0, 76, 294*scale, 584*scale, .14, rise=3)
    g.air(0, 108, 885*scale, 408*scale, .084, crest=.11, q=3)
    g.ring(42, 127, 386*scale, 183*scale, .11, rise=5)
    g.grain(114, 173, grit, .31, -.81, 146, 2160, 53)
    g.air(157, 145, 1490*scale, 450, .051, crest=.37)

    # The flank lands flat. Mud damps the spray and traps larger bubbles.
    g.grain(300, 160, plank, .38 if mud else .24, .58, 14, 640, 7)
    g.ring(300, 194, 162, 97, .21, rise=7)
    g.ring(302, 129, 351, 208, .13, rise=5)
    g.air(300, 236, 418, 192, .14, crest=.08)
    g.air(307, 211 if mud else 335, 1950*scale, 639, .104, crest=.16)
    for i in range(13 if mud else 24):
        u = g.roll(0, 1)
        start = 318 + 403*u*u
        freq = scale * g.roll(385, 1470)
        g.ring(start, 64, freq, freq*g.roll(1.17, 1.54), .059*(1-.78*u))
    # Round off the brief contact peak with the mixer’s soft limiter.
    drive = 2.45 if mud else 2.2
    g.out = [drive*x for x in g.out]
    return g.finish()

"""Sunplate's Shield Shove. Fade the entire gesture if the brace is interrupted."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 675123, plank, grit)
    # Two claws drag, catch and dig into dry stone.
    for start, speed in ((0, .74), (206 + 7*take, .64)):
        g.grain(start, 218, grit, (.56, .39)[take - 1], speed, 6, 3200)
        g.ring(start, 68, 414, 327, .12)
        g.air(start, 184, 1760, 695, .058, .39, 2.2)
        g.grain(start + 158, 53, plank, .24, 1.43, 4, 2250)
        g.ring(start + 158, 79, 264, 228, .14)

    # The shell rocks forward over the planted feet.
    g.grain(500, 177, plank, .43, .58, 2, 960)
    g.ring(500, 177, 152, 108, .22)
    g.air(500, 198, 493, 196, .14, .7)

    # The shield reaches full travel even on a miss.
    g.grain(700, 180, plank, .81, .63, 5, 1940, .6)
    g.ring(700, 348, 132, 112, .41)
    g.ring(700, 237, 248, 224, .39)
    g.ring(700, 138, 379, 368, .24)
    g.grain(943, 129, grit, .21, .83, 24, 1430, 15)
    return g.finish()

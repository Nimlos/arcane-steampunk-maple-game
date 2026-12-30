"""Shoal Breach. Fade the entire shoal on interruption."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 36179, plank, grit)
    g.air(0, 510, 176, 480, .105, crest=.82)
    # The bubbles shrink and crowd together on the way up.
    for i in range(19):
        u = i / 19
        hz = g.roll(235, 460) * (1 + u)
        g.ring(500 * (1 - (1-u)**1.6), 82 - 47*u, hz, hz*1.67, .1 + .055*u)
    g.air(500, 198, 310, 1680, .17, crest=.73)
    g.ring(500, 141, 130, 205, .14, rise=9)
    # The lead fish slaps the surface and scales flick past in its wake.
    g.ring(700, 191, 148, 96, .41)
    g.ring(700, 139, 395, 219, .39)
    g.grain(700, 65, plank, .43, speed=1.46, offset=4, cutoff=2900, rise=.6)
    for ms in (700, 712, 731, 758, 792):
        g.grain(ms, 38, grit, .41, speed=g.roll(1.3, 2), offset=g.roll(4, 36), cutoff=3150)
        g.ring(ms, 33, g.roll(1710, 2360), 1160, .055)
    g.air(762, 402, 1190, 233, .14, crest=.26)
    g.air(840, 336, 407, 149, .105)
    return g.finish()

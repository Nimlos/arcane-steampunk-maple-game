"""Comb Down. Fade the chain on interruption. The comb beds in sand even on a miss."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 28361, plank, grit)

    # Each link knocks the drum, then catches its neighbour. Slack returns on landing.
    for ms in (0, 98, 181, 250, 310, 362, 408, 500, 787, 844, 940):
        force = g.roll(.84, 1.14) * (1 if ms <= 500 else .45)
        g.grain(ms, 54, plank, .26 * force, g.roll(1.3, 1.65), 7, 3300, .6)
        g.ring(ms, 92, 267, 234, .14 * force)
        g.ring(ms, 54, 918, 910, .075 * force, .4)
        hz = g.roll(1510, 2010)
        g.ring(ms + g.roll(6, 18), 61, hz, hz, .05 * force, .4)
    g.ring(500, 129, 158, 113, .2)
    g.air(500, 200, 820, 185, .19, crest=.82)

    # The iron frame flexes while the teeth press water out of the sand.
    g.ring(700, 331, 132, 91, .39)
    g.ring(700, 212, 292, 218, .32)
    g.grain(700, 165, plank, .48, .67, 5, 1200, .7)
    g.grain(704, 298, grit, .64, .56, 2, 2350)
    g.air(721, 268, 1240, 390, .125, crest=.18)
    return g.finish()

"""Counterweight Cast. The chain runs, the detent seats, the guide coughs."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 814913, plank, grit)
    # Each link strikes the wheel, then taps its neighbour as it falls loose.
    for t in (0, 98, 182, 254, 316, 368, 413):
        force = g.roll(.75, 1.2)
        g.grain(t, 38, grit, .31 * force, 1.55, g.roll(3, 38), 3200)
        g.ring(t, 80, 682, 657, .12 * force)
        g.ring(t + g.roll(7, 16), 56, 1733, 1705, .067 * force)
    g.grain(500, 94, plank, .53, 1.33, 3, 2600)
    g.ring(500, 138, 308, 221, .36)
    g.ring(509, 71, 1214, 1175, .16)
    # The recoil excites the empty tube even when the ball misses.
    g.grain(700, 165, plank, .46, .74, 3)
    g.ring(700, 315, 149, 98, .51, decay=5)
    g.ring(700, 223, 321, 249, .43)
    g.air(700, 146, 680, 214, .42, crest=.11, q=2.7)
    return g.finish()

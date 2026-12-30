"""Stone Sling. The pop is the stone leaving the tail club, even on a miss."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 147039, plank, grit)
    # The club rasps across cinders, then the pebble runs over its pits.
    g.grain(0, 238, grit, .64, .69, 4, 2400)
    g.air(0, 260, 1450, 490, .088, .36)
    for ms in (0, 76, 182, 263, 327, 378, 418, 449, 473):
        g.grain(ms, 41, plank, .26, g.roll(1.3, 1.95), g.roll(2, 14), 2250)
        g.ring(ms, 53, g.roll(420, 670), 345, g.roll(.075, .14))
    g.ring(500, 149, 174, 106, .22)
    g.grain(500, 189, grit, .47, -.85, 172, 1150, 54)
    g.air(500, 200, 320, 1380, .13, .78)

    # A short cavity pop with grit spilling back through the empty club.
    g.ring(700, 184, 159, 103, .34)
    g.ring(700, 119, 398, 216, .41)
    g.ring(700, 51, 897, 512, .18, .4)
    g.air(700, 86, 2040, 680, .19, .06)
    g.grain(717, 279, grit, .53, .58, 8, 2050)
    g.air(746, 394, 720, 245, .068, .17)
    return g.finish()

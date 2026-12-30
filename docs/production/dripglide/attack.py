"""Rain Shake. Fade the whole voice if interrupted while cupping the sails."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 641173, plank, grit)
    # Velvet stretches under the water. A throat trill tightens with the sails.
    g.air(0, 490, 260, 730, .091, .63)
    g.grain(0, 413, grit, .31, -.38, 163, 1150, 98)
    for i, ms in enumerate((72, 196, 305, 396)):
        g.ring(ms, 106, 218 + i*24, 351 + i*31, .144, 16, 2.6)
        g.ring(ms, 82, 442 + i*48, 696 + i*62, .043, 13)
    g.air(500, 193, 910, 245, .167, .69)
    # Both sails open together, throwing a sheet of droplets outwards.
    g.ring(700, 254, 162, 97, .35, 5)
    g.ring(700, 166, 384, 208, .26, 3)
    g.air(700, 286, 335, 1240, .254, .119, .82)
    g.grain(700, 215, grit, .48, .85, 6, 2900, 7)
    for i in range(24):
        delay = 13 + 411 * ((i + g.roll(0, 1)) / 24)**2
        hz = g.roll(475, 1260)
        g.ring(700 + delay, g.roll(29, 68), hz, hz*1.72, .092 - i*.002, 2)
    return g.finish()

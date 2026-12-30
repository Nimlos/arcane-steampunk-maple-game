"""Anvil Drop. Start on lift and fade the whole voice if interrupted."""

from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 83153, plank, grit)

    # A loaded joint creaks in two pulls. Each slip is shorter and tighter.
    g.grain(0, 149, plank, .43, .58, 4, 1750)
    g.ring(0, 170, 169, 110, .22)
    for start, count, load in ((0, 7, .82), (245, 13, 1)):
        ms = start
        for n in range(count):
            u = n / count
            force = load * g.roll(.68, 1.1)
            pitch = load * (1 + .26 * u)
            g.grain(ms, 55, plank, .29 * force, .75 * pitch, g.roll(3, 12), 1650)
            g.grain(ms, 69, grit, .24 * force, .69 * pitch, g.roll(7, 37), 2200)
            g.ring(ms, 61, 242 * pitch, 213 * pitch, .135 * force)
            g.ring(ms, 38, 413 * pitch, 390 * pitch, .078 * force)
            ms += (31 - 17 * u) * g.roll(.81, 1.11) / load

    # A short hold, then air pushed ahead of the descending pincer.
    g.air(563, 150, 880, 165, .16, .73)
    g.grain(567, 133, grit, .56, -.97, 147, 1950, 86)

    # The claw hits the pipe even on a miss. The tube flexes under it.
    g.grain(700, 204, plank, .67, .69, 4, 3400, .45)
    g.ring(700, 322, 131, 76, .58, 2)
    g.ring(700, 265, 253, 213, .48)
    g.ring(700, 183, 366, 339, .34)
    g.air(700, 182, 420, 108, .17, .08)

    # The bright edge dies away first. Two close modes beat in the copper.
    g.ring(700, 94, 1867, 1867, .105, .6)
    g.ring(700, 212, 1074, 1074, .11)
    g.ring(701, 493, 619, 619, .115, 3)
    g.ring(704, 411, 627, 627, .071, 4)
    return g.finish()

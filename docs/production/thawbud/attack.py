"""Thaw Bloom. The ice bead races down the stalk before the petals spring open."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 47193, plank, grit)
    for i, ms in enumerate((0, 157, 273, 362, 425)):
        hz = 2240 - 312*i
        g.ring(ms, 84, hz*1.07, hz, .077, rise=.4)
        g.ring(ms, 128, 415 - 30*i, 309 - 23*i, .115, rise=3)
        g.grain(ms, 48, grit, .18, 1.48 - .14*i, 12, 3400)
    g.ring(500, 177, 201, 309, .14, rise=9)
    g.grain(500, 193, grit, .38, -.83, 171, 1200, rise=124)

    # The cushion opens even on a miss. Ice flakes scatter and settle.
    g.ring(700, 379, 157, 103, .32, rise=9)
    g.ring(700, 290, 342, 218, .29, rise=4)
    g.grain(700, 117, plank, .31, .75, 4, 1250)
    g.air(700, 298, 730, 2890, .12, crest=.19)
    for i, ms in enumerate((701, 712, 731, 758, 792, 844, 913, 994, 1092)):
        hz = g.roll(1430, 3320)
        gain = .9**i
        g.ring(ms, 96, hz, hz*.98, .071*gain, rise=.5)
        g.grain(ms, 54, grit, .29*gain, g.roll(1.1, 1.7), g.roll(4, 65), 4100)
    return g.finish()

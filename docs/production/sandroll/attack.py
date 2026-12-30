"""Sandroll's Band Roll. Fade the whole voice when the curl is interrupted."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 36149, plank, grit)
    # Each overlapping shell plate closes a little more of the cavity.
    for i, ms in enumerate((0, 123, 225, 304, 365, 411, 446)):
        hz = 393 - 20*i + g.roll(-9, 9)
        g.grain(ms, 45, plank, .24, 1.53 - .06*i, 3, 2400, .6)
        g.ring(ms, 86, hz*1.12, hz, .17)
        g.ring(ms, 43, hz*2.7, hz*2.62, .073)
    # Each band bears weight in turn. The broad seam passes closest at 700 ms.
    g.air(500, 641, 173, 95, .115, crest=.33, q=2)
    for ms in (500, 578, 644, 700, 751, 808, 881, 975, 1092):
        force = 1 - abs(ms - 700)/460
        g.ring(ms, 106, 139, 94, .22*force, rise=4, decay=2)
        g.air(ms, 96, 362, 213, .16*force)
        g.grain(ms, 80, grit, .44*force, .84, g.roll(3, 49), 1220)
    g.grain(700, 125, plank, .36, .86, 3)
    g.ring(700, 161, 303, 212, .25)
    for ms in (716, 758, 784, 921, 957, 979):
        g.grain(ms, 20, plank, .12, g.roll(1.7, 2.3), 4, 3100, .4)
        g.ring(ms, 24, g.roll(1250, 1670), 1120, .053, rise=.4)
    return g.finish()

"""Plate Roll. Fade the entire shell movement on interruption."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 73819, plank, grit)
    # Scales rasp in pairs as the lizard curls tighter.
    for ms, speed in ((0, .83), (54, .97), (211, 1.08), (254, 1.19), (362, 1.3)):
        g.grain(ms, 109, grit, .56, speed, g.roll(4, 33), 3300)
        g.grain(ms, 48, plank, .22, speed * 1.32, 4)
        g.ring(ms, 90, 372 * speed, 298 * speed, .105)
    # Each flat of the shell carries the next over. The broadest passes at 700 ms.
    g.air(500, 468, 184, 107, .135, .42, 1.9)
    for ms, load in ((500, .64), (586, .74), (651, .81), (700, 1.4),
                     (754, .76), (825, .52), (918, .28)):
        g.grain(ms, 112, plank, .4 * load, g.roll(.52, .78), 3, 1040)
        g.ring(ms, 155, 134, 93, .2 * load, 4)
        g.ring(ms, 123, g.roll(269, 338), 203, .18 * load, 2)
    # Pressure escapes between the plates as they part.
    g.air(889, 297, 1640, 620, .094, .14, .8)
    g.air(890, 113, 3860, 2150, .041, .08)
    return g.finish()

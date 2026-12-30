"""Siphon Spit. Fade the entire voice if the shell is interrupted."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 381734, plank, grit)
    g.grain(0, 68, plank, .49, 1.24, 3, 2400)
    g.ring(0, 148, 389, 311, .32)
    g.ring(1, 79, 927, 871, .16)
    # A column of water fills the tubes, choking off as the tips align.
    g.air(103, 398, 169, 594, .15, .81, 3.9)
    for t, hz in ((161, 197), (307, 271), (406, 366), (462, 503)):
        g.ring(t, 69, hz, hz * g.roll(1.47, 1.76), .14, 6)
    g.ring(500, 143, 156, 335, .29, 7, 3)
    g.grain(500, 144, grit, .31, -.81, 129, 1500, 31)
    # The second tube empties a little lower and trails off in droplets.
    for t, hz, gain in ((700, 398, 1), (797, 317, .83)):
        g.ring(t, 160, 177, 108, .32 * gain, 3)
        g.air(t, 139, hz, 202, .32 * gain, .16, 3.1)
        g.air(t, 166, 1790, 492, .15 * gain, .19)
        g.grain(t, 93, grit, .29 * gain, 1.22, g.roll(3, 26), 2800)
    for t in (958, 1006, 1081):
        g.ring(t, 47, g.roll(358, 589), 966, .062, 3)
    return g.finish()

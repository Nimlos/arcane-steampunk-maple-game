"""Lantern Flash. Fade the entire voice on interruption. A miss still sheds pollen."""

from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 81463, plank, grit)
    # Wing tremor quickens until both eyespots face forward.
    for i, t in enumerate((0, 94, 177, 251, 317, 376, 429)):
        g.air(t, 94-i*5, 335+i*24, 206, .088+i*.013, .37, 2.8)
        g.grain(t, 80-i*4, grit, .23+i*.025, .81, 12+i*9, 1850, 14)
    g.air(500, 177, 289, 785, .16, .69, 3.8)
    g.grain(500, 168, grit, .37, -.68, 129, 2100, 86)

    # A glint from each eye, then only the low puff beneath the beads.
    for hz in (1840, 2015):
        g.ring(700, 64, hz, hz*1.12, .072, 3, 5)
    g.air(700, 108, 2300, 780, .105, .13)
    g.air(700, 298, 396, 207, .35, .16, 2.1)
    g.ring(700, 260, 145, 98, .29, 22, 3.7)
    g.grain(710, 224, grit, .44, .48, 14, 960, 23)
    g.air(912, 264, 278, 156, .07, .27)
    return g.finish()

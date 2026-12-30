"""Wrack Roller. Fade the entire voice if the drum is interrupted."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 1556076, plank, grit)
    # Links slow in pairs as the wet hawser pulls taut.
    for i, ms in enumerate((0, 52, 113, 183, 265, 361, 459)):
        g.grain(ms, 40, plank, .29, 1.36 - .06*i, 3, 2100)
        g.ring(ms, 65, 328, 244, .16)
        g.ring(ms + 13, 30, g.roll(780, 890), 704, .063)
        g.grain(ms, 105, grit, .44, .54 + .08*i, g.roll(4, 36), 1250, 15)
    g.air(10, 490, 260, 710, .14, .84, 3)
    g.grain(500, 94, plank, .46, 1.55, 3, 2900)
    g.ring(500, 129, 589, 463, .21)
    # The paddle strikes its stop. The bundle keeps rolling away.
    g.grain(700, 171, plank, .71, .76, 4)
    g.ring(700, 286, 151, 96, .41)
    g.ring(700, 205, 313, 217, .34)
    for ms, force in ((737, 1), (819, .84), (915, .65), (1024, .45), (1117, .23)):
        g.grain(ms, 79, grit, .84*force, g.roll(.81, 1.28), g.roll(2, 41), 3200)
        g.air(ms, 80, 2500, 540, .19*force, .36)
        g.ring(ms, 75, 235, 169, .14*force)
    return g.finish()

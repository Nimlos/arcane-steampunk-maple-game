"""Prism Dive. Fade on interruption. The wing chop also plays on a miss."""

from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 738194, plank, grit)
    # Flutter quickens as the four panes close together.
    for i, t in enumerate((0, 83, 159, 228, 287, 339, 386, 428, 465)):
        g.air(t, 74 - 5*i, 480 + 76*i, 300 + 72*i, .16, .32, 1 + i)
        g.ring(t, 65, 328 + 9*i, 235 + 12*i, .12, 4, 2)
    # The locked edges beat against one another during the dive.
    for edge in (-39, -13, 13, 39):
        g.ring(500, 198, 1550 + edge, 1240 + edge, .062, 3, 1)
    g.grain(500, 190, grit, .32, -.6, 120, 2300, 55)
    g.air(500, 266, 510, 210, .21, .64, 2)
    # Cut through the air, then fan open again.
    g.ring(700, 145, 1780, 888, .12)
    g.air(700, 255, 380, 189, .42, .11, 1.8)
    g.air(700, 305, 138, 91, .35, .15, 2.4)
    g.grain(700, 170, grit, .53, .78, 6, 2800)
    for t, gain in ((932, .12), (1006, .08), (1098, .043)):
        g.air(t, 99, 710, 320, gain)
    return g.finish()

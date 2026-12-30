"""Archmender's Rivet Shot. Fade the whole cue if the warning is interrupted."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 81763, plank, grit)
    # Opposed jaws bite the masonry, then the pressure chamber fills.
    for ms, force in ((0, .74), (62 + 4*take, 1)):
        g.grain(ms, 88, plank, .43*force, 1.28, 4)
        g.grain(ms, 106, grit, .56*force, .84, 11, 2400)
        g.ring(ms, 113, 359, 267, .26*force)
        g.ring(ms, 53, 1412, 1341, .085*force)
    g.air(92, 408, 295, 1140, .094, crest=.81, q=3)
    g.ring(139, 361, 154, 246, .085, rise=267, decay=.3)
    g.grain(500, 60, plank, .45, 1.74, 3)
    g.ring(500, 93, 881, 713, .14)
    g.air(500, 166, 715, 1780, .066, crest=.7)
    # Recoil belongs to the driver, including on a miss.
    g.grain(700, 127, plank, .72, .87, 3, 2100, .6)
    g.ring(700, 202, 139, 94, .36)
    g.ring(700, 142, 327, 213, .42)
    g.ring(700, 74, 1076, 902, .13)
    g.air(700, 135, 1170, 248, .17, crest=.09)
    for i, ms in enumerate((758, 809, 848, 914, 998, 1092)):
        g.grain(ms + g.roll(-9, 9), 78, grit, .44*.8**i, 1.45-.14*i, g.roll(4, 48), 2900)
    return g.finish()

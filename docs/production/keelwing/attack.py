"""Sounding Dive. Fade on interruption. The sand strike plays even on a miss."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 73813, plank, grit)
    # The second downstroke is shorter as the wing turns inward.
    for start, span in ((0, 228), (252, 183)):
        g.air(start, span, 156, 87, .36, .34, 2.4)
        g.air(start, span, 415, 198, .32, .41)
        g.air(start + 36, span - 37, 1120, 590, .09, .43)
    g.grain(500, 68, grit, .41, 1.38, cutoff=2900)
    g.air(500, 382, 620, 195, .41, .53)
    g.air(514, 334, 1550, 465, .16, .56, 2.6)
    # Air passes the listener as the breast brushes loose sand.
    g.ring(700, 189, 147, 91, .39, rise=9)
    g.air(700, 285, 296, 168, .36, .12)
    g.grain(700, 360, grit, .68, .68, cutoff=1750, rise=7)
    g.air(793, 378, 1130, 490, .08, .27)
    return g.finish()

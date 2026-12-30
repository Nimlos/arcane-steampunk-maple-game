"""Seam Split. Fade the entire voice on interruption, keep the ice on a miss."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 914627, plank, grit)
    # The collar opens. Shortening air pockets gulp through the pipette.
    g.grain(0, 115, plank, .26, 1.36)
    g.ring(0, 239, 1334, 1298, .065)
    g.air(0, 500, 300, 1030, .13, crest=.82, q=3)
    for start, hz, span in [(29, 177, 154), (223, 237, 112), (377, 321, 83)]:
        g.ring(start, span, hz, hz*2.15, .175, rise=22, decay=2.3)
    g.grain(500, 55, plank, .38, 1.94, cutoff=3100)
    g.ring(500, 114, 825, 762, .14)
    g.ring(500, 83, 2039, 2005, .069)
    # The piston bottoms out. Branching fractures run away across the sheet.
    g.grain(700, 175, plank, .57, .81)
    g.ring(700, 242, 161, 98, .36)
    g.ring(700, 158, 359, 207, .31)
    g.air(700, 481, 390, 172, .173, crest=.14, q=2.6)
    for delay in (12, 31, 63, 117, 129, 199, 282, 306, 384):
        at = 700 + delay + g.roll(-4, 4)
        gain = 1 - delay/490
        g.grain(at, 71, grit, .73*gain, g.roll(1.2, 2), g.roll(3, 30), 3450, .5)
        g.ring(at, 96, g.roll(1650, 2790), 479, .105*gain, rise=.3)
    return g.finish()

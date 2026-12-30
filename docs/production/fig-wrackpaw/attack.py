"""Fig Pounce. Fade on interruption. The paw lands even when the target escapes."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 126653, plank, grit)
    # The bundle folds in twice around a rising, breathy chirrup.
    for ms, pitch in ((0, 330), (146, 285)):
        g.grain(ms, 88, plank, .26, .86, cutoff=1000, rise=4)
        g.ring(ms, 115, pitch * 1.31, pitch, .21, rise=4)
    g.ring(68, 173, 505, 1120, .082, rise=42, decay=2)
    g.air(70, 192, 920, 1600, .055, crest=.42, q=5)
    g.grain(310, 185, grit, .24, -.77, offset=150, rise=95)

    # Feet spring open, then the rush of the leap drops into the paw.
    g.grain(500, 94, grit, .31, 1.22)
    g.air(500, 235, 1590, 330, .18, crest=.62)
    g.ring(700, 260, 171, 100, .44, rise=3)
    g.ring(700, 177, 352, 217, .34, rise=2)
    g.grain(700, 144, plank, .42, .65, cutoff=1250)
    # The fruit flattens under the paw and slips loose.
    g.grain(716, 245, grit, .48, .64, cutoff=2100)
    g.air(732, 168, 390, 975, .12, crest=.34, q=4)
    g.ring(828, 93, 248, 452, .092, rise=7)
    return g.finish()

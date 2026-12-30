"""Slab Fall. The Sunplate slaps the mineral crust even on a miss."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 140753, plank, grit)
    # The hinge binds in longer steps as the front plate nears vertical.
    g.air(0, 462, 183, 360, .14, crest=.42, q=5)
    for i, t in enumerate((0, 31, 69, 117, 184, 273, 386)):
        g.ring(t, 103, 163+19*i, 208+21*i, .13, rise=5, decay=2.8)
        g.grain(t, 87, grit, .5, .47+i*.046, g.roll(4, 33), cutoff=960)
    # Loose slag slips off the lip and scatters again after contact.
    for t in (264, 309, 327, 413, 459, 821, 866, 956, 1002, 1083):
        g.grain(t, 30, grit, g.roll(.19, .45), g.roll(1.1, 1.8), 11, cutoff=2900)
        g.ring(t, 26, g.roll(890, 1720), 697, .045)
    g.grain(500, 94, plank, .38, .77, 3)
    g.air(500, 200, 820, 154, .19, crest=.78)
    # The near edge lands first, then the whole face seals against rock.
    g.grain(700, 102, plank, .86, 1.18, 3, cutoff=3200, rise=.4)
    g.air(700, 69, 2050, 352, .26, crest=.04)
    g.ring(700, 168, 407, 282, .32)
    g.ring(708, 390, 142, 93, .41, decay=5)
    g.air(708, 313, 262, 154, .19, crest=.07, q=3)
    return g.finish()

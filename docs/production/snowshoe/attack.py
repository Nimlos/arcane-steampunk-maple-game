"""Powder Kick. Fade on interruption. Both soles move air even on a miss."""

from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 46319, plank, grit)
    # Two pads draw in through the snow, then a short nasal intake catches.
    g.grain(0, 164, grit, .41, .81, 5, 2450, 14)
    g.grain(140 + 6*take, 190, grit, .47, .71, 12, 2100, 18)
    g.air(296, 167, 560, 1040, .082, crest=.74, q=2.2)
    g.air(350, 110, 340, 470, .071, crest=.76)
    # The push sends loose powder back, then the feet sweep forward together.
    g.grain(500, 140, grit, .39, 1.17, 3, 1700, 5)
    g.air(500, 201, 740, 235, .131, crest=.72)
    g.ring(700, 224, 139, 94, .36, rise=6, decay=4.8)
    g.ring(700, 147, 296, 198, .245, rise=4)
    g.air(700, 188, 405, 196, .16, crest=.11)
    g.grain(700, 285, grit, .5, .57, 2, 1220, 7)
    g.air(784, 352, 1280, 510, .037, crest=.29)
    return g.finish()

"""Brow Rush. Fade this voice on interruption. The brow passes even on a miss."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 28361, plank, grit)
    turf = 1 if take == 1 else .66

    # Snort through fluttering nostrils, then paw twice in the grass.
    g.air(0, 164, 1030, 514, .126, crest=.13, q=3)
    g.air(0, 115, 2450, 1400, .057, crest=.09)
    for start, gain in ((0, .16), (32, .12), (74, .08)):
        g.air(start, 64, 385, 256, gain, crest=.18, q=3.6)
    for start, speed in ((187, .88), (348, 1.17)):
        g.grain(start, 48, plank, .24, speed*1.35, cutoff=860)
        g.grain(start+9, 126, grit, .73*turf, speed, cutoff=2400, rise=19)
        g.air(start+14, 109, 710, 1870, .048, crest=.52)

    # Hind legs push off. The low rush follows the brow through full extension.
    g.grain(500, 101, plank, .39, .87, cutoff=740)
    g.air(500, 200, 320, 820, .10, crest=.76)
    g.ring(700, 173, 151, 105, .27, rise=9)
    g.air(700, 317, 363, 177, .215, crest=.16, q=2)
    g.air(700, 226, 1150, 408, .084, crest=.12)
    g.grain(933, 168, grit, .43*turf, .82, cutoff=1200)
    return g.finish()

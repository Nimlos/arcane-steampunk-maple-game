"""Grass Lunge. Fade on interruption. The slap is the tail breaking water."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 627391, plank, grit)
    # Bubbles squeeze out as the fin folds against the gills.
    g.air(0, 478, 980, 2080, .057, crest=.42)
    for ms in (0, 74, 128, 233, 272, 305, 374, 400, 419):
        hz = g.roll(330, 820)
        g.ring(ms, 53, hz, hz * 1.48, g.roll(.066, .116), rise=3)
    g.grain(284, 210, grit, .31, -.66, 146, 1040, 96)
    g.air(500, 198, 335, 790, .115, crest=.7)
    g.ring(500, 122, 375, 221, .137, rise=6)

    # A low lateral slap scatters spray. The loose ribbon flutters behind.
    g.ring(700, 196, 158, 101, .26)
    g.ring(700, 119, 398, 205, .23)
    g.grain(700, 76, plank, .30, .84, 3, 960)
    g.air(700, 145, 1490, 364, .17, crest=.066)
    g.air(709, 246, 2240, 826, .066)
    for ms, gain in ((849, .092), (897, .073), (958, .051), (1034, .029)):
        g.air(ms, 67, 470, 1230, gain)
        g.grain(ms, 48, grit, gain * 2, 1.26, g.roll(4, 45), 1660)
    return g.finish()

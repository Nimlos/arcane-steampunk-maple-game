"""Cheek Vault. Fade the whole cue if the Mudspring is interrupted."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 87529, plank, grit)
    # The cheeks squeeze shut in succession, stretching the sail taut.
    for t, f in ((0, 245), (166 + 9*take, 310)):
        g.ring(t, 121, f, f*1.52, .195, rise=14)
        g.air(t, 147, 355, 930, .066, crest=.42, q=3)
    g.grain(312, 188, grit, .50, -.8, 155, 1100, 96)
    g.ring(500, 101, 510, 325, .13)
    g.air(500, 185, 390, 1250, .051, crest=.66)
    # The throat opens in a low pop with a tiny rising bubble at the lip.
    g.ring(700, 151, 185, 108, .32)
    g.ring(700, 104, 418, 213, .39)
    g.air(700, 86, 1160, 320, .089, crest=.11)
    g.ring(718, 43, 493, 980, .14)
    # Two webbed fins slap the mud, leaving a short scatter of drops.
    for t, strength in ((900, .78), (931 + 6*take, .48)):
        g.grain(t, 80, plank, .32*strength, 1.33, 3, 1170)
        g.air(t, 119, 1780, 410, .11*strength, crest=.07)
        g.ring(t, 103, 341, 149, .19*strength)
    for t in (917, 974, 1012, 1075):
        f = g.roll(490, 920)
        g.ring(t, 47, f, f*1.57, .07*(1110-t)/193)
    return g.finish()

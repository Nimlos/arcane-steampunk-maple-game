"""Frill Pounce. Toe pads peel, the fan fills, then one short bark."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 140526, plank, grit)
    for t in (0, 62 + take * 4, 109 + take * 6):
        g.grain(t, 38, grit, .31, -1.3, 60, 2300, 16)
        g.ring(t + 15, 49, 365, g.roll(760, 1090), .22)
        g.ring(t + 15, 64, 405, 240, .17)
    g.air(122, 372, 210, 560, .22, crest=.73, q=3)
    g.ring(241, 252, 173, 296, .21, rise=128, decay=.65)

    # Spring off the shelf. Leave a breath before the throat opens.
    g.grain(500, 60, plank, .43, 1.53, 3)
    g.ring(500, 117, 184, 114, .28)
    g.air(500, 181, 1220, 380, .17, crest=.4)
    for harmonic, gain in ((1, .24), (2, .37), (4, .21), (6, .11)):
        g.ring(700, 161, 181 * harmonic, 110 * harmonic, gain, rise=5, decay=2.7)
    g.air(700, 146, 960, 360, .29, crest=.19)
    for t, gain in ((829, .48), (874, .39), (956, .33), (1060, .23)):
        g.grain(t + g.roll(-7, 7), 70, grit, gain, g.roll(1.1, 1.6), 7, 2900)
    return g.finish()

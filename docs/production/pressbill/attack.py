"""Press Down. The mill closes on its own pulp even when the Traveller escapes."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 82731, plank, grit)
    # The screw labours against the seal until the sticky plate peels free.
    for tooth, ms in enumerate((0, 159, 294, 404)):
        g.grain(ms, 62, plank, .29, 1.28 + .11*tooth, 4, 2400)
        g.ring(ms, 97, 318 + 24*tooth, 238, .15)
        g.ring(ms+9, 44, 1040, 932, .055)
    g.grain(60, 422, grit, .31, -.33, 151, 1100, 218)
    g.air(74, 420, 272, 1080, .13, crest=.81, q=4)
    g.ring(500, 70, 316, 806, .18, rise=4)
    g.air(500, 200, 820, 174, .18, crest=.74)

    # Padded stop, followed by little pockets of juice spurting out sideways.
    g.grain(700, 229, plank, .55, .63, 3, 840, 4)
    g.ring(700, 380, 138, 94, .42, rise=5)
    g.ring(700, 248, 308, 203, .36, rise=4)
    g.grain(707, 208, grit, .47, .77, 7, 1700)
    g.air(704, 224, 455, 1430, .20, q=3)
    for ms in (719, 743, 784, 846, 929, 1043):
        g.ring(ms, 54, g.roll(260, 440), g.roll(620, 1080), .16*(1100-ms)/400, rise=3)
    return g.finish()

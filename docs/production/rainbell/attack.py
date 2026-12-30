"""Rainbell's Bell Bow. Fade the entire stem creak if interrupted."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 751039, plank, grit)
    # The stalk fibres tighten in short, increasingly close pulls.
    g.air(0, 500, 205, 427, .053, crest=.73, q=6)
    for ms, hz in ((0, 224), (208, 271), (358, 315), (448, 357)):
        g.grain(ms, 96, grit, .18, .62, offset=16, cutoff=1150, rise=8)
        g.ring(ms, 97, hz, hz + 58, .077, rise=9)
    # The water runs out towards the rim as the whole flower falls.
    g.ring(500, 221, 294, 114, .15, rise=22, decay=1.5)
    g.air(500, 200, 820, 195, .14, crest=.76)
    for ms in (521, 577, 615, 643):
        g.ring(ms, 54, g.roll(260, 440), 760, .059, rise=4)
    # Petals close on one another even on a miss. One bead falls free.
    g.grain(700, 112, plank, .35, .76, offset=4, cutoff=1370)
    g.air(700, 65, 1890, 530, .16, crest=.08)
    g.ring(700, 305, 162, 97, .43)
    g.ring(700, 206, 352, 217, .32)
    g.ring(982, 143, 431, 1130, .135, rise=2, decay=6)
    return g.finish()

"""Bead Jet. Start on tube retraction and fade the whole voice on interruption."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 91743, plank, grit)
    # A glass tick, then two draws into a shrinking air cavity.
    g.ring(0, 170, 1422, 1410, .13, rise=.5)
    g.ring(0, 63, 3260, 3232, .055, rise=.4)
    for start, hz in ((99, 314), (307, 421)):
        g.grain(start, 146, grit, .25, -.87, 136, 1150, 28)
        g.air(start, 160, hz, hz * 2, .076, crest=.65, q=3)
        g.grain(start + 138, 50, plank, .32, 1.65, 3)
        g.ring(start + 138, 94, 376, 220, .2)

    # The valve catches under pressure. The bead breaks free at 700 ms.
    g.ring(500, 101, 968, 877, .12)
    g.air(500, 200, 270, 685, .094, crest=.84, q=2.6)
    g.grain(700, 105, plank, .41, .91, 4)
    g.ring(700, 242, 182, 104, .39)
    g.ring(700, 170, 191, 373, .46, rise=5, decay=3)
    g.ring(708, 102, 386, 751, .17, rise=4)
    g.air(719, 255, 2360, 960, .047, crest=.22)
    for i in range(14):
        hz = g.roll(610, 1900)
        g.ring(761 + i*20 + g.roll(0, 15), 29, hz, hz*1.6, .052 - .003*i)
    return g.finish()

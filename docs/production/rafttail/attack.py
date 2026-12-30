"""Raft Slap. Fade the entire voice if interrupted. The paddle always hits water."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 874311, plank, grit)
    # The raft creaks faster as the leaf stretches open.
    g.grain(0, 245, grit, .41, .83, 4, 2400)
    for i, ms in enumerate((0, 112, 195, 260, 311, 353, 389)):
        g.grain(ms, 63, plank, .26, .49 + .045*i, 5, 930)
        g.ring(ms, 93, 162 + 19*i, 224 + 25*i, .105, rise=4)
    g.air(97, 376, 310, 895, .067, crest=.64, q=6)
    g.ring(500, 140, 452, 185, .19)
    g.air(500, 200, 1250, 315, .126, crest=.73)

    # A flat splash spreads into a rolling surge with bubbles in its wake.
    g.ring(700, 225, 163, 99, .32)
    g.ring(700, 130, 381, 201, .23)
    g.grain(700, 115, grit, .56, 1.24, 6, 3300, 1)
    g.air(700, 169, 1970, 690, .17, crest=.064, q=.76)
    g.air(710, 470, 370, 118, .177, crest=.29)
    for ms in (739, 751, 788, 843, 927, 1031, 1104):
        hz = g.roll(318, 913)
        g.ring(ms, 58, hz, hz*1.72, .095*(1180-ms)/450)
    return g.finish()

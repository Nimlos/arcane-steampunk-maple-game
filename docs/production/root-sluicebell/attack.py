"""Flush Gate. Fade both pipes together if interrupted. Damage plays separately."""

from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 12052, plank, grit)
    # Each leak pinches off with a hollow valve knock.
    for start, seat, bore in ((0, 187, 348), (185, 409, 279)):
        g.air(start, seat - start, 840, 2340, .068, crest=.65)
        g.grain(seat, 65, plank, .37, 1.28, 4)
        g.ring(seat, 105, bore * 1.16, bore, .25)
        g.ring(seat, 53, bore * 3.8, bore * 3.7, .085)
    g.grain(500, 177, grit, .39, -.78, 149, rise=95)
    g.air(500, 194, 180, 465, .14, crest=.76, q=3)

    # Pump recoil and two turbulent streams with different pressure crests.
    g.ring(700, 218, 147, 94, .46)
    g.ring(700, 165, 328, 214, .42)
    g.grain(700, 121, plank, .43, .73, 3)
    g.air(700, 466, 580, 213, .19, crest=.14)
    g.air(726, 474, 1390, 420, .135, crest=.54)
    for ms in (739, 818, 883, 961, 1052, 1104):
        g.ring(ms, 66, g.roll(260, 530), g.roll(635, 920), .075, rise=5)
    return g.finish()

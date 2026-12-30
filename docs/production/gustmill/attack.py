"""Gustmill’s Blade Gust. Fade the rotor on interruption before the shutters close."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 620584, plank, grit)
    # Three blades pass the rising axle, each cutting the air a little faster.
    g.ring(0, 620, 91, 137, .11, rise=19, decay=.65)
    g.air(0, 625, 190, 325, .083, crest=.65, q=3)
    for i, t in enumerate((0, 216, 371)):
        g.air(t, 171-25*i, 820+190*i, 220, .16+.025*i, crest=.22)
        g.ring(t, 122-13*i, 362+34*i, 196, .16, rise=7)
        g.grain(t, 79, grit, .24, .81+.17*i, 6+13*i)
    # The hub shutters close and pressure builds behind them.
    g.grain(500, 94, plank, .44, 1.26, 4)
    g.ring(500, 104, 721, 649, .096)
    g.air(500, 200, 307, 1350, .13, crest=.79)
    # The leading edge lifts snow. Lower eddies roll down the slope after it.
    g.ring(700, 274, 140, 91, .23, rise=4)
    g.grain(700, 163, grit, .38, .78, 4)
    g.air(700, 237, 1670, 380, .19, crest=.11)
    g.air(700, 438, 413, 160, .27, crest=.18)
    g.air(865, 335, 299, 112, .17, crest=.33)
    return g.finish()

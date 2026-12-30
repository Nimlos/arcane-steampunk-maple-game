"""Pressure Line. Fade the entire voice if interrupted before release."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 245891, plank, grit)
    # Opposite clamps bite, then the valve chatters faster under load.
    for ms, hz in ((0, 343), (136, 276)):
        g.grain(ms, 72, plank, .44, hz / 220, 4, 2400, .6)
        g.ring(ms, 112, hz, hz * .92, .29)
        g.ring(ms, 79, hz * 4.1, hz * 4, .105)
    for i, ms in enumerate((220, 296, 360, 415, 461, 500, 533, 561, 585, 606, 625)):
        g.air(ms, 48, 480 + 104*i, 760 + 115*i, .066 + .007*i, .18, 3)
        g.ring(ms, 43, 251 + 33*i, 224 + 31*i, .091)
    # The piston drops and bottoms out even on a miss.
    g.grain(500, 180, grit, .56, -.88, 165, 2300, 110)
    g.air(500, 192, 625, 131, .19, .75)
    g.ring(700, 263, 157, 94, .61)
    g.ring(700, 192, 348, 219, .49)
    g.grain(700, 145, plank, .69, .81, 3, 1950, .7)
    for i, ms in enumerate((733, 838, 944, 1050)):
        g.air(ms, 148, 2780 - 282*i, 860, .18 - .027*i, .14, .78)
        g.air(ms, 122, 490, 188, .14 - .023*i, .16)
    return g.finish()

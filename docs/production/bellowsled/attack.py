"""Runner Dash. The brake releases on the second click. Steam vents even on a miss."""

from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 59761, plank, grit)
    # The pleats rub faster as the boiler flattens against the front stop.
    for i, ms in enumerate((0, 144, 257, 347)):
        width = 158 - 23*i
        g.grain(ms, width, grit, .43, .46 + .08*i, g.roll(4, 33), 950, 6)
        g.air(ms, width, 245 + 42*i, 485 + 62*i, .093, crest=.43, q=4)
        g.ring(ms, width, 205 + 23*i, 165 + 18*i, .14, rise=7)
    for ms, force in ((436, .7), (500, 1)):
        g.grain(ms, 53, plank, .54*force, 1.53, 3, 2650, .6)
        g.ring(ms, 72, 954, 868, .12*force)
        g.ring(ms, 127, 329, 266, .26*force)
    # The runners pick up speed, then sweep past together under a short steam puff.
    g.air(500, 230, 152, 410, .125, crest=.81, q=3)
    g.grain(500, 200, grit, .53, -.75, 156, 1400, 95)
    g.ring(700, 335, 139, 94, .36, rise=3, decay=3)
    g.ring(700, 294, 372, 225, .25, rise=4, decay=3)
    g.air(700, 145, 2450, 1210, .083, crest=.11)
    g.grain(700, 360, grit, .65, .56, 6, 1480)
    g.air(700, 488, 396, 157, .14, crest=.16, q=4)
    return g.finish()

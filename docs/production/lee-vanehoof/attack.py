"""Horn Hammer. Fade on interruption. Both horns strike soil even on a miss."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 514709, plank, grit)
    # The rear hooves brace a little apart as breath fills the hollow horns.
    for ms, weight in ((0, .8), (59 + 5*take, 1)):
        g.grain(ms, 90, plank, .32*weight, 1.24, 3)
        g.grain(ms, 132, grit, .41*weight, .87, 6)
        g.ring(ms, 148, 236, 153, .2*weight)
    g.air(92, 408, 194, 335, .16, crest=.72, q=7)
    g.air(154, 346, 583, 960, .056, crest=.68, q=4)
    g.ring(500, 140, 332, 232, .115, rise=6)
    g.air(500, 200, 820, 165, .16, crest=.8)
    # A single deep knock under two close ivory contacts and splintering frost.
    g.ring(700, 425, 148, 93, .49, decay=5)
    g.ring(700, 245, 302, 196, .36)
    for ms, speed in ((700, .82), (709 + take, 1.05)):
        g.grain(ms, 170, plank, .55, speed, 3, 2400)
        g.ring(ms, 105, 664*speed, 522*speed, .15)
    g.grain(707, 317, grit, .76, .68, 4, 3100)
    g.grain(847, 270, grit, .24, .93, 26, 1900, 17)
    return g.finish()

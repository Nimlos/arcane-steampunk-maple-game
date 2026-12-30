"""Scarp Stamp. Fade the entire voice if interrupted before the hoof lands."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 745931, plank, grit)
    # Test the ledge, then flick the tail up.
    g.grain(0, 112, plank, .31, .76, 4)
    g.ring(0, 165, 162, 119, .18)
    g.ring(0, 125, 349, 280, .16)
    g.air(122, 275, 650, 3100, .094, .57)
    g.air(223, 180, 1600, 760, .086, .26)
    # A glottal snort breaks into uneven pulses as the hoof drops.
    g.air(500, 177, 1080, 370, .18, .24, 2)
    for i, ms in enumerate((500, 512, 525, 539, 555, 574, 597, 625)):
        g.ring(ms, 35, 405 - 16*i, 252, .19 - .014*i, decay=2.7)
        g.air(ms, 24, 790, 460, .13 - .011*i)
    # One broad stomp. The clay splits in successively smaller ridges.
    g.grain(700, 205, plank, .74, .59, 3, 2100, .6)
    g.ring(700, 386, 154, 93, .54)
    g.ring(700, 233, 327, 213, .43)
    g.air(700, 485, 342, 137, .26, .07, 2.4)
    for ms, force in ((700, .62), (758, .42), (837, .29), (941, .18), (1068, .09)):
        g.grain(ms, 124, grit, force, g.roll(.68, 1.33), g.roll(2, 45), 2300)
        g.ring(ms, 77, g.roll(490, 780), 320, .18*force)
    return g.finish()

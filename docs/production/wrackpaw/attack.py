"""Kelp Lash. Fade the entire voice on interruption, including the gravel tick."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 81437, plank, grit)
    # Weed pulls free in little gulps as the shell rises from the shallows.
    g.ring(0, 110, 228, 408, .16, rise=5)
    g.air(0, 485, 195, 875, .105, crest=.81, q=2.3)
    g.grain(128, 362, grit, .39, speed=-.52, offset=192, rise=200)
    for ms in (71, 216, 302, 362, 406, 431):
        hz = g.roll(260, 610)
        g.ring(ms, 54, hz, hz*1.82, .115, rise=3)
    g.ring(500, 94, 324, 196, .15)
    g.air(500, 200, 1240, 310, .15, crest=.64)
    # The wet fronds fan out at full reach, even on a miss.
    g.ring(700, 190, 149, 101, .31, rise=3)
    g.ring(700, 126, 374, 201, .24, rise=2)
    g.air(700, 203, 720, 210, .23, crest=.055, q=.85)
    g.grain(706, 163, grit, .52, speed=.83, cutoff=2100)
    for ms in (729, 767, 836, 935):
        g.ring(ms, 56, g.roll(355, 705), g.roll(780, 1240), .082)
    g.grain(1070, 36, plank, .22, speed=1.86, offset=4, cutoff=3550, rise=.6)
    return g.finish()

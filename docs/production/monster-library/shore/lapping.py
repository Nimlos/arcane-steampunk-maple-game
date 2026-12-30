"""One shallow stroke per paddle or tail flick. Let the wake settle between strokes."""

from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 70651, plank, grit, duration=200)
    if take == 1:  # Mud skipper presses a broad fin into the shallows.
        g.air(0, 39, 1330, 510, .115, crest=.11)
        g.air(0, 101, 350, 184, .17, crest=.19)
        g.ring(4, 57, 98, 144, .12, rise=5)
        g.air(24, 126, 680, 285, .078, crest=.37)
    else:  # Glacial fish cuts the surface and throws a finer spray.
        g.air(0, 56, 1060, 2680, .096, crest=.26)
        g.air(0, 83, 480, 252, .14, crest=.23)
        g.ring(8, 48, 132, 186, .085, rise=4)
        g.air(17, 108, 1460, 410, .087, crest=.31)

    # Trapped bubbles rise in pitch as they break, thinning out behind the fin.
    for start in (5, 11, 16, 23, 31, 39, 50, 64, 82, 105, 129):
        hz = g.roll(410, 1250) * (1 if take == 1 else 1.65)
        gain = g.roll(.056, .135) * (1 - start / 150)
        g.ring(start + g.roll(-2, 2), 17000 / hz, hz, hz * 1.32, gain)
    return g.finish()

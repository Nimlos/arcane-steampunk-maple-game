"""Burr Cast. Fade on interruption. The stem recoils on every throw."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 664427, plank, grit)
    # The cap folds and each spine catches the next one sooner.
    g.air(0, 495, 940, 2630, .051, crest=.76)
    for i, t in enumerate((0, 137, 244, 328, 395, 445, 478)):
        g.grain(t, 108-i*12, grit, .31, .87+i*.13, g.roll(3, 32), 3200)
        g.grain(t, 32, plank, .24, 1.37+i*.09, 3, 2600)
        g.ring(t, 39, 495+i*68, 340+i*49, .113)
    g.ring(500, 140, 226, 364, .17, decay=2.6)
    g.air(500, 192, 480, 1480, .083, crest=.68)

    # Spring back at launch. Each turn of the departing burr fans the air.
    g.grain(700, 122, plank, .43, .87, 3)
    g.ring(700, 228, 140, 96, .29)
    g.ring(700, 172, 386, 214, .32)
    g.ring(754, 128, 208, 305, .106, rise=13)
    for i in range(13):
        g.air(705+20*i+1.25*i*i, 32+3*i, 1540-71*i, 1010-44*i,
              .113*(1-i/13), crest=.36, q=3.7)
    return g.finish()

"""Rime Mudspring packs slush in its cheeks and coughs the plug free."""

from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 81763, plank, grit)
    # A mouthful of ice crunches inside a deepening gulp.
    g.air(0, 480, 610, 205, .14, .58, 3)
    for ms, hz in ((0, 430), (143, 346), (255, 305), (338, 254)):
        g.ring(ms, 158, hz, hz * .61, .19, 7)
        g.grain(ms, 111, grit, .56, g.roll(.76, 1.16), g.roll(4, 33), 3640)
        g.ring(ms + g.roll(21, 49), 43, 452, 988, .069)
    # Throat seals. A moment of held pressure before the plug gives way.
    g.grain(500, 94, grit, .53, -.83, 106, 2340)
    g.ring(500, 172, 142, 309, .24, 5)
    g.ring(700, 295, 182, 98, .36)
    g.ring(700, 211, 424, 201, .39)
    g.air(700, 245, 1100, 257, .24, .056)
    g.grain(700, 157, grit, .6, .93, 4, 2510)
    for ms in (716, 741, 783, 849, 961):
        g.ring(ms, 69, g.roll(205, 384), g.roll(540, 860), .14)
    g.air(825, 343, 446, 195, .078, .22, 3)
    return g.finish()

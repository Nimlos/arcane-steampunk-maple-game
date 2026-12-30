"""Crag Podskip braces its tail, springs and snaps both heels forward."""

from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 53149, plank, grit)
    # Padded tail pat, then a short drag as the haunches load.
    g.grain(0, 98, plank, .37, .82, 4, 930)
    g.ring(0, 150, 166, 106, .22)
    g.ring(0, 124, 350, 240, .24)
    g.grain(160, 312, grit, .41, .61, 8, 1350, 108)
    g.air(278, 215, 260, 525, .11, .71, 3)

    # A breathy squeak curls sharply up on release.
    g.ring(500, 94, 530, 1190, .13, 14, 1.7)
    g.air(500, 111, 780, 1460, .11, .39, 6)
    g.ring(500, 112, 325, 142, .23)
    g.air(512, 213, 755, 215, .21, .66)

    # The legs reach full extension a fraction apart, even on a miss.
    for ms, force, pitch in ((700, 1, 1), (742 + take * 4, .78, .87)):
        g.grain(ms, 72, plank, .62 * force, 1.42 * pitch, 3, 2350, .6)
        g.ring(ms, 134, 154 * pitch, 111 * pitch, .26 * force)
        g.ring(ms, 96, 358 * pitch, 278 * pitch, .36 * force)
        g.ring(ms, 47, 815 * pitch, 621 * pitch, .12 * force)
    g.grain(851, 216, grit, .24, .83, 16, 1100, 28)
    return g.finish()

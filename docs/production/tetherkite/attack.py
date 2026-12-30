"""Line Sweep. Fade the reel and cable together if interrupted."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 41953, plank, grit)
    # A pawl skips faster over the teeth as the brass weight draws out line.
    for ms in (0, 105, 189, 257, 312, 357, 394, 425, 452, 476):
        speed = 1 + ms / 750
        force = g.roll(.84, 1.12)
        g.grain(ms, 31, plank, .29 * force, speed, 4, 2600, .45)
        g.ring(ms, 28, 1320, 920, .094 * force, .35)
        g.ring(ms, 50, 392, 290, .115 * force)
    g.grain(500, 140, grit, .44, 1.12, 8, 2200)
    g.ring(500, 164, 285, 116, .19)
    g.air(500, 200, 540, 2040, .085, .76)
    # The brake arrests the spool. The free span keeps vibrating on a miss.
    g.grain(700, 133, plank, .48, .82, 3)
    g.ring(700, 210, 156, 99, .32)
    g.ring(700, 145, 303, 224, .23)
    g.ring(700, 472, 416, 318, .19, 6, 3)
    g.ring(700, 291, 839, 643, .087, 3, 3)
    g.air(700, 158, 1750, 390, .104, .12)
    return g.finish()

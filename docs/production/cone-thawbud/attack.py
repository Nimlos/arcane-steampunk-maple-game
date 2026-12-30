"""Root Spring. Fade the entire cue if the cone's windup is interrupted."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 504266, plank, grit)
    # Pairs of overlapping bark scales flatten faster as the root winds up.
    for i, ms in enumerate((0, 153, 273, 362, 425)):
        speed = 1.05 + .12*i
        g.grain(ms, 53, plank, .37, speed, g.roll(2, 8), 2300, .6)
        g.ring(ms, 84, 335 + 28*i, 242 + 23*i, .16)
        g.grain(ms + g.roll(13, 25), 41, grit, .42, speed, 11, 2800)
    g.air(158, 342, 190, 590, .09, crest=.81, q=4)
    g.ring(500, 198, 155, 359, .21, rise=7, decay=2)
    g.grain(500, 195, grit, .54, -.73, 147, 1400, 64)
    # Root kicks free at full extension. The cone bounces on its own heel.
    for ms, force, speed in ((700, 1, 1), (944, .45, 1.16), (1083, .19, 1.29)):
        g.grain(ms, 94, plank, .58*force, .77*speed, 4, 1150)
        g.ring(ms, 186/speed**2, 169*speed, 101*speed, .32*force, rise=3)
        g.ring(ms, 131/speed**2, 392*speed, 218*speed, .39*force)
    g.air(700, 230, 760, 230, .11, crest=.11)
    return g.finish()

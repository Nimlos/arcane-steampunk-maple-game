"""Seed Ring. Two stalks draw tight, then the pods split even on a miss."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 127440, plank, grit)
    # Kernels knock in pairs as the space between the coils closes.
    for i, start in enumerate((0, 157, 282, 377, 448)):
        for t, hz in ((start, 310 + 19*i), (start + 47 - 6*i, 427 + 22*i)):
            g.grain(t, 30, plank, .22, g.roll(1.6, 2.3), 4, 2600, .45)
            g.ring(t, 56, hz*1.23, hz, .155, .6)
    g.ring(500, 140, 212, 337, .21, 4)
    g.grain(500, 185, grit, .41, -.75, 156, 1400, 108)

    # The larger pod opens first. Give each shell its own cavity and recoil.
    for t, hz, force in ((700, 225, 1), (768 + take*3, 296, .85)):
        g.ring(t, 161, 167, 107, .28*force, 3)
        g.ring(t, 123, hz*2.35, hz, .51*force)
        g.grain(t, 73, plank, .48*force, hz/204, 3, 2100, .5)
        g.air(t, 38, 1820, 710, .124, .13)
    for i, start in enumerate((799, 812, 834, 858, 891, 936, 994, 1063, 1146)):
        t, gain = start + g.roll(-5, 5), .18 - .017*i
        g.ring(t, 31, g.roll(1120, 1800), 680, gain, .35)
        g.grain(t, 20, grit, gain*2, 2.2, g.roll(3, 60), 3700, .45)
    return g.finish()

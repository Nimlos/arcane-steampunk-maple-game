"""Shell Drop. Start at bill lift and fade the whole cue if interrupted."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 846019, plank, grit)
    for at, level in ((0, .86), (167, 1)):
        g.air(at, 164, 385, 195, .26 * level, .33)
        g.grain(at + 24, 108, grit, .41 * level, .79, 10, 1250)
        g.ring(at + 41, 106, 153, 99, .20 * level, 8)
    g.grain(368, 86, plank, .45, 1.36, 0, 2050)
    g.ring(368, 82, 818, 706, .17)
    g.ring(368, 111, 394, 343, .31)

    # A throaty descending squawk breaks into the shell's wobble in flight.
    g.air(500, 207, 463, 228, .36, .34, 5)
    g.ring(500, 196, 434, 251, .32, 29, 1.3)
    g.ring(500, 181, 868, 505, .14, 33, 1.5)
    g.air(510, 169, 1470, 710, .13, .39, 3)
    g.air(700, 334, 289, 126, .28, .13)
    g.ring(700, 178, 157, 105, .31, 5)
    for i, at in enumerate((700, 732, 768, 810, 858, 915, 983, 1062)):
        gain = .78 ** i
        g.grain(at, 35, grit, .46 * gain, 1.42, g.roll(8, 41), 2410)
        g.ring(at, 49, g.roll(1170, 1340), 1020, .13 * gain)
        g.ring(at, 79, 548, 452, .23 * gain)
    return g.finish()

"""Skipping Burr. Fade the whole stalk on interruption. The seed can miss."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 603271, plank, grit)
    # Loose seeds chatter against the shell as the reed bows.
    g.air(0, 500, 660, 240, .13, crest=.54, q=5)
    for ms in (0, 27, 85, 172, 190, 245, 354, 388, 419, 437):
        speed = (1.7 - ms / 850) * g.roll(.91, 1.09)
        g.grain(ms, 31, plank, .22, speed, g.roll(2, 9), 2700)
        g.ring(ms, 57, 354 * speed, 269 * speed, .12)
    g.ring(500, 172, 324, 196, .21, rise=6)
    g.grain(500, 191, grit, .36, -.78, 159, 1300, rise=142)

    # Dry cork release, stalk recoil and the slowing wobble of the flat burr.
    g.grain(700, 51, plank, .54, 1.38, 3, 3100, rise=.6)
    g.ring(700, 68, 784, 305, .48, rise=.7)
    g.ring(700, 150, 153, 107, .28)
    g.air(713, 436, 989, 363, .11, crest=.19)
    for i in range(14):
        ms = 735 + 18*i + 1.06*i*i
        gain = (.21 if i % 2 == 0 else .14) * (1 - i/14)
        g.ring(ms, 44, 454 - 11*i, 309 - 6*i, gain, rise=3)
        g.grain(ms, 25, plank, gain, g.roll(1.2, 1.65), 7)
    return g.finish()

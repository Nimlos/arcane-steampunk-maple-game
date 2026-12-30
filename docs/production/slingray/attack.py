"""Slingray's Cargo Drop. Fade on interruption. The crate lands even on a miss."""

from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 38159, plank, grit)
    # The motor sags under load. Links seat more slowly as the chain goes taut.
    for ratio, gain in ((1, .14), (2.01, .11), (2.96, .07)):
        g.ring(0, 528, 136*ratio, 101*ratio, gain, rise=180, decay=.12)
    for ms in (0, 57, 123, 201, 294, 402, 500):
        force = g.roll(.8, 1.15) if ms < 500 else 1.9
        g.grain(ms, 53, grit, .26*force, 1.34, g.roll(4, 33), 3100, .6)
        g.ring(ms, 75, 792, 765, .077*force)
        g.ring(ms+8, 47, 1450, 1420, .045*force)
    # The winch spins free and air builds beneath the falling crate.
    g.ring(500, 151, 218, 394, .14)
    g.air(500, 201, 710, 245, .24, crest=.81)
    # Hollow boards, brass catch, then a soft knock from the loose cargo.
    g.grain(700, 244, plank, .87, .78, 3, 2350, .5)
    g.ring(700, 378, 139, 94, .42, decay=5)
    g.ring(700, 240, 289, 232, .33)
    g.ring(700, 143, 385, 353, .21)
    g.ring(700, 173, 981, 960, .135)
    g.ring(700, 94, 1713, 1671, .077)
    g.grain(804+take*9, 130, plank, .24, 1.03, 3, 1080)
    return g.finish()

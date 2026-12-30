"""Tamper Drop. Fade the entire lift if interrupted. The shoe always hits stone."""

from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 86731, plank, grit)
    # The loaded gear slows as the rack climbs, then the pawl catches twice.
    for ms in (0, 34, 72, 115, 163, 219, 284):
        g.grain(ms, 54, plank, .21, .86, g.roll(2, 11), 1020)
        g.ring(ms, 69, 259, 209, g.roll(.12, .17))
        g.ring(ms, 92, 136, 117, .11)
    for ms, force in ((351, .77), (435, 1)):
        g.grain(ms, 64, plank, .45 * force, 1.37, 3, 2400)
        g.ring(ms, 85, 390, 345, .22 * force)
        g.ring(ms, 58, 1128, 1096, .08 * force)
    g.ring(500, 101, 225, 126, .19)
    g.air(500, 200, 980, 249, .115, crest=.81)

    # A short iron edge, then the slab loads the casing and loose chips settle.
    g.grain(700, 123, plank, .72, .82, 3, 2650, .4)
    g.ring(700, 123, 926, 879, .13, rise=.4)
    g.ring(700, 234, 352, 224, .39)
    g.ring(704, 388, 141, 94, .46, rise=4)
    g.ring(773, 198, 274, 196, .16, rise=6)
    for ms, gain in ((708, .53), (813, .34), (887, .16)):
        g.grain(ms, 115, grit, gain, g.roll(.85, 1.26), g.roll(4, 33), 3100)
    return g.finish()

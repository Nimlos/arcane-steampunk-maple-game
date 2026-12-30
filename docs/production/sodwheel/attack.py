"""Furrow Break. The cutter throws turf even when the Traveller clears it."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 73961, plank, grit)
    # Pairs of teeth chatter against the guard, then bite into the bank.
    for ms in (0, 124, 230, 320, 393, 451, 500, 543, 582, 618, 652):
        force = (.54 + ms / 1350) * g.roll(.86, 1.1)
        g.grain(ms, 54, plank, .38 * force, .75 + ms / 1600, 4)
        g.ring(ms, 71, 274, 194, .17 * force)
        g.ring(ms + 14, 33, 947, 788, .059 * force)
    g.air(500, 200, 190, 540, .18, crest=.69)
    g.grain(500, 200, grit, .91, -.82, 167, rise=110)
    g.ring(500, 188, 96, 142, .16, rise=11, decay=1.6)
    # The ridge shears off. Loose soil falls away as the axle unloads.
    g.grain(700, 231, grit, 1.22, .72, 6, cutoff=2300)
    g.ring(700, 230, 153, 94, .39)
    g.ring(700, 154, 357, 216, .32)
    g.air(700, 190, 760, 202, .21, crest=.09)
    for ms, gain in ((823, .45), (877, .31), (968, .18)):
        g.grain(ms, 113, grit, gain, g.roll(.8, 1.35), g.roll(9, 41))
    return g.finish()

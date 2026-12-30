"""Pearl Cast. Start as the pearl appears and fade the voice on interruption."""

from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 81573, plank, grit)
    # Fronds fold in quick succession, drawing two gulps through the gills.
    for ms in (0, 52, 97, 137, 171):
        g.grain(ms, 65, grit, .18, .86, g.roll(4, 43), 1300, 8)
        g.air(ms, 54, 780, 430, .055)
    for ms, hz in ((183, 166), (362, 232)):
        g.air(ms - 32, 142, 225, 710, .09, .54, 3)
        g.ring(ms, 124, hz, hz * 1.94, .24, 11, 3)
    g.ring(500, 177, 154, 111, .14, 8, 2)
    g.air(500, 194, 265, 530, .12, .73, 2.4)

    # The water column recoils as the shell clicks through the crown.
    g.ring(700, 221, 193, 103, .43)
    g.ring(700, 147, 391, 231, .36)
    g.grain(700, 52, plank, .39, 1.68, 3, 3800, .45)
    g.ring(701, 44, 1973, 1531, .18, .35)
    g.air(704, 203, 930, 285, .11)
    for ms, gain in ((788, .16), (823, .12), (896, .09), (969, .056)):
        hz = g.roll(285, 557)
        g.ring(ms, 79, hz, hz * 1.76, gain, 4)
    return g.finish()

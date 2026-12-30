"""Tusk Scoop. The boar tears up turf even when the Traveller slips behind."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 72931, plank, grit)
    # The tusks drag low. Uneven throat pulses excite both hollow tusks.
    g.grain(0, 340, grit, .56, .54, 6, 1250)
    g.air(0, 490, 410, 195, .085, .38, 3)
    for ms, force in ((0, .6), (83, .84), (154, 1), (219, .92), (293, .76), (376, .55)):
        g.ring(ms, 124, 139, 93, .22*force, 12, 2)
        g.ring(ms, 124, 278, 186, .16*force, 12, 2)
        g.ring(ms, 124, 417, 279, .11*force, 12, 2)
    for hz in (333, 342):
        g.ring(68, 441, hz, hz-17, .071, 130, 1)
    # Dig down, then lift. The roots tear in successively smaller clumps.
    g.grain(500, 198, grit, .58, -.72, 152, 1100, 75)
    g.air(500, 224, 172, 580, .115, .73)
    g.ring(700, 339, 158, 91, .39)
    g.ring(700, 266, 346, 202, .28)
    g.grain(700, 173, plank, .53, .58, 4, 1050)
    g.air(700, 465, 385, 147, .14, .16)
    for ms, gain in ((700, .87), (764, .65), (849, .44), (971, .22)):
        g.grain(ms, 208, grit, gain, g.roll(.68, 1.24), g.roll(3, 42), 2200)
    return g.finish()

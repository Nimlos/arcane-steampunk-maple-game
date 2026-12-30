"""Orchard Break. Fade the entire wake if the crown fin drops out of sight."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 627623, plank, grit)
    # The submerged roll accelerates, knocking floating fruit together.
    for ms, force in ((0, .66), (158, .76), (281, .91), (387, 1)):
        g.ring(ms, 198, 124, 96, .24*force, rise=22, decay=2.7)
        g.air(ms, 165, 211, 365, .16*force, crest=.38, q=3)
        g.grain(ms+41, 68, plank, .24*force, g.roll(.91, 1.33), 3, 1080)
    # The crown lifts a wall of water that folds over the bank.
    g.grain(500, 198, grit, .56, -.74, 148, 1850, 115)
    g.air(500, 200, 320, 1170, .15, crest=.81)
    g.ring(700, 321, 153, 94, .46, rise=4)
    g.ring(700, 211, 356, 201, .32, rise=2)
    g.air(700, 485, 670, 204, .24, crest=.09, q=.78)
    g.air(700, 266, 3150, 825, .107, crest=.06)
    # Pockets of air escape along the flank before and after the tail slap.
    for _ in range(35):
        hz = g.roll(330, 1220)
        g.ring(g.roll(722, 1112), 66, hz, hz*1.65, g.roll(.04, .13), rise=3)
    g.grain(932, 96, plank, .48, .82, 2, 1750)
    g.air(932, 192, 2360, 480, .16, crest=.06)
    g.ring(932, 163, 305, 123, .26)
    return g.finish()

"""Breaker Breach. Start on fin lift and fade on interruption, even mid-draw."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 158643, plank, grit)
    # The snout pulls water down as the sail shudders faster in the current.
    g.air(0, 504, 310, 108, .32, crest=.68, q=2)
    for i, start in enumerate((48, 155, 246, 322, 384)):
        g.grain(start, 86, grit, .39, .55 + i*.09, offset=12, cutoff=1280, rise=9)
        g.air(start, 79, 690, 325, .13, crest=.2)
    # Forward thrust opens a broad wake just ahead of the jaws.
    g.air(500, 449, 98, 148, .48, crest=.47, q=2.2)
    g.air(500, 418, 195, 392, .39, crest=.46, q=1.6)
    g.grain(700, 92, plank, .86, 1.36, cutoff=3480, rise=.6)
    g.ring(700, 125, 398, 211, .52)
    g.ring(700, 295, 148, 93, .41, rise=5, decay=3)
    # Foam hisses briefly, leaving scattered bubbles in the returning water.
    g.air(707, 210, 2700, 830, .27, crest=.13, q=.85)
    g.air(758, 429, 582, 181, .19, crest=.28)
    for start in (804, 837, 889, 975, 1054):
        hz = g.roll(420, 1150)
        g.ring(start, 53, hz, hz*1.52, .11, rise=2)
    return g.finish()

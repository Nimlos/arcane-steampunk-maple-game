"""Mist Roll. Fade the entire breath on interruption. Dew trails even a miss."""

from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 971173, plank, grit)
    # Wet folds brush together as the hollow cap draws in air.
    g.air(0, 545, 185, 394, .18, crest=.76, q=3.8)
    for ms in (0, 92, 175, 247, 308, 360, 403, 439):
        g.grain(ms, 88, grit, .31, -.79, g.roll(90, 150), 2350, 12)
        g.air(ms, 51, 1850, 890, .048, crest=.35)
    # The skirt seals at the roots. Pressure builds behind it.
    g.ring(500, 140, 347, 201, .16, rise=4)
    g.air(500, 194, 292, 152, .18, crest=.58, q=2.6)
    # The puff rolls outward, shedding smaller beads as it thins.
    g.ring(700, 278, 147, 96, .29, rise=6)
    g.ring(700, 188, 358, 208, .22, rise=4)
    g.air(700, 475, 423, 157, .27, crest=.14)
    for n, ms in enumerate((721, 759, 815, 893, 991, 1094)):
        strength = .78**n
        g.air(ms, 100, 1460, 576, .105 * strength)
        g.ring(ms, 44, g.roll(680, 960), 1510, .079 * strength, rise=3)
    return g.finish()

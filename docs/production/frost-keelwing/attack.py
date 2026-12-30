"""Split Wake. Fade on interruption. Both waves break even on a miss."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 83147, plank, grit)
    # Keep the Keelwing's shortening downstrokes under a crust of ice.
    for start, span in ((0, 228), (252, 183)):
        g.air(start, span, 148, 88, .33, .34, 2.4)
        g.air(start, span, 392, 190, .31, .41)
        g.grain(start + 48, 96, grit, .27, 1.21, cutoff=2300, rise=19)
    g.air(500, 207, 620, 181, .44, .68)
    g.air(500, 192, 1540, 430, .12, .61, 2.6)
    # One padded clap launches both wakes. Their crests arrive apart.
    g.grain(700, 108, plank, .54, .62, cutoff=830, rise=4)
    g.ring(700, 188, 146, 92, .37, rise=6)
    for span, crest, gain in ((222, .23, .42), (480, .48, .34)):
        g.air(700, span, 139, 86, gain, crest, 2.1)
        g.air(700, span, 354, 164, gain, crest)
        g.air(700, span, 1290, 510, gain * .35, crest + .10)
    return g.finish()

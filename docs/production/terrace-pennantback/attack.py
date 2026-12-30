"""Double Stamp. Fade the entire cue if the grazer is interrupted."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 57193, plank, grit)
    # Dry paired hoof taps under the lifting fan.
    for ms, speed in ((0, 1.24), (g.roll(100, 119), 1.07)):
        g.grain(ms, 53, plank, .37, speed, 5, 2900, .6)
        g.ring(ms, 75, 374 * speed, 296 * speed, .19)
        g.ring(ms, 36, 933 * speed, 860 * speed, .074)
    g.air(500, 200, 820, 248, .11, crest=.79)

    # Both forefeet land together. The turf buckles in softer, slower waves.
    g.grain(700, 120, plank, .49, .69, 3, 1840)
    g.grain(700, 245, grit, .41, .61, 2, 1280)
    for ms, hz, force in ((700, 138, .48), (776, 117, .235), (884, 101, .115)):
        g.ring(ms, 260, hz, 90, force, rise=2 if ms == 700 else 13)
        g.ring(ms, 141, hz * 2.45, 202, force * .73, rise=2)
        g.air(ms, 216, hz * 2, 117, force * .42, crest=.21)
    return g.finish()

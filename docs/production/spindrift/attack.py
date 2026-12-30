"""Banking Cut. Fade the entire voice if interrupted at the wing tip."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 67241, plank, grit)
    # Two broad strokes pull the forked tail closed.
    for start, force in ((0, 1), (228, .78)):
        g.air(start, 216, 405, 173, .23 * force, crest=.29)
        g.air(start, 179, 1430, 530, .092 * force, crest=.41)
        g.grain(start, 152, grit, .36 * force, .72, 18, 2200, 24)

    # A narrow whistle catches along the leading edge as the bird banks.
    g.air(355, 145, 540, 860, .11, crest=.84, q=13)
    g.air(500, 200, 860, 375, .21, crest=.39, q=16)
    g.air(500, 330, 441, 174, .27, crest=.53)

    # The wing snaps taut even on a miss. Let the tips flutter in its wake.
    g.grain(700, 75, grit, .66, 1.53, 6, 3300, .6)
    g.ring(700, 177, 174, 107, .32, rise=3)
    g.air(700, 165, 354, 205, .39, crest=.07)
    g.air(700, 106, 1800, 634, .15, crest=.06)
    for start, force in ((752, .18), (829, .11), (946, .058)):
        g.air(start, 180, 504, 157, force, crest=.2)
    return g.finish()

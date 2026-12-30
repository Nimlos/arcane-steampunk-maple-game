"""Chimney Sigh. Fade the entire breath on interruption."""

from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 140839, plank, grit)
    # The wet petals draw together around a hollow stem.
    g.grain(0, 211, grit, .29, -.62, 139, 1200, 24)
    g.air(0, 505, 175, 367, .114, crest=.77, q=3.4)
    g.air(0, 490, 595, 1250, .051, crest=.72)
    for ms in (71, 221, 316, 389):
        g.ring(ms, 46, g.roll(318, 470), 719, .066, rise=4)
    # Pinch the pipe shut and hold pressure for a beat.
    g.ring(500, 139, 352, 201, .16, rise=6)
    g.grain(500, 111, grit, .26, .76, 11, 980)
    # The corky stem pops open. Steam continues past the target.
    g.ring(700, 205, 196, 101, .42, rise=3, decay=5)
    g.ring(700, 128, 419, 231, .31, rise=2)
    g.grain(700, 99, plank, .24, .81, 3, 840)
    g.air(700, 487, 445, 174, .148, crest=.14, q=2.1)
    g.air(700, 365, 2150, 690, .099, crest=.18, q=.86)
    return g.finish()

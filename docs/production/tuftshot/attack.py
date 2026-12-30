"""Burr Spit. Fade the whole voice if interrupted. The burr lands separately."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 83127, plank, grit)
    # Two hollow knocks with a bubble of sap rising inside each one.
    for at, force in ((0, .8), (173, 1)):
        g.grain(at, 74, plank, .39 * force, 1.22, 16, 1250)
        g.ring(at, 132, 341, 215, .29 * force)
        g.ring(at + 12, 72, 388, 761, .15 * force, rise=7)
        g.air(at + 4, 90, 1120, 490, .069 * force)
    # The collar stretches, then the stalk whips forward.
    g.grain(264, 236, grit, .31, -.62, 157, 1250, 105)
    g.air(278, 222, 310, 840, .062, crest=.81, q=6)
    g.ring(500, 165, 190, 122, .16)
    g.air(500, 200, 465, 1350, .115, crest=.77)
    # Split the husk as the bulb recoils. Let the fibres flutter out.
    g.grain(700, 68, plank, .55, 1.46, 22, 3400, .35)
    g.ring(700, 225, 146, 104, .31)
    g.ring(700, 192, 377, 228, .36)
    g.air(700, 134, 2530, 680, .18, crest=.06)
    g.grain(707, 168, grit, .5, .89, 6, 2360)
    g.air(804, 345, 920, 305, .046)
    return g.finish()

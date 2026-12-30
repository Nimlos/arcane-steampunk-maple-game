"""Crosswind Rush. Fade the entire scuff and rush if Vanehoof is interrupted."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 83179, plank, grit)
    # Paw the turf and pull a strip of grass back under the hoof.
    g.grain(0, 76, plank, .44, 1.27, 4)
    g.ring(0, 112, 385, 235, .17)
    g.grain(25, 238, grit, .73, .68, 3, 2400, 29)
    g.air(106, 305, 650, 1820, .068, .42)
    # The shoulder drives forward. The tail cracks taut over the leading hoof.
    g.air(500, 485, 670, 125, .22, .39, .87)
    g.grain(500, 190, grit, .4, -.79, 156, 2100, 119)
    g.air(700, 49, 3450, 960, .18, .07)
    g.ring(700, 53, 1170, 372, .12)
    for at, force in ((700, 1), (778 + take * 6, .69)):
        g.grain(at, 97, plank, .54 * force, .94, 3, 1350)
        g.ring(at, 176, 142, 93, .34 * force)
        g.ring(at, 121, 364, 207, .27 * force)
    g.air(772, 410, 1890, 520, .075, .32, .81)
    return g.finish()

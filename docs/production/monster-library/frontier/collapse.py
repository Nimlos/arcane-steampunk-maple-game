"""One soft fall on defeat. Let the final brush of folded limbs die away."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 63271, plank, grit, duration=800)
    scale, fall = (1.16, 286) if take == 1 else (.95, 348)

    # A breath catches, escapes again, then loses its voice.
    g.air(0, 109, 1680*scale, 890*scale, .084, crest=.13)
    g.air(4, 105, 605*scale, 445*scale, .092, crest=.16, q=4)
    g.air(86, 330, 1180*scale, 420*scale, .075, crest=.21)
    g.air(94, 263, 475*scale, 265*scale, .079, crest=.27, q=5)

    # Limbs buckle just before the flank takes the weight.
    g.grain(fall-108, 146, grit, .28, -.74*scale, 140, 2120, 56)
    g.grain(fall, 211, plank, .49, .60*scale, 2, 680, 9)
    g.ring(fall, 171, 153*scale, 98*scale, .19, rise=7, decay=5)
    g.ring(fall+3, 125, 341*scale, 214*scale, .13, rise=5, decay=5)
    g.air(fall, 230, 318*scale, 176*scale, .116, crest=.09)
    g.grain(fall+22, 234, grit, .43, .71*scale, 5, 1510, 24)
    g.grain(fall+154, 168, grit, .21, .53*scale, 45, 1220, 15)
    g.air(fall+157, 643-fall, 718*scale, 276*scale, .034, crest=.18)
    return g.finish()

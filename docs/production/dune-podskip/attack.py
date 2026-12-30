"""Sand Fan. Fade the entire voice if digging is interrupted."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 620417, plank, grit)
    # Two digging strokes, each with a little hollow paw rebound.
    for paw, speed in ((0, 1.24), (205 + take * 8, .91)):
        g.grain(paw, 175, grit, .56, speed, 6, 3100)
        g.air(paw, 182, 1700, 540, .076, .38)
        for delay, force in ((0, 1), (76 / speed, .58)):
            g.ring(paw + delay, 82, 360 * speed, 235, .17 * force)
            g.grain(paw + delay, 46, plank, .21 * force, speed, 4)
    # The tucked tail unfurls, slapping the wash and throwing a fan of sand.
    g.grain(500, 198, grit, .46, -.79, 159, 1900, 88)
    g.air(500, 200, 320, 980, .14, .82)
    g.ring(700, 215, 143, 102, .45, rise=3)
    g.ring(700, 136, 325, 210, .32)
    g.grain(700, 105, plank, .47, .83, 3, 1500)
    g.air(700, 372, 3500, 1160, .105, .13)
    for i in range(12):
        g.grain(720 + i * 31 + g.roll(0, 14), 36, grit, .24 - .018 * i,
                g.roll(1.3, 1.95), g.roll(4, 95), 4100)
    return g.finish()

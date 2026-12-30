"""Snow Fan. A pair of broad paws packs a ridge and throws it forward."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 875621, plank, grit)
    # Fur brushes the crust twice as the brow dips.
    for start, weight in ((0, .66), (204 + 8*take, 1)):
        g.air(start, 205, 1430, 410, .087*weight, .32)
        g.grain(start, 200, grit, .56*weight, .71, g.roll(4, 27), 2300, 20)
    g.grain(500, 198, grit, .69, -.78, 162, 2400, 139)
    g.air(500, 200, 320, 1030, .13, .77)

    # The paws bottom out in the snow even when the ridge misses.
    g.ring(700, 131, 138, 91, .39, 2)
    g.ring(700, 89, 328, 211, .29, 1)
    g.grain(700, 119, grit, .83, 1.16, 5, 3100)
    g.air(709, 465, 870, 245, .115, .31)
    for i, start in enumerate((732, 787, 858, 951, 1044)):
        speed = 1.23 - .14*i
        g.grain(start, 151, grit, .57 - .094*i, speed, g.roll(4, 33), 2500 - 360*i, 17)
    return g.finish()

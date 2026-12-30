"""Moorjaw's Bucket Bite. Fade the intake on interruption. The bucket closes even on a miss."""

from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 87533, plank, grit)
    # A flooded intake gulps air in smaller pockets as the water draws down.
    g.ring(0, 155, 204, 121, .18, rise=4)
    g.air(0, 500, 485, 159, .118, crest=.79, q=4)
    g.grain(85, 410, grit, .39, -.42, 177, 1150, 230)
    for ms in (32, 173, 274, 358, 407, 441):
        hz = g.roll(225, 390) + ms * .59
        g.ring(ms, 58, hz, hz * 1.65, .103, rise=3)

    # The hinge releases. The water cuts off just before the jaws meet.
    g.grain(500, 110, plank, .44, .75, 4)
    g.ring(500, 172, 295, 141, .23)
    g.air(500, 189, 226, 978, .126, crest=.72)
    g.grain(700, 204, plank, .82, .58, 3, 2520, .6)
    g.ring(700, 382, 139, 94, .46)
    g.ring(700, 227, 292, 217, .34)
    g.ring(702, 94, 884, 792, .14)
    # Water spills back through the teeth, carrying loose stones.
    g.air(719, 457, 1230, 277, .096, crest=.19)
    g.grain(740, 330, grit, .58, .67, 6, 2230)
    for ms in (768, 793, 831, 876, 948, 1040):
        g.grain(ms + g.roll(-9, 9), 46, plank, (1150-ms)/1350, g.roll(1.3, 2.4), 3, 3200)
    return g.finish()

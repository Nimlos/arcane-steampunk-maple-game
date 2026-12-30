"""Shell Charge. The shrew's nose shield rattles even when the player jumps."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 103329, plank, grit)

    def shell(ms, strength):
        hz = g.roll(810, 1190)
        g.grain(ms, 34, plank, .26 * strength, 1.67, 3, 2400, .5)
        g.ring(ms, 84, hz * 1.04, hz, .13 * strength, .6)
        g.ring(ms, 45, hz * 2.37, hz * 2.33, .058 * strength, .4)

    # The loose shells seat one by one above a throaty digging grunt.
    for ms in (0, 157, 265, 342):
        shell(ms, .73)
    g.grain(92, 293, grit, .36, .65)
    g.air(125, 341, 510, 225, .18, .42, 3)
    g.ring(184, 275, 339, 195, .16, 49, 2)
    g.grain(500, 198, grit, .49, 1.12)
    g.air(500, 373, 835, 246, .16, .51)

    # At full stride the prow shudders, then settles in uneven pairs.
    g.ring(700, 232, 159, 108, .27, 4)
    g.ring(700, 175, 353, 241, .23, 2)
    for ms in (700, 769, 858, 970, 1095):
        force = (1175 - ms) / 370
        shell(ms, force)
        shell(ms + g.roll(12, 20), force * .55)
    return g.finish()

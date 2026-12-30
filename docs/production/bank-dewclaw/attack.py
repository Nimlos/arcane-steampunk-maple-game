"""Gravel Sweep. Fade the entire voice if the crab breaks off the warning."""

from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 47963, plank, grit)
    chalk = 1 if take == 1 else .68
    # The hook drags, sticks, then dislodges a ridge of chalk.
    g.ring(0, 115, 377, 305, .12)
    for ms in (0, 127, 215, 307, 361, 414):
        g.grain(ms, 109, grit, .41 * chalk, g.roll(.54, .95), g.roll(4, 37), 2200)
        g.air(ms, 76, 550, 265, .07, .16)
    g.grain(500, 198, grit, .54, -.73, 151, 2900, 57)
    g.air(500, 200, 320, 955, .14, .68)

    # The claw checks against its own shell even on a miss.
    g.grain(700, 122, plank, .44, .81, 6, 2350, .6)
    g.ring(700, 206, 138, 106, .35)
    g.ring(700, 148, 278, 235, .31)
    g.ring(700, 93, 396, 364, .17)
    for ms, force in ((766, .29), (832, .23), (880, .17), (965, .12), (1040, .07)):
        drop = ms + g.roll(-12, 12)
        g.grain(drop, 53, grit, force * chalk, g.roll(1.13, 1.65), 7, 3300)
        g.ring(drop, 32, g.roll(760, 1250), 650, force * .25)
    return g.finish()

"""Cable Pulse. Fade the carriage voice on interruption, even mid-pull."""

from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 521166, plank, grit)
    # Opposite grapples close, then the winch takes up the slack.
    for ms, pitch in ((0, 1), (228, 1.17)):
        g.grain(ms, 78, plank, .44, 1.24 * pitch, 3, 2400, .6)
        g.ring(ms, 112, 354 * pitch, 292 * pitch, .21)
        g.ring(ms, 73, 1230 * pitch, 1195 * pitch, .095, .4)
    g.grain(500, 198, grit, .41, -.76, 158, 1800, 121)
    g.ring(500, 199, 186, 391, .13, 135, .65)
    g.air(500, 200, 470, 1150, .085, .76)

    # The taut line kicks the carriage. Higher modes race down the strands.
    g.grain(700, 138, plank, .53, .84, 4)
    for partial, gain in ((1, .41), (2.03, .32), (3.09, .23)):
        g.ring(700, 392, 131 * partial, 107 * partial, gain, 1.6)
    for i, ms in enumerate((700, 744, 799, 871, 964)):
        hz = (1390 - 189 * i) * g.roll(.98, 1.02)
        g.ring(ms, 185, hz, hz * .87, .105 * .77**i, 3 + 3*i)
        g.air(ms, 137, hz * 1.5, hz, .048 * .72**i, .22, 7)
    return g.finish()

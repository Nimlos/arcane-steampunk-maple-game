"""Pearl Snap. Start when the valves part and fade the voice on interruption."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 469321, plank, grit)
    # The two lips have slightly different ceramic resonances.
    for ms, hz in ((0, 914), (146 + 8*take, 772)):
        g.grain(ms, 34, plank, .26, speed=1.63, cutoff=2950)
        g.ring(ms, 106, hz, hz*.98, .145)
        g.ring(ms, 52, hz*2.39, hz*2.36, .061)
    g.air(28, 477, 280, 1030, .076, crest=.81, q=3.4)
    g.ring(500, 94, 243, 493, .13, rise=9)
    g.air(500, 186, 1140, 259, .107, crest=.68, q=2.7)

    # The sealed cavity kicks as water rushes out around the foot.
    g.grain(700, 119, plank, .52, speed=1.19, cutoff=2900, rise=.6)
    g.ring(700, 223, 141, 103, .27)
    g.ring(700, 168, 334, 262, .31)
    g.ring(700, 82, 911, 881, .16)
    g.air(715, 329, 492, 2095, .127, crest=.31)
    g.grain(763, 251, grit, .23, speed=.73, rise=44)
    for ms in (821, 858, 915, 987, 1054):
        hz = g.roll(398, 967)
        g.ring(ms, 57, hz, hz*1.72, .07*(1100-ms)/279, rise=3)
    return g.finish()

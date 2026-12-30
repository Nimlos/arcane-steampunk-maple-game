"""Shell Rake. A chain pulls ceramic shells under the harvester drum."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 628791, plank, grit)
    # Links catch in pairs as the motor takes up slack.
    for ms in (0, 27, 159, 181, 291, 374, 438):
        hz = g.roll(990, 1260)
        g.grain(ms, 35, plank, .32, 1.63, 3, 3000)
        g.ring(ms, 74, hz, hz*.98, .104)
        g.ring(ms, 36, hz*2.35, hz*2.31, .047)
    g.ring(68, 440, 121, 272, .123, rise=292, decay=.42)
    g.air(90, 410, 189, 510, .14, crest=.82, q=4)
    # The clutch engages, then the rake loads against the road.
    g.grain(500, 94, plank, .57, .93, 2)
    g.air(500, 200, 820, 274, .22, crest=.73)
    g.ring(700, 401, 148, 97, .35, decay=3)
    g.ring(700, 323, 347, 207, .27)
    g.grain(700, 372, grit, .86, .49, 5, 2300)
    g.air(700, 467, 435, 182, .23, crest=.12)
    for ms, gain in ((700, .72), (759, .42), (823, .39), (906, .31), (1012, .22), (1121, .12)):
        g.grain(ms, 66, plank, gain, g.roll(.91, 1.32), 4, 2460)
        g.ring(ms, 74, g.roll(775, 942), 697, gain*.26)
    return g.finish()

"""Ditch Rake. Fade the entire piston stroke if interrupted."""

from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 53173, plank, grit)
    # The valve unseats and the oil cylinder draws air through a narrowing port.
    g.grain(0, 76, plank, .26, 1.32, 4)
    g.ring(0, 134, 345, 227, .13)
    g.air(0, 478, 390, 1590, .068, crest=.81, q=2.4)
    g.grain(82, 374, grit, .31, -.39, 151, 990, rise=230)

    # The three loose tines chatter in sequence as the ram drops.
    for ms, hz in ((500, 934), (552, 1153), (589, 807)):
        g.grain(ms, 40, plank, .34, 1.64, 3, 3150, rise=.6)
        g.ring(ms, 83, hz, hz*.94, .104, rise=.5)
        g.ring(ms+13, 45, hz*1.71, hz*1.69, .045)
    g.air(500, 188, 1060, 266, .106, crest=.67)

    # The frame bottoms out even on a miss. Wet gravel drags behind the teeth.
    g.ring(700, 228, 143, 97, .35)
    g.ring(700, 165, 327, 213, .32)
    g.grain(700, 119, plank, .57, .81, 3, 2080, rise=.6)
    g.air(700, 256, 705, 237, .089, crest=.23)
    for ms, speed in ((700, 1.14), (754, .89), (839, .64), (956, .49)):
        g.grain(ms, 142, grit, .61*speed, speed, g.roll(3, 36), 2670)
        g.ring(ms+6, 65, 395*speed, 672*speed, .056*speed)
    return g.finish()

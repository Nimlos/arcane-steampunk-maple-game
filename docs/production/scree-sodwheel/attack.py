"""Gravel Cast. Cut the whole gesture on interruption. The spray can miss."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 93871, plank, grit)
    # The ratchet stalls, skips a tooth, then scrapes backwards into each click.
    for ms in (0, 39, 101, 218, 314, 382, 432, 469):
        if ms >= 218:
            g.grain(ms - 32, 32, plank, .33, -1.35, 46, rise=22)
        g.ring(ms, 66, 371, 278, g.roll(.12, .19))
        g.ring(ms, 39, 1260, 1180, .068, rise=.4)
        g.grain(ms, 39, grit, .51, 1.26, g.roll(8, 41), cutoff=2850)
    # Chute locks and the wheel loads up against the stone.
    g.grain(500, 94, plank, .51, .88, 3)
    g.ring(500, 196, 102, 139, .17, decay=1.6)
    g.air(500, 200, 197, 827, .22, crest=.74)
    g.grain(500, 200, grit, .83, -.76, 158, rise=133)
    # Brass barrel kicks back. A scattering of gravel rattles over its lip.
    g.ring(700, 241, 147, 98, .36)
    g.ring(700, 181, 354, 239, .32)
    g.ring(700, 151, 822, 794, .107)
    g.air(700, 166, 960, 289, .26, crest=.1)
    for ms, gain in ((700, 1), (721, .85), (753, .64), (798, .47), (854, .31), (943, .15)):
        g.grain(ms, 88, grit, gain, g.roll(.9, 1.6), g.roll(4, 38), cutoff=3300)
        g.ring(ms, 48, g.roll(1030, 1820), 913, gain * .076)
    return g.finish()

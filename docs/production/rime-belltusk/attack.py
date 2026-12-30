"""Rime Shake. Fade the whole gesture if the neck twist is interrupted."""
from sound import Gesture


def render(take, plank, grit):
    g = Gesture(take, 381527, plank, grit)
    # Wool bunches at the shoulders. The neck reverses into a second, harder knock.
    g.grain(0, 340, grit, .56, .48, cutoff=1080, rise=18)
    g.air(0, 478, 380, 1060, .105, crest=.65)
    g.grain(298, 200, grit, .38, -.79, offset=165, cutoff=1400, rise=72)
    for ms, force, pitch in ((500, .69, 1.13), (700, 1, 1)):
        g.grain(ms, 95, plank, .44*force, 1.26*pitch, cutoff=2900)
        g.ring(ms, 180, 148, 101, .31*force)
        g.ring(ms, 205, 316*pitch, 273*pitch, .36*force)
        g.ring(ms, 126, 819*pitch, 793*pitch, .13*force)

    # A throaty snort carries under the scattering ice.
    g.air(700, 387, 485, 172, .3, crest=.14, q=2.6)
    g.air(708, 302, 1510, 610, .14, crest=.23)
    g.grain(700, 188, grit, .46, 1.38, cutoff=4270)
    for n in range(19):
        ms = 700 + n*10 + .62*n*n + g.roll(0, 9)
        hz = g.roll(1620, 4160)
        g.ring(ms, 64, hz, hz*.95, .115 - .005*n, rise=.4)
        g.air(ms, 26, hz, 970, .072 - .003*n, crest=.08)
    return g.finish()

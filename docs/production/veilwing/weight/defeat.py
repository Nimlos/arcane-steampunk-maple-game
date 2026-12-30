"""Veilwing defeat B. One falling call replaces the surviving chirrup."""

from math import cos, exp, sin, sqrt, tanh, tau
from random import Random

RATE = 44100


def render(take, original, plank, grit):
    """Mix 42 ticks of mono 44.1 kHz audio before matching to A."""
    if take not in (1, 2):
        raise ValueError(take)
    scale, catch = (1, 121) if take == 1 else (.93, 147)
    roll = Random(26081 + 73 * take).uniform

    # Keep the open beak and the feather tips. Soften the upper partials.
    soft = 0.
    edge = 1 - exp(-tau * 1580 / RATE)
    out = []
    for sample in original:
        soft += edge * (sample - soft)
        out.append(.2 * sample + .8 * soft)

    def air(start, crest, end, high, low, level, scuff=0):
        # The lowest band is turbulent air. For the upper band, stretch
        # Kenney's snow friction through the stroke, skipping the footfall.
        first = round(start * RATE / 1000)
        length = round(end * RATE / 1000) - first
        peak = (crest - start) / (end - start)
        x1 = x2 = y1 = y2 = 0.
        part = []
        for i in range(length):
            u = i / length
            if scuff:
                pos = RATE * (.008 + .138 * (1 - u if scuff < 0 else u))
                j = int(pos)
                x = grit[j] + (pos - j) * (grit[j + 1] - grit[j])
            else:
                x = roll(-1, 1)
            w = tau * scale * (high + (low - high) * u) / RATE
            k = sin(w) / (2 * 1.9)
            y = (k * (x - x2) + 2 * cos(w) * y1 - (1 - k) * y2) / (1 + k)
            x2, x1, y2, y1 = x1, x, y1, y
            envelope = sin(tau / 4 * min(u / peak, (1 - u) / (1 - peak))) ** 2
            part.append(y * envelope)
        gain = level / sqrt(sum(y * y for y in part) / length)
        for i, y in enumerate(part, first):
            out[i] += gain * y

    # The last push loses pressure with the break in the bird's voice.
    air(0, 52, catch, 151, 92, .112)
    air(0, 48, catch, 380, 241, .135, scuff=1)
    air(catch, catch + 52, 285, 332, 209, .072, scuff=-1)

    # Tick 18. The primaries slide together. A wider, lower wake follows
    # the fold and disappears in flight, with no landing or wooden stop.
    air(300, 363, 480, 373, 222, .142, scuff=1)
    air(300, 398, 604, 145, 78, .116)
    air(392, 472, 621, 284, 168, .072, scuff=-1)
    return [tanh(x) for x in out]

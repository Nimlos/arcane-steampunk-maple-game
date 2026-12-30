"""Talon Dive B. Start at crest lift and fade the whole voice on interruption.
A miss carries the same air and feather sounds. Damage has its own voice.
"""

from math import cos, sin, sqrt, tanh, tau
from random import Random

RATE = 44100


def _frame(ms):
    return round(ms * RATE / 1000)


def render(take, original, plank, grit):
    """Shape 72 ticks of mono 44.1 kHz audio before matching to A."""
    if take not in (1, 2):
        raise ValueError(take)
    roll = Random(53881 + take).uniform
    scale = 1 if take == 1 else .937
    out = original.copy()

    # Round off the top of the warning. Overlap short half-speed pieces
    # of the bird's own voice so the lower rasp follows each pitch bend.
    throat = [0.] * _frame(500)
    half = _frame(22)
    for centre in range(_frame(100), len(throat), half):
        for i in range(centre - half, min(centre + half, len(throat))):
            j, frac = divmod(i + centre, 2)
            x = original[j] + .5 * frac * (original[j + 1] - original[j])
            throat[i] += x * (.5 + .5 * cos(tau * (i - centre) / (2 * half)))

    low = 0.
    for i, rasp in enumerate(throat):
        low += .21 * (original[i] - low)
        voice = max(0, min(1, (i - _frame(100)) / half, (len(throat) - i) / half))
        out[i] = .34 * original[i] + .74 * low + .79 * rasp * voice

    def rush(start, crest, end, high, low, q, gain):
        # Turbulence falls in pitch as the breast passes the listener.
        # A broad band higher up carries the movement on small speakers.
        x1 = x2 = y1 = y2 = 0.
        for i in range(_frame(start), _frame(end)):
            ms = i * 1000 / RATE
            u = (ms - start) / (end - start)
            w = tau * scale * (high + u * (low - high)) / RATE
            k = sin(w) / (2 * q)
            x = roll(-1, 1)
            y = (sqrt(3 * k) * (x - x2) + 2 * cos(w) * y1 + (k - 1) * y2) / (1 + k)
            x2, x1, y2, y1 = x1, x, y1, y
            rise = min((ms - start) / (crest - start), (end - ms) / (end - crest))
            out[i] += gain * tanh(y) * sin(tau * rise / 4) ** 2

    # Wing tuck at 500 ms. Build pressure ahead of the three talon tips
    # at 700 ms and let the air trail them through the end of the rake.
    rush(500, 666, 900, 148, 79, 2.6, .48)
    rush(503, 682, 869, 387, 182, 1.8, .51)
    rush(900, 1000, 1200, 148, 74, 2.1, .26)
    rush(900, 988, 1150, 369, 168, 1.5, .28)

    # Draw the recorded friction backwards into the rush, then forwards
    # as the primaries spread. Omit the wood and the hard footfall attack.
    gain = .78 if take == 1 else .5
    for start, offset, speed in ((500, 133, -.47), (900, 8, .55)):
        first, at = _frame(offset), _frame(start)
        n = _frame(248)
        low = 0.
        for i in range(n):
            pos = first + i * speed
            j = int(pos)
            x = grit[j] + (pos - j) * (grit[j + 1] - grit[j])
            low += .027 * (x - low)
            out[at + i] += gain * (x - low) * sin(tau * i / (2 * n)) ** 2
    return out

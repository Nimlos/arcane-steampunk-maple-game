"""Pruning Strike study. Start with the amber eye, fade out on interruption.
The shears close even on a miss. Damage to the Traveller has its own sound.
"""

from math import cos, exp, sin, sqrt, tanh, tau
from random import Random

RATE = 44100
RELEASE_MS = 600
CLOSE_MS = 750
LATCH_MS = 1100


def _frame(ms):
    return round(ms * RATE / 1000)


def render(take: int) -> list[float]:
    """Two dry mono takes at 44.1 kHz, before peak trim."""
    if take not in (1, 2):
        raise ValueError(take)
    roll = Random(70231 + take).uniform
    scale = 1.0 if take == 1 else .967
    out = [0.0] * _frame(1300)

    def ring(ms, hz, gain, decay):
        start = _frame(ms)
        for i in range(start, min(len(out), start + _frame(8 * decay))):
            t = (i - start) / RATE
            out[i] += gain * sin(tau * hz * scale * t) * exp(-1000 * t / decay)

    def scrape(ms, duration, high, low, gain, crest):
        # Glide a band of friction noise along the blade or coil.
        start, n = _frame(ms), _frame(duration)
        x1 = x2 = y1 = y2 = 0.0
        for i in range(n):
            u = i / n
            angle = tau * (high + (low - high) * u) / RATE
            k = sin(angle) / 3
            x = roll(-1, 1)
            y = (sqrt(3 * k) * (x - x2) + 2 * cos(angle) * y1 + (k - 1) * y2) / (1 + k)
            x2, x1, y2, y1 = x1, x, y1, y
            envelope = min(u / crest, (1 - u) / (1 - crest))
            out[start + i] += gain * y * envelope

    # As the spring tightens the teeth pass faster. Let the same teeth
    # roughen the rising whine, then leave a short breath before release.
    teeth = 12 if take == 1 else 14
    phase = 0.0
    previous = -1
    for i in range(_frame(RELEASE_MS)):
        u = i / _frame(RELEASE_MS)
        turn = teeth * (.47 * u + .53 * u * u)
        if int(turn) != previous:
            previous = int(turn)
            ms = i * 1000 / RATE
            force = roll(.8, 1.2) * (1 - .38 * u)
            ring(ms, 461, .18 * force, 11)
            ring(ms, 1817, .14 * force, 6)
            scrape(ms, 12, 3400, 1700, .055 * force, .1)
        tension = sin(tau * turn)
        phase += tau * scale * (425 + 680 * u + 16 * tension) / RATE
        whine = sin(phase) + .42 * sin(1.038 * phase) + .28 * sin(2.63 * phase)
        envelope = min(1, u / .13, (1 - u) / .062)
        out[i] += whine * envelope * (.07 + .11 * u) * (1 + .21 * tension)

    # Spring unloads into the downward sweep. The edges rub as they pass.
    sweep = CLOSE_MS - RELEASE_MS
    ring(RELEASE_MS, 313, .31, 19)
    ring(RELEASE_MS, 2431, .19, 9)
    scrape(RELEASE_MS, sweep, 1550, 220, .16, .64)
    scrape(RELEASE_MS + 36, sweep - 36, 4900, 1850, .089, .88)

    # Two thin blades meet and rebound. Keep the low end free for the jacket.
    scrape(CLOSE_MS, 21, 6700, 2600, .22, .05)
    for hz, gain, decay in ((741, .26, 13), (1435, .31, 20), (2374, .25, 28),
                            (2438, .14, 33), (3623, .18, 12), (5341, .11, 6)):
        ring(CLOSE_MS, hz, gain, decay)
        ring(CLOSE_MS + 6 + take, hz, -.32 * gain, .8 * decay)

    # A muted brass double catch marks the opening as the head lifts.
    for delay, weight in ((0, .6), (19 + take, 1)):
        at = LATCH_MS + delay
        scrape(at, 12, 2200, 970, .07 * weight, .12)
        ring(at, 337, .21 * weight, 15)
        ring(at, 955, .14 * weight, 12)
        ring(at, 1448, .10 * weight, 9)

    return [tanh(x) for x in out]

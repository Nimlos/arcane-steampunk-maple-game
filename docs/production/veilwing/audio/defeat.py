"""Veilwing defeat. Replace the hit chirrup on the killing blow."""

from math import cos, exp, sin, sqrt, tanh, tau
from random import Random

RATE = 44100


def _frame(ms):
    return round(ms * RATE / 1000)


def render(take: int) -> list[float]:
    """Return one dry 700 ms mono take at 44.1 kHz, before peak trim."""
    if take not in (1, 2):
        raise ValueError("expected defeat take 1 or 2")
    roll = Random(26080 + take).uniform
    scale, catch = (1.0, 121) if take == 1 else (0.93, 147)
    out = [0.0] * _frame(700)

    # The beak is already open. Both sides of the syrinx start together,
    # lose pressure, then one catches briefly before the voice gives out.
    left = right = jitter = 0.0
    for i in range(_frame(300)):
        ms = 1000 * i / RATE
        u = ms / 300
        choke = exp(-((ms - catch) / 21) ** 2)
        flutter = sin(tau * (7 * u - 2 * u * u))
        jitter = 0.976 * jitter + roll(-10, 10)
        hz = scale * (455 + 675 * (1 - u)**1.6 - 120 * choke + 31 * flutter + jitter)
        left += tau * hz / RATE
        right += tau * hz * (1.038 + 0.17 * u) / RATE
        voice = sin(left) + 0.48 * sin(2 * left) + 0.16 * sin(3 * left)
        rasp = 0.51 * sin(right) + 0.23 * sin(2 * right)
        breath = min(1, ms / 7, (300 - ms) / 118) * (1 - 0.48 * u)
        out[i] = breath * (0.27 + 0.05 * flutter) * (1 - 0.88 * choke) * (voice + rasp)

    def rustle(start, crest, end, hz, q, gain):
        # Band-pass the breath or feather noise, fading each end to zero.
        w = tau * hz / RATE
        k = sin(w) / (2 * q)
        drive = sqrt(3 * k)
        a = 2 * cos(w)
        x1 = x2 = y1 = y2 = 0.0
        for i in range(_frame(start), _frame(end)):
            ms = 1000 * i / RATE
            u = min((ms - start) / (crest - start), (end - ms) / (end - crest))
            x = roll(-1, 1)
            y = (drive * (x - x2) + a * y1 - (1 - k) * y2) / (1 + k)
            x2, x1, y2, y1 = x1, x, y1, y
            out[i] += gain * y * sin(tau * u / 4)**2

    rustle(0, 24, 164, 2380 * scale, 2.8, 0.068)
    rustle(catch - 30, catch + 50, 344, 1100 * scale, 1.8, 0.051)

    # The primaries slide shut on tick 18. Only receding air follows.
    for j in range(8):
        at = 300 + 14 * j + roll(0, 6)
        rustle(at, at + 9, at + roll(28, 54), roll(1800, 3500), 2.5, 0.09 - j * 0.008)
    rustle(300, 360, 515, 820, 1.4, 0.078)
    rustle(320, 427, 635, 425, 1.3, 0.063)
    rustle(385, 497, 700, 202, 1.1, 0.048)
    return [tanh(x) for x in out]

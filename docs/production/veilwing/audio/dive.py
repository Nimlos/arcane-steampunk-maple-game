"""Veilwing talon dive. Start at crest lift and fade on interruption.
The rush past the player is the same on a miss. Damage has its own cue.
"""

from math import cos, sin, sqrt, tanh, tau
from random import Random

RATE = 44100


def _frame(ms):
    return round(ms * RATE / 1000)


def render(take: int) -> list[float]:
    """Two dry mono takes spanning the 72 ticks of the dive."""
    if take not in (1, 2):
        raise ValueError("expected dive take 1 or 2")
    roll = Random(83910 + take).uniform
    scale = 1.0 if take == 1 else 0.937
    out = [0.0] * _frame(1200)

    def air(start, crest, end, first_hz, last_hz, q, gain):
        # A moving band of wind. Let its width track its centre frequency
        # while the pressure follows the stroke.
        x1 = x2 = y1 = y2 = 0.0
        for i in range(_frame(start), _frame(end)):
            ms = i * 1000 / RATE
            u = (ms - start) / (end - start)
            w = tau * scale * (first_hz + (last_hz - first_hz) * u) / RATE
            k = sin(w) / (2 * q)
            x = roll(-1, 1)
            y = (sqrt(3 * k) * (x - x2) + 2 * cos(w) * y1 + (k - 1) * y2) / (1 + k)
            x2, x1, y2, y1 = x1, x, y1, y
            rise = min((ms - start) / (crest - start), (end - ms) / (end - crest))
            out[i] += gain * y * sin(tau * rise / 4) ** 2

    # A breath as the crest rises. The two sides of the syrinx catch
    # together as the beak opens, then pull apart into a ragged falling cry.
    air(0, 76, 146, 640, 1620, 1.1, 0.053)
    air(94, 151, 486, 3200, 1470, 2.2, 0.086)
    left = right = jitter = 0.0
    for i in range(_frame(100), _frame(500)):
        t = i / RATE - 0.1
        u = t / 0.4
        rise = min(1, u / (0.18 if take == 1 else 0.23))
        jitter = 0.978 * jitter + roll(-13, 13)
        flutter = sin(tau * (18 * t + 21 * t * t))
        hz = scale * (790 + 835 * rise**0.6 - 805 * u**1.8 + 34 * flutter + jitter)
        left += tau * hz / RATE
        right += tau * hz * (1.021 + 0.092 * u) / RATE
        voice = sin(left) + 0.43 * sin(2 * left) + 0.16 * sin(3 * left)
        rasp = 0.4 * sin(right) + 0.2 * sin(2 * right)
        breath = min(1, t / 0.028, (1 - u) / 0.37)
        out[i] += (voice + rasp) * breath * (0.29 - 0.08 * u + 0.04 * flutter)

    # Wing tuck at tick 30. The pressure crests just ahead of the feet.
    air(500, 534, 589, 1770, 690, 1.1, 0.09)
    air(500, 669, 789, 193, 875, 1.6, 0.22)
    air(542, 682, 900, 920, 165, 1.2, 0.16)
    air(566, 677, 754, 790, 2820, 3.2, 0.11)

    # Three tips cut the air from tick 42. Leave the low end to the jacket.
    for delay, gain in ((0, 0.16), (14, 0.14), (31, 0.095)):
        at = 700 + delay
        air(at, at + 7, at + 54, roll(3950, 5050), 1380, 4.7, gain)

    # The wing fans back out at tick 54, reaching level at tick 60.
    air(900, 1000, 1200, 505, 138, 1.2, 0.14)
    air(919, 984, 1095, 1200, 415, 1.5, 0.09)
    for j in range(8):
        at = 945 + j * 17 + roll(-5, 5)
        air(at - 12, at, at + 46, roll(2150, 3690), 1100, 2.2, roll(0.03, 0.07))

    return [tanh(x) for x in out]

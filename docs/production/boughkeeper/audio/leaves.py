"""Wet leaves lift as the basket clears the traveller. Play once per opening."""

from math import cos, exp, sin, sqrt, tanh, tau
from random import Random

RATE = 44100


def render(take: int) -> list[float]:
    """Return one mono shake and the droplets it flings off. Times in seconds."""
    if take not in (1, 2):
        raise ValueError("expected leaves take 1 or 2")
    rng = Random(5380 + take)
    between = rng.uniform
    duration, lift = (0.470, 0.061) if take == 1 else (0.520, 0.073)
    out = [0.0] * round(RATE * duration)

    def rustle(at, length, hz, gain, attack):
        # A broad band of noise per leaf. Scale for equal energy as the
        # centre frequency changes from the bend of a blade to its tip.
        angle = tau * hz / RATE
        k = sin(angle) / 2.8
        a = 2 * cos(angle) / (1 + k)
        b = (k - 1) / (1 + k)
        level = gain * sqrt(3 * k / (1 + k))
        x1 = x2 = y1 = y2 = 0.0
        start, n = round(RATE * at), round(RATE * length)
        for i in range(n):
            x = between(-1, 1)
            y = level * (x - x2) + a * y1 + b * y2
            x2, x1, y2, y1 = x1, x, y1, y
            u = i / n
            envelope = min(u / attack, (1 - u) / (1 - attack))
            out[start + i] += y * sin(0.25 * tau * envelope) ** 2

    # One sweep. The whole cluster turns, then individual leaves flick back
    # in uneven bunches, growing brighter as the tips catch up.
    rustle(0, 0.165, 690, 0.085, 0.23)
    rustle(0.011, 0.222, 2700, 0.056, 0.36)
    for at, hz, weight in ((0, 1250, 0.9), (lift, 2250, 1), (2 * lift, 3100, 0.58)):
        rustle(at, 0.098, hz, 0.14 * weight, 0.28)
        for _ in range(13):
            t = at + between(0.005, 0.045)
            rustle(t, between(0.007, 0.030), between(1700, 6400),
                   weight * between(0.075, 0.19), 0.11)

    # A fine spray breaks up into separate drops. Give the larger drops
    # a short rising bubble under the splash, damped within milliseconds.
    for j in range(32):
        u = (j + between(0, 0.85)) / 32
        t = 0.119 + (duration - 0.160) * u ** 1.65
        gain = between(0.06, 0.145) * (1 - 0.42 * u)
        rustle(t, between(0.005, 0.014), between(2900, 6500), gain, 0.08)
        hz = between(1150, 3250)
        decay = between(0.002, 0.005)
        start = round(t * RATE)
        for i in range(round(8 * decay * RATE)):
            s = i / RATE
            phase = tau * hz * s * (1 + 0.09 * s / decay)
            out[start + i] += 2.1 * gain * sin(phase) * exp(-s / decay)

    return [tanh(1.3 * x) for x in out]

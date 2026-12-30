"""Boughkeeper surviving hit. Strike the casing, then rock the mana globe."""

from math import exp, sin, tanh, tau
from random import Random

RATE = 44100
# Plate tuning, first wash and return in ms, pressure on the return, end in ms.
_TAKES = (
    (1.00, 81, 206, .55, 324),
    (1.03, 72, 196, .43, 307),
    (.97, 91, 217, .64, 341),
)


def render(take: int) -> list[float]:
    """Return one unscaled dry mono take at 44.1 kHz."""
    if take not in (1, 2, 3):
        raise ValueError("expected take 1, 2 or 3")
    tune, wash, back, pressure, end = _TAKES[take - 1]
    roll = Random(86070 + take).uniform
    out = [0.0] * round(end * RATE / 1000)

    def ring(start, hz, decay, level, rise=.3, bend=0):
        """One damped mode. Bubbles accelerate as they break the surface."""
        first = round(start * RATE / 1000)
        phase = roll(-1.6, 1.6)
        for i in range(first, min(len(out), first + round(8 * decay * RATE / 1000))):
            t = (i - first) * 1000 / RATE
            env = (1 - exp(-t / rise)) * exp(-t / decay)
            out[i] += level * env * sin(phase)
            phase += tau * hz / RATE * (1 + bend * (1 - exp(-t / decay)))

    def rustle(start, rise, decay, level, cutoff):
        """Short filtered friction at the strike or along the wet glass."""
        first = round(start * RATE / 1000)
        top = bottom = 0.0
        for i in range(first, len(out)):
            t = (i - first) * 1000 / RATE
            top += cutoff * (roll(-1, 1) - top)
            bottom += .06 * (top - bottom)
            out[i] += level * (top - bottom) * (1 - exp(-t / rise)) * exp(-t / decay)

    # A thin wall flexes over a hollow body. Close pairs give a little
    # roughness to the metal as the edge springs back against its rivets.
    rustle(0, .23, 5, 1.45, .68)
    rustle(3, 1, 13, .80, .35)
    for hz, decay, level in (
        (313, 15, .55), (526, 23, .42), (861, 30, .30), (889, 26, .21),
        (1473, 32, .19), (2092, 20, .17), (2139, 22, .10), (3730, 9, .12),
    ):
        ring(roll(0, .8), hz * tune, decay, level * roll(.86, 1.14))
    ring(1, 455, 8, .52, .75, -.44)
    rustle(14, .3, 4, .55, .63)

    # The liquid banks in poses 2 and 5. A pocket of trapped air breaks
    # into smaller bubbles, followed by a much lighter wash on the return.
    for start, weight in ((wash, 1), (back, pressure)):
        rustle(start - 17, 15, 32, .70 * weight, .22)
        ring(start, 2428, 24, .12 * weight, 2)
        ring(start + 3, 3851, 13, .07 * weight, 1)
        ring(start + 4, roll(285, 365), 12, .48 * weight, 2, .89)
        ring(start + roll(19, 28), roll(465, 586), 10, .24 * weight, 2, .75)
        for _ in range(34):
            lag = roll(0, 79)
            hz = roll(630, 2480)
            gain = roll(.025, .11) * exp(-lag / 54)
            ring(start + lag, hz, 6900 / hz, gain * weight, .45, roll(.11, .42))

    # Ease the sharpest peaks and taper the last ripples to silence.
    dc = 0.0
    for i, x in enumerate(out):
        x = tanh(1.18 * x)
        dc += .009 * (x - dc)
        out[i] = (x - dc) * min(1, (len(out) - 1 - i) / (.018 * RATE))
    return out

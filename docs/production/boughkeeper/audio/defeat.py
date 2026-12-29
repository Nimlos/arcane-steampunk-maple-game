"""Boughkeeper defeat. The last tooth seats on the first unlit eye frame."""

from math import cos, exp, sin, tanh, tau
from random import Random

RATE = 44100
CATCH_MS = 600

# Milliseconds from the killing blow. The pawl drops through fewer teeth
# on the second take. Leave the last gap long enough to hear the lock.
_TEETH = (
    (26, 49, 74, 102, 133, 168, 208, 254, 309, 377, 467),
    (31, 58, 88, 122, 161, 206, 259, 322, 398, 489),
)


def _frame(ms):
    return round(ms * RATE / 1000)


def _resonate(out, force, modes, scale):
    """Excite fixed modes of one part. Each tuple gives Hz, decay ms, gain."""
    for hz, decay, gain in modes:
        angle = tau * hz * scale / RATE
        radius = exp(-1000 / (RATE * decay))
        a, b = 2 * radius * cos(angle), radius * radius
        drive = gain * sin(angle)
        y1 = y2 = 0.0
        for i, x in enumerate(force):
            y = drive * x + a * y1 - b * y2
            out[i] += y
            y2, y1 = y1, y


def render(take: int) -> list[float]:
    """Return one dry mono take at 44.1 kHz, before peak trim."""
    if take not in (1, 2):
        raise ValueError(take)
    roll = Random(88071 + take).uniform
    scale = 1.0 if take == 1 else .966
    out = [0.0] * _frame(950)
    case = out.copy()
    pawl = out.copy()
    tooth = out.copy()

    def strike(part, ms, strength, width):
        # A hard edge followed by rough, uneven contact along the face.
        start = _frame(ms)
        part[start] += strength
        for j in range(_frame(5 * width)):
            part[start + j] += strength * roll(-1, 1) * exp(-j / _frame(width)) * .19

    strike(case, 0, 1.0, 2.8)
    strike(tooth, 0, .51, .9)
    strike(pawl, roll(6, 9), .63, 1.6)
    previous = 0
    for ms in _TEETH[take - 1] + (CATCH_MS,):
        # Friction builds on the rising flank, then cuts out in free travel.
        start = _frame(previous + (ms - previous) * .28)
        end = _frame(ms - 1.8)
        for i in range(start, end):
            u = (i - start) / (end - start)
            pawl[i] += roll(-1, 1) * u * .052 * (1 - ms / 925)

        if ms == CATCH_MS:
            strike(tooth, ms, .89, 1.4)
            strike(pawl, ms, 1.13, 2.5)
            strike(case, ms, 1.16, 3.2)
        else:
            strength = roll(.57, .81) * (1 - ms / 1550)
            strike(tooth, ms, strength, .65)
            strike(pawl, ms, strength * .64, .93)
            strike(tooth, ms + roll(2.1, 4.7), -strength * .34, .48)
        previous = ms

    _resonate(out, tooth, ((941, 8, .26), (1763, 10, .34), (2872, 6, .25),
                           (4129, 3, .19), (5761, 2, .14)), scale)
    _resonate(out, pawl, ((389, 11, .33), (663, 16, .22), (1221, 7, .23),
                          (2197, 4, .14)), scale)
    _resonate(out, case, ((154, 28, .52), (278, 39, .38), (453, 24, .24),
                          (796, 48, .17), (817, 39, .12), (1893, 21, .12)), scale)

    dc = 0.0
    for i, x in enumerate(out):
        soft = tanh(x) * min(1, i / 9)
        dc += .007 * (soft - dc)
        out[i] = (soft - dc) * min(1, (len(out) - 1 - i) / _frame(25))
    return out

"""Boughkeeper hook plant. Dry mono strap and latch, one voice per grip."""

from math import cos, exp, sin, sqrt, tanh, tau
from random import Random

RATE = 44100
# Contact and rebound delay (ms), scale of the casting, brightness, length (ms).
_PLANTS = (
    (25, 6.2, 1.00, 1.00, 110),
    (29, 6.6, 0.97, 0.56, 106),
    (23, 5.6, 1.02, 0.90, 112),
)


def _frames(ms):
    return round(ms * RATE / 1000)


def render(take: int) -> list[float]:
    """Return one unnormalised gesture. Alternate 1 or 3 with the muted 2."""
    if take not in (1, 2, 3):
        raise ValueError("expected hook take 1, 2 or 3")
    plant, bounce, scale, edge, length = _PLANTS[take - 1]
    rng = Random(23147 + take)
    out = [0.0] * _frames(length)

    def strike(at, hz, gain, decay):
        start = _frames(at)
        for i in range(start, min(len(out), start + _frames(8 * decay))):
            t = (i - start) / RATE
            out[i] += gain * sin(tau * hz * t) * exp(-1000 * t / decay)

    def grain(at, duration, hz, gain):
        # Band-pass the rub and close down as pressure comes off the surface.
        angle = tau * hz / RATE
        k = sin(angle) / 3.2
        a, b = 2 * cos(angle) / (1 + k), (k - 1) / (1 + k)
        level = gain * sqrt(3 * k / (1 + k))
        x1 = x2 = y1 = y2 = 0.0
        start, n = _frames(at), _frames(duration)
        for i in range(n):
            x = rng.uniform(-1, 1)
            y = level * (x - x2) + a * y1 + b * y2
            x2, x1, y2, y1 = x1, x, y1, y
            u = i / n
            out[start + i] += y * sin(tau * 0.25 * min(u / 0.18, (1 - u) / 0.82))**2

    # As the strap pulls taut its fibres slip in shorter, closer bunches.
    grain(0, plant + 4, 640, 0.056)
    for fraction, load in ((0.04, 0.5), (0.32, 0.8), (0.55, 1), (0.73, 0.75), (0.87, 0.5)):
        at = plant * fraction + rng.uniform(-0.6, 0.6)
        grain(at, 10 - 5 * fraction, rng.uniform(900, 1450), 0.084 * load)
        strike(at, rng.uniform(300, 385), 0.17 * load, 4.6)
        strike(at, rng.uniform(680, 785), 0.086 * load, 2.8)

    # The hook hits its stop, then seats. Both impacts excite the same brass.
    # Damp the upper modes quickly so only the load lingers under the click.
    grain(plant, 3.6, 3250, 0.13 * edge)
    grain(plant, 23, 480, 0.095)
    for hz, gain, decay in (
        (188, 0.43, 16), (337, 0.29, 12), (621, 0.17, 10),
        (955, 0.22, 9.5), (1448, 0.23, 8), (1583, 0.14, 6.6),
        (2371, 0.18, 5.2), (3549, 0.13, 3), (4933, 0.07, 1.6),
    ):
        if hz > 800:
            gain *= edge
            decay *= sqrt(edge)
        at = plant + rng.uniform(0, 0.42)
        strike(at, hz * scale, gain, decay)
        strike(at + bounce, hz * scale, gain * 0.34, decay * 0.68)

    # Soften the attack, remove DC and ease the last vibrations to silence.
    dc = 0.0
    for i, x in enumerate(out):
        y = tanh(x)
        dc += 0.009 * (y - dc)
        out[i] = (y - dc) * min(1, (len(out) - i - 1) / _frames(8))
    return out

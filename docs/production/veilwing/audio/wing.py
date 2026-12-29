"""One Veilwing downstroke. Trigger as the wing starts down, level at 120 ms."""

from math import cos, sin, sqrt, tanh, tau
from random import Random

RATE = 44100
# End of wake (ms), wing colour and spread of the trailing feathers (ms), seed.
_TAKES = ((310, 1.00, 13, 51924), (290, 1.09, 11, 51927), (330, 0.94, 15, 51929))


def render(take: int) -> list[float]:
    """Return one unnormalised 44.1 kHz mono beat, including the air behind it."""
    if take not in (1, 2, 3):
        raise ValueError("expected wing take 1, 2 or 3")
    end, colour, spread, seed = _TAKES[take - 1]
    rng = Random(seed)
    out = [0.0] * round(RATE * end / 1000)

    def brush(start, crest, stop, high, low, q, gain):
        # Sweep a band of air down in frequency as the wing passes. Compensate
        # for its narrowing bandwidth so pressure follows the envelope.
        x1 = x2 = y1 = y2 = 0.0
        for i in range(round(start * RATE / 1000), round(stop * RATE / 1000)):
            t = i * 1000 / RATE
            u = min((t - start) / (crest - start), (stop - t) / (stop - crest))
            fall = min(1, max(0, (t - crest + 37) / 85))
            hz = high + (low - high) * fall * fall * (3 - 2 * fall)
            w = tau * hz * colour / RATE
            k = sin(w) / (2 * q)
            x = rng.uniform(-1, 1)
            y = (k * (x - x2) + 2 * cos(w) * y1 - (1 - k) * y2) / (1 + k)
            x2, x1, y2, y1 = x1, x, y1, y
            out[i] += gain * sqrt(3 / k) * y * sin(tau * u / 4) ** 2

    # A short fabric pull gives way to the broad pressure of the whole wing.
    brush(0, 9, 64, 1850, 820, 1.2, 0.075)
    brush(4, 66, 146, 960, 550, 1.4, 0.105)
    brush(30, 120, 213, 720, 245, 1.35, 0.28)
    brush(72, 120, end, 315, 135, 1.15, 0.22)

    # The long primaries slip past each other in quick, uneven succession.
    for j, gain in enumerate((0.05, 0.07, 0.11, 0.12, 0.085, 0.055, 0.035)):
        at = 120 + (j - 3) * spread + rng.uniform(-3, 3)
        hz = rng.uniform(1800, 3900)
        brush(at - 10, at, at + rng.uniform(24, 49), hz, hz * 0.57, 2.4, gain)

    return [tanh(x) for x in out]

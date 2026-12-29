"""Loose scree under a Veilwing's shadow. Play once when the shadow passes."""

from math import exp, sin, tanh, tau
from random import Random

RATE = 44100
# Duration and four stone trails (start, bounce interval, pitch scale, gain).
_TAKES = (
    (490, ((5, 74, 0.91, 0.95), (27, 119, 1.37, 0.74), (61, 85, 1.64, 0.59), (122, 157, 1.08, 0.83))),
    (540, ((5, 74, 0.91, 0.95), (39, 119, 1.37, 0.74), (88, 85, 1.64, 0.59), (145, 178, 1.21, 0.83))),
)
_MODES = ((635, 0.26, 4.8), (1435, 0.38, 3.6), (2260, 0.28, 2.5), (3820, 0.21, 1.7))


def render(take: int) -> list[float]:
    """Return one mono scatter, with all timings in milliseconds."""
    if take not in (1, 2):
        raise ValueError("expected stone take 1 or 2")
    between = Random(49620 + take).uniform
    duration, trails = _TAKES[take - 1]
    out = [0.0] * round(RATE * duration / 1000)

    def grit(at, length, gain):
        # A short scrape across the cliff face. Two low passes isolate the
        # rough upper mids, leaving the low end clear for a landed hit.
        start, n = round(at * RATE / 1000), round(length * RATE / 1000)
        fast = slow = 0.0
        edge = between(0.39, 0.66)
        for i in range(n):
            x = between(-1, 1)
            fast += edge * (x - fast)
            slow += 0.12 * (x - slow)
            u = i / n
            out[start + i] += gain * (fast - slow) * min(1, 24 * u) * (1 - u)**2

    def pebble(at, gap, scale, gain):
        # Each stone keeps its resonances as it bounces. The intervals
        # contract with the height of each rebound.
        modes = [(hz * scale * between(0.94, 1.06), level, decay / scale)
                 for hz, level, decay in _MODES]
        for _ in range(4):
            grit(at, 11 / scale, gain)
            grit(at + between(2, 6), 15 / scale, 0.51 * gain)
            for hz, level, decay in modes:
                start = round((at + between(0, 0.5)) * RATE / 1000)
                for i in range(round(7 * decay * RATE / 1000)):
                    t = i / RATE
                    out[start + i] += gain * level * sin(tau * hz * t) * exp(-1000 * t / decay)
            at += gap
            gap *= 0.62
            gain *= 0.61

    # A lip of gravel shifts all at once, then breaks into separate trails.
    grit(0, 128, 0.38)
    for _ in range(62):
        u = between(0, 1)
        grit(4 + 227 * u**1.6, between(3, 19), (1 - 0.6 * u) * between(0.15, 0.49))

    for trail in trails:
        pebble(*trail)

    # Strip the low thump left by many short impulses pushing the same way.
    low = 0.0
    for i, x in enumerate(out):
        y = tanh(x)
        low += 0.018 * (y - low)
        out[i] = (y - low) * min(1, (len(out) - i - 1) / 220)
    return out

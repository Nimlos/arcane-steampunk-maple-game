"""Veilwing downbeat B. The wing pushes a soft pocket of air past the listener."""

from math import cos, exp, sin, tau

RATE = 44100
# Sweep in Hz, scuff speed, source time at crest (s), initial phase, scuff gain.
_TAKES = (
    (131, 98, 0.94, 0.025, 5.2, 2.7),
    (136, 104, 1.03, 0.019, 2.0, 1.95),
    (126, 94, 0.85, 0.021, 6.0, 3.2),
)


def render(take, original, plank, grit):
    """Keep A's feather brushes and put the air crest at the level wing, 120 ms."""
    if take not in (1, 2, 3):
        raise ValueError("expected wing take 1, 2 or 3")
    high, low, speed, offset, phase, grain = _TAKES[take - 1]
    # Leave the plank out of flight. Only the feather roots take the strain.
    out = []
    soft = 0.0
    edge = 1 - exp(-tau * 2800 / RATE)

    # Read Kenney's snow scuff backwards into the beat. A broad band around
    # 280 Hz keeps the small irregular folds without the footstep's crunch.
    w = tau * 280 / RATE
    k = sin(w) / (2 * 1.1)
    x1 = x2 = y1 = y2 = 0.0
    for i, sample in enumerate(original):
        t = i / RATE - 0.120
        pos = (offset - t * speed) * RATE
        j = int(pos)
        x = 0.0
        if 0 <= pos < len(grit) - 1:
            x = grit[j] + (pos - j) * (grit[j + 1] - grit[j])
        y = (k * (x - x2) + 2 * cos(w) * y1 - (1 - k) * y2) / (1 + k)
        x2, x1, y2, y1 = x1, x, y1, y

        # Round the air in and release it more slowly into the existing wake.
        u = min(1.0, abs(t) / (0.067 if t < 0 else 0.089))
        pressure = cos(tau * u / 4) ** 2
        fall = min(1.0, max(0.0, (t + 0.046) / 0.109))
        phase += tau * (high + (low - high) * fall) / RATE
        air = 0.29 * sin(phase) + 0.10 * sin(2.15 * phase + 0.6)
        soft += edge * (sample - soft)
        out.append(0.42 * sample + 0.58 * soft + pressure * (air + grain * y))
    return out

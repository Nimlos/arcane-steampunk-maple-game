"""Both boots meet the ground, then the short cape settles."""

import math
import random

from dsp import RATE, layer, noise, tone


def land(hard: bool, variant: int) -> list[float]:
    rng = random.Random(740 + 10 * hard + variant)
    between = rng.uniform
    duration = 0.265 if hard else 0.195
    out = [0.0] * round(RATE * duration)

    # A long drop plants the feet closer together in time and excites a
    # lower, longer resonance. Keep an upper knock for small speakers.
    gap = between(0.018, 0.029) if hard else between(0.032, 0.047)
    decay = 0.031 if hard else 0.020
    for start, weight in [(0, 1.0), (gap, between(0.68, 0.91))]:
        pitch = between(107, 129) if hard else between(136, 158)
        layer(out, noise(rng, 0.16, 86, 330), start, 0.54 * weight, 0.002, decay)
        layer(out, tone(0.12, pitch, decay), start, 0.62 * weight, 0.0015, 0.055)
        layer(out, noise(rng, 0.07, 530, 2200), start, 0.26 * weight, 0.0007, 0.011)

    # A brief skid with scattered grit under the trailing boot.
    layer(out, noise(rng, 0.12, 880, 3150), gap, 0.14, 0.014, 0.030)
    for _ in range(14 if hard else 9):
        start = gap + between(0, 0.066)
        layer(out, noise(rng, 0.014, 1500, 4600), start, between(0.05, 0.14), 0.0004, 0.002)

    layer(out, noise(rng, duration, 350, 1250), gap, 0.16, 0.052, duration / 4)
    return [math.tanh(x) for x in out]

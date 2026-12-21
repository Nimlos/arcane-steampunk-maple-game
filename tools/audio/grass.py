"""Grass parting under a boot, with a brush of blades after contact."""

import math
import random

from dsp import RATE, layer, noise


def grass(variant: int) -> list[float]:
    rng = random.Random(8120 + variant)
    between = rng.uniform
    duration = 0.125
    out = [0.0] * round(RATE * duration)

    # Let the boot make the impact. The tips sweep across the leather first,
    # then the denser, darker brush of the bent stems fills out the stroke.
    sweep = between(0.030, 0.040)
    tips = noise(rng, duration, 1800, 4800)
    stems = noise(rng, duration, 650, 2000)
    for i in range(len(out)):
        t = i / RATE
        brush = 0.13 * tips[i] * math.exp(-((t - sweep) / 0.021) ** 2)
        brush += 0.12 * stems[i] * math.exp(-((t - sweep - 0.022) / 0.033) ** 2)
        out[i] = brush * min(1, t / 0.011)

    # Clumps slip past the sole together. A few tips flick back at release.
    for start, weight in [(0.007, 0.54), (sweep, 1.0), (sweep + 0.024, 0.82),
                          (sweep + 0.056, 0.5)]:
        for _ in range(rng.randint(7, 12)):
            t = start + between(0, 0.015)
            blade = noise(rng, 0.018, between(800, 2300), between(2900, 5900))
            layer(out, blade, t, weight * between(0.09, 0.19), 0.0004, between(0.001, 0.004))

    return [math.tanh(1.7 * x) for x in out]

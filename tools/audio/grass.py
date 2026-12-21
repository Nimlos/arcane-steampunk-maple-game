"""Soft turf compression and blades brushing past a moving boot."""

import math
import random

from dsp import RATE, layer, noise


def grass(variant: int) -> list[float]:
    rng = random.Random(8120 + variant)
    between = rng.uniform
    duration = 0.122
    out = [0.0] * round(RATE * duration)

    # Damp soil gives under the sole. The mat of roots moves more slowly.
    layer(out, noise(rng, duration, 85, 290), 0, 0.32, 0.006, 0.023)
    layer(out, noise(rng, duration, 360, 1070), 0, 0.17, 0.019, 0.043)

    # Separate tufts fold, slip and spring back at slightly different times.
    release = between(0.033, 0.048)
    for start, weight in [(0, 1.0), (release, 0.74), (release + 0.031, 0.36)]:
        for _ in range(rng.randint(9, 15)):
            t = start + between(0, 0.019)
            decay = between(0.001, 0.0038)
            blade = noise(rng, 0.019, between(650, 1550), between(1900, 4800))
            layer(out, blade, t, weight * between(0.12, 0.29), 0.00055, decay)

    return [math.tanh(1.7 * x) for x in out]

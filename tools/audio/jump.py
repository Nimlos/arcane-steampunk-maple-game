"""One planted boot pushes free and lifts the cape."""

import math
import random

from dsp import RATE, layer, noise, tone


def jump(variant: int) -> list[float]:
    rng = random.Random(7310 + variant)
    duration = rng.uniform(0.145, 0.165)
    release = rng.uniform(0.013, 0.019)
    out = [0.0] * round(RATE * duration)

    # A single compressed sole. The leather drags until the toe lets go.
    layer(out, noise(rng, 0.080, 110, 430), 0, 0.46, 0.0015, 0.015)
    layer(out, tone(0.075, rng.uniform(148, 173), 0.010), 0, 0.56, 0.001)
    layer(out, noise(rng, 0.054, 750, 2500), 0, 0.20, 0.0007, 0.009)
    for _ in range(8):
        start = rng.uniform(0.003, release)
        layer(out, noise(rng, 0.012, 1250, 3800), start, 0.085, 0.0004, 0.002)

    # Carry the movement upward by shifting the rustle from fold to hem.
    fold = noise(rng, duration, 250, 820)
    hem = noise(rng, duration, 670, 1850)
    for i in range(len(out)):
        t = i / RATE
        lift = 1 - math.exp(-t / release)
        cloth = 0.22 * fold[i] * math.exp(-((t - 1.8 * release) / 0.025) ** 2)
        cloth += 0.125 * hem[i] * math.exp(-((t - 3.5 * release) / 0.032) ** 2)
        out[i] = math.tanh(out[i] + lift * cloth)
    return out

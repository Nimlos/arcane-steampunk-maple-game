"""Muted shell resonance of the brass pipe bridge under a boot."""

import math
import random

from dsp import RATE, layer, noise, tone


def pipe(variant: int) -> list[float]:
    rng = random.Random(9350 + variant)
    duration = 0.120
    out = [0.0] * round(RATE * duration)

    # A short scrape excites the shell. The air inside gives a softer knock.
    layer(out, noise(rng, 0.040, 1250, 3900), 0, 0.16, 0.0005, 0.005)
    layer(out, noise(rng, duration, 175, 580), 0, 0.23, 0.002, 0.019)

    # Different strike points excite the same unevenly spaced modes. Damp
    # the upper partials early so the metallic edge dies before the body.
    for hz, gain, decay in (
        (201, 0.32, 0.023), (323, 0.29, 0.026), (496, 0.35, 0.021),
        (717, 0.30, 0.018), (1103, 0.27, 0.014), (1830, 0.18, 0.011),
        (2771, 0.11, 0.007),
    ):
        mode = tone(duration, hz, decay)
        layer(out, mode, rng.uniform(0, 0.002), gain * rng.uniform(0.65, 1.15), 0.001)
    return [math.tanh(1.6 * x) for x in out]

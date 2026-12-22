"""Brass deck impact and the hollow ring left inside the pipe."""

import math
import random

from dsp import RATE, layer, noise, tone


def pipe(variant: int) -> list[float]:
    rng = random.Random(9350 + variant)
    duration = 0.125
    out = [0.0] * round(RATE * duration)

    # A bright edge gives way to the lower, hollow knock of the shell.
    layer(out, noise(rng, 0.028, 1800, 4900), 0, 0.15, 0.0004, 0.003)
    layer(out, noise(rng, 0.085, 270, 720), 0, 0.16, 0.001, 0.013)

    # Closely spaced modes beat as the metal flexes. Keep the midrange
    # pair ringing after the boot has lifted, with a shorter upper clack.
    for hz, gain, decay in (
        (261, 0.33, 0.020), (431, 0.29, 0.027),
        (757, 0.37, 0.046), (788, 0.29, 0.037), (1325, 0.30, 0.036),
        (1842, 0.24, 0.023), (2381, 0.19, 0.016), (3543, 0.13, 0.007),
    ):
        mode = tone(duration, hz, decay)
        layer(out, mode, rng.uniform(0, 0.0016), gain * rng.uniform(0.7, 1.15), 0.0008)
    return [math.tanh(1.05 * x) for x in out]

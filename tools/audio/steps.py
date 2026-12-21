"""Leather boots on firm, gritty ground."""

import math
import random

from dsp import RATE, layer, noise, tone


def step(run: bool, variant: int) -> list[float]:
    rng = random.Random(480 + 10 * run + variant)
    between = rng.uniform
    duration = 0.115 if run else 0.150
    out = [0.0] * round(RATE * duration)

    # A running boot rolls forward quickly, taking more weight on the ball.
    toe = between(0.013, 0.023) if run else between(0.039, 0.055)
    heel_weight = between(0.64, 0.78) if run else 1.0
    toe_weight = 1.0 if run else between(0.52, 0.70)
    for start, weight in [(0, heel_weight), (toe, toe_weight)]:
        # Sole compression, a short floor resonance and the leather edge.
        pitch = between(145, 174)
        layer(out, noise(rng, 0.09, 95, 360), start, 0.52 * weight, 0.002, 0.016)
        layer(out, tone(0.075, pitch, 0.010), start, 0.58 * weight, 0.001)
        layer(out, noise(rng, 0.05, 700, 2700), start, 0.23 * weight, 0.0007, 0.008)

    # A soft cape swish trails the contact. Loose grains shift under the sole.
    layer(out, noise(rng, duration, 430, 1550), 0, 0.12, toe, 0.042)
    for _ in range(rng.randint(10, 17)):
        start = between(0, toe + 0.039)
        layer(out, noise(rng, 0.014, 1400, 4600), start, between(0.04, 0.14), 0.0004, 0.002)

    return [math.tanh(x) for x in out]

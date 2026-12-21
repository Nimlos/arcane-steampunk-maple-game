"""Traveller takeoff, from the planted toe to the trailing cape."""

import math
import random

from dsp import RATE, noise, tone


def jump(variant: int) -> list[float]:
    rng = random.Random(7310 + variant)
    duration = rng.uniform(0.198, 0.226)
    pitch = rng.uniform(0.95, 1.05)

    sole = tone(duration, 179 * pitch, 0.014, 41 * pitch)
    leather = noise(rng, duration, 140, 740)
    scuff = noise(rng, duration, 1150, 4800)
    cape = noise(rng, duration, 270, 1250)
    air = noise(rng, duration, 1550, 4900)

    flick = rng.uniform(0.40, 0.47)
    samples = []
    for i, body in enumerate(sole):
        t = i / RATE
        x = t / duration
        # The toe scrapes free just after the initial compression.
        push = 0.73 * body + 0.39 * leather[i] * math.exp(-t / 0.012)
        push += 0.18 * scuff[i] * math.exp(-((t - 0.015) / 0.009) ** 2)

        # The low fold unfurls first. A brighter edge catches up as it lifts.
        fold = math.exp(-((x - 0.24) / 0.17) ** 2)
        hem = math.exp(-((x - flick) / 0.23) ** 2)
        cloth = 0.18 * cape[i] * fold + 0.11 * air[i] * hem

        # A breath of aether rising a fifth, losing speed as the cape settles.
        phase = math.tau * 390 * pitch * t * (1 + x * 0.5 - x * x / 6)
        lift = 0.105 * (math.sin(phase) + 0.25 * math.sin(phase * 2.01))
        attack = 1 - math.exp(-t / 0.001)
        samples.append(math.tanh(attack * (push + cloth + lift * hem)))
    return samples

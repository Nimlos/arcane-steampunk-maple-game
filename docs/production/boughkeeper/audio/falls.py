"""One continuous mono bed for testing the crossing cues against distant falls."""

from math import cos, exp, pi, tau
from random import Random

RATE = 44100
_FRAMES = 7 * RATE


def render(take: int) -> list[float]:
    """Return seven seconds of unnormalised water noise. Loop without fades."""
    if take != 1:
        raise ValueError("expected falls take 1")

    rng = Random(88021)
    out = [0.0] * _FRAMES

    def layer(low, high, gain, swells, depth):
        # The pool surges slowly. Small gusts carry the spray independently.
        levels = [gain * rng.uniform(1 - depth, 1 + depth) for _ in range(swells)]
        levels.append(levels[0])
        noise = [rng.uniform(-1, 1) for _ in out]
        a = 1 - exp(-tau * low / RATE)
        b = 1 - exp(-tau * high / RATE)
        bass = mid = soft = 0.0
        # Run the tail through the filters first so the first frame follows
        # the last with the same filter state as continuous playback.
        for i in range(-RATE // 5, _FRAMES):
            x = noise[i]
            bass += a * (x - bass)
            mid += b * (x - bass - mid)
            soft += b * (mid - soft)
            if i >= 0:
                position = i * swells / _FRAMES
                j = int(position)
                blend = 0.5 - 0.5 * cos(pi * (position - j))
                out[i] += soft * (levels[j] + blend * (levels[j + 1] - levels[j]))

    layer(65, 340, 1.00, 5, 0.12)     # pool at the foot of the falls
    layer(280, 1420, 0.46, 13, 0.14)  # falling sheet
    layer(1550, 4400, 0.13, 36, 0.24)  # spray
    return out

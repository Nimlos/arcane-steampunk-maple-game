"""Veilwing surviving hit B. A wing folding in, the cry, then feathers opening."""

from math import cos, exp, sin, sqrt, tanh, tau

RATE = 44100


def render(take, original, plank, grit):
    """Mix a dry take from peak-normalised 44.1 kHz mono inputs."""
    if take not in (1, 2):
        raise ValueError("expected take 1 or 2")
    tune, release = ((1.0, 105), (.92, 113))[take - 1]

    # Round off the upper harmonics without moving the beak opening at 50 ms.
    voice = 0.0
    out = []
    cutoff = 1 - exp(-tau * 1450 / RATE)
    for x in original:
        voice += cutoff * (x - voice)
        out.append(.78 * voice + .22 * x)

    # Use the uneven crunch of Kenney's snow alone. Broad resonances give
    # the folded wing some depth without adding a hard contact transient.
    def flutter(start, stop, offset, attack, hz, q, level):
        w = tau * hz * tune / RATE
        alpha = sin(w) / (2 * q)
        # Band-pass with unity gain at the centre.
        b = alpha / (1 + alpha)
        a1 = 2 * cos(w) / (1 + alpha)
        a2 = (1 - alpha) / (1 + alpha)
        first = round(start * RATE / 1000)
        length = round((stop - start) * RATE / 1000)
        source = round(offset * RATE / 1000)
        x1 = x2 = y1 = y2 = 0.0
        part = []
        for i in range(length):
            x = grit[source + i]
            y = b * (x - x2) + a1 * y1 - a2 * y2
            x2, x1, y2, y1 = x1, x, y1, y
            u = min(1, i / (attack * RATE / 1000), 2 * (1 - i / length))
            part.append(y * sin(tau * u / 4) ** 2)
        gain = level / sqrt(sum(x * x for x in part) / length)
        for i, x in enumerate(part, first):
            out[i] += x * gain

    # Pressure falls away as the bird cries. A softer rustle follows the
    # closing beak, leaving the end of A's feather trail alone.
    flutter(0, 69, 0, 10, 128, 1.7, .19)
    flutter(3, 54, 6, 6, 308, 1.5, .21)
    flutter(release, release + 84, 56, 23, 275, 1.2, .095)
    return [tanh(x) for x in out]

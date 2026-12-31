"""Grand Assembly. Air lifts the housing, loads the legs and draws inward."""
from math import cos, sin, sqrt, tanh, tau
from random import Random

from trial_pcm import MS, RATE, write


def _stream(rng, mix, q, *path):
    """Move a resonant band of turbulent air through (ms, Hz, pressure)."""
    older = prev = 0.
    for (a, low, start), (b, high, end) in zip(path, path[1:]):
        n = (b - a) * MS
        for i in range(n):
            t = i / n
            t = t * t * (3 - 2 * t)
            angle = tau * (low + (high - low) * t) / RATE
            # A narrowing aperture focuses the same amount of air.
            s = sin(angle)
            k = s / (2 * q + s)
            air = rng.uniform(-1, 1) * sqrt(12 * k) * s
            air += 2 * cos(angle) * (1 - k) * prev - (1 - 2 * k) * older
            older, prev = prev, air
            mix[a * MS + i] += (start + (end - start) * t) * tanh(.86 * air)


def _lift(take):
    mix = [0.] * (400 * MS)
    rng = Random(86023 + take)
    drag, pitch = ((0, 1.), (7, .96), (-6, 1.045))[take]

    # The heavy chamber rises and rolls over. Its air column shortens
    # at release, opens into the ground, then strains through the brace.
    _stream(rng, mix, 2.2, (0, 91, 0), (20, 109, .82), (83, 169, .71),
            (138, 158, .32), (200, 126, 1.00), (258, 96, 1.28),
            (300, 119, .72), (357, 168, .18), (391, 210, 0))
    # The narrower return passage carries the motion on small speakers.
    _stream(rng, mix, 5.4, (0, 273, 0), (15, 308, .7), (92, 472, .51),
            (147, 557, .2), (200, 421, .93), (254, 314, 1.45),
            (287, 357, 1.), (350, 425, .3), (397, 630, 0))

    # Air curling over the shoulder, then two rising and falling jets.
    _stream(rng, mix, 1.6, (0, 710, 0), (8, 1510, .34), (45, 1220, .41),
            (95 + drag, 780, .24), (143, 570, 0))
    _stream(rng, mix, 17, (12, 432, 0), (57 + drag, 709, .30),
            (126, 1184 * pitch, .32), (200, 579, .35), (258, 447, .36),
            (307, 616, 0))
    _stream(rng, mix, 2, (115, 2700, 0), (175 + drag, 1840, .25),
            (207, 1020, .56), (274, 672, .42), (325, 967, 0))

    # Inhale toward the jaws as the pincers spread. Leave a quiet gap
    # before the separate strike or empty vent on update 25.
    _stream(rng, mix, 9, (266, 624, 0), (342 + drag, 867 * pitch, .37),
            (377, 1590 * pitch, .27), (400, 1800, 0))
    _stream(rng, mix, 1.4, (270, 1160, 0), (356 + drag, 2340, .21),
            (394, 2920, 0))

    # Roll off excess sub-bass, then match the original 400 ms cue at
    # about -23.3 LUFS. Keep the final 8 ms quiet ahead of closure.
    dc = 0.
    for i, x in enumerate(mix):
        dc += .008 * (x - dc)
        mix[i] = tanh(.52 * (x - dc)) * min(1., (len(mix) - i - 1) / (8 * MS))
    rms = sqrt(sum(x * x for x in mix) / len(mix))
    gain = 32767 * 10 ** (-22.4 / 20) / rms
    return [round(x * gain) for x in mix]


def prepare(out):
    for i, suffix in enumerate(("", "2", "3")):
        write(out, "fresh-deploy" + suffix, _lift(i))

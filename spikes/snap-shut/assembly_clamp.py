"""Grand Assembly. Empty jaws vent. A catch traps air through the recoil."""

from math import cos, sin, sqrt, tanh, tau
from random import Random

from trial_pcm import MS, RATE, write


def _air(out, seed, q, motion):
    """Send turbulent air through a changing cavity. Keys in ms, Hz, gain."""
    rand = Random(seed)
    # Two equal bandpasses follow the same pressure bend. Compensate for
    # their changing bandwidth so a falling sweep keeps its weight.
    x1 = x2 = y1 = y2 = z1 = z2 = 0.0
    for (a, f0, g0), (b, f1, g1) in zip(motion, motion[1:]):
        start, stop = round(a * MS), round(b * MS)
        for i in range(start, stop):
            u = (i - start) / (stop - start)
            angle = tau * (f0 + (f1 - f0) * u) / RATE
            alpha = sin(angle) / (2 * q)
            k = alpha / (1 + alpha)
            feedback = 2 * cos(angle) * (1 - k)
            decay = 1 - 2 * k
            x = rand.uniform(-1, 1)
            y = k * (x - x2) + feedback * y1 - decay * y2
            z = k * (y - y2) + feedback * z1 - decay * z2
            x2, x1, y2, y1, z2, z1 = x1, x, y1, y, z1, z
            out[i] += z * sqrt(6 / k) * (g0 + (g1 - g0) * u)


def _vent():
    # The unopposed pair of jets opens out and disperses.
    out = [0.0] * (142 * MS)
    _air(out, 782, 1.1, [(0, 1700, 0), (6, 2350, .45), (24, 1260, .36),
                         (75, 710, .14), (142, 510, 0)])
    _air(out, 449, 1.5, [(0, 550, 0), (14, 890, .45), (51, 465, .32),
                         (99, 357, .11), (136, 310, 0)])
    return out


def _grip(take):
    out = [0.0] * (214 * MS)
    # A narrow whip crack where the two jets meet. The first 20 ms of
    # every take use the same air, pressure and gain.
    _air(out, 351, .97, [(0, 3600, 0), (1, 3250, 1.40), (9, 1860, .77),
                         (19, 1220, .34), (35, 930, .10), (52, 690, 0)])
    _air(out, 63, 1.3, [(0, 850, 0), (3, 1350, .64), (12, 1180, .48),
                        (39, 650, .17), (71, 490, 0)])
    # Pressure builds under both jaws, squeezing the air in the broad
    # chamber down into a smaller neck as the stilts compress.
    _air(out, 440, 2.7, [(1, 202, 0), (15, 151, .48), (42, 127, .43),
                         (90, 158, .42), (133, 119, .34), (178, 91, 0)])
    _air(out, 134, 1.8, [(2, 550, 0), (13, 409, .47), (44, 297, .38),
                         (74, 269, .10), (109, 204, 0)])
    # The load pushes back from +33 to +133 ms. Let the bend and
    # escaping breath vary independently of the creature's own voice.
    bend, loose, seed = [(340, 122, 771), (372, 128, 772), (323, 116, 776)][take]
    _air(out, seed, 2.8, [(20, 250, 0), (37, 298, .34), (74, bend, .57),
                          (loose, 285, .51), (154, 218, .24), (184, 195, 0)])
    _air(out, 946 + take, 2.1, [(21, 432, 0), (46, 535, .31), (88, 449, .28),
                               (loose, bend, .26), (156, 258, 0)])
    _air(out, 318 + take, 1.4, [(30, 870, 0), (74, 1040, .16), (loose, 703, .13),
                               (155, 540, .19), (214, 310, 0)])
    _air(out, 135 + take, 1.1, [(loose - 15, 970, 0), (loose + 18, 1920, .13),
                               (173, 1310, .11), (214, 859, 0)])
    return out


def _pcm(samples, drive, peak):
    # Ease the loudest crests and leave the next action clear at +217 ms.
    for i, x in enumerate(samples):
        fade = min(1.0, (len(samples) - 1 - i) / (18 * MS))
        yield round(32767 * peak * tanh(drive * x) * fade)


def prepare(out):
    write(out, "fresh-clamp-empty", _pcm(_vent(), .64, .25))
    for take, name in enumerate(("fresh-clamp", "fresh-clamp2", "fresh-clamp3")):
        write(out, name, _pcm(_grip(take), .59, .49))

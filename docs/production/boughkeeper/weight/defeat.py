"""Boughkeeper shutdown B. The loose gear kicks against a buckling case."""

from math import exp, sin, tanh, tau
from random import Random

RATE = 44100
LOCK = 600  # First dark eye frame, ms after impact.
# Follow the exact pawl contacts in audio/defeat.py.
_TEETH = (
    (26, 49, 74, 102, 133, 168, 208, 254, 309, 377, 467),
    (31, 58, 88, 122, 161, 206, 259, 322, 398, 489),
)


def _frame(ms):
    return round(ms * RATE / 1000)


def render(take, original, plank, grit):
    """Mix peak-normalised mono inputs. match.py handles the final level."""
    if take not in (1, 2):
        raise ValueError(take)
    roll = Random(5402 + take).uniform
    scale = 1 if take == 1 else .966
    crunch = 1 if take == 1 else .69

    # Keep the scrape and clicks from A behind the moving weight.
    out = []
    gear = 0.
    for x in original:
        gear += .18 * (x - gear)
        out.append(.35 * gear + .05 * x)

    def fragment(ms, source, offset, speed, length, gain, rise):
        """Cut a tapered bit of wood or loose grit, rolling off rumble."""
        start, first = _frame(ms), _frame(offset)
        n, attack = _frame(length), _frame(rise)
        bass = 0.
        for i in range(n):
            pos = first + i * speed
            j = int(pos)
            x = source[j] + (pos - j) * (source[j + 1] - source[j])
            bass += .009 * (x - bass)
            envelope = min(1, i / attack, (n - i) / (.47 * n))
            out[start + i] += (x - bass) * gain * envelope

    def knock(ms, gain, decay, pitch):
        # The plate settles under pressure. Keep the two higher resonances
        # strong enough to carry the knock above a small speaker's bass cutoff.
        start = _frame(ms)
        for i in range(min(len(out) - start, _frame(8 * decay))):
            t = i / RATE
            phase = tau * scale * pitch * (106 * t + .28 * (1 - exp(-108 * t)))
            case = sin(phase) + .93 * sin(2.12 * phase) + .68 * sin(3.35 * phase)
            out[start + i] += gain * case * exp(-1000 * t / decay)

    # The casing folds, then the pawl jumps free.
    fragment(0, plank, 0, 1.39 * scale, 84, .63, .5)
    fragment(2, grit, 5, 1.08, 94, .94 * crunch, 2)
    knock(0, .39, 39, 1)
    knock(8, -.16, 22, 1.16)

    # Each loose tooth bumps and slips, dragging a different patch of grit.
    # Let the gaps widen into silence before the final stop.
    for ms in _TEETH[take - 1]:
        strength = roll(.87, 1.13) * (1 - ms / 1640)
        knock(ms, .15 * strength, 14, roll(1.02, 1.13))
        knock(ms + roll(3, 7), -.067 * strength, 9, 1.29)
        fragment(ms, grit, roll(3, 37), roll(1.1, 1.46), 21 + ms * .026,
                 .56 * crunch * strength, .7)

    # The last tooth seats. A shorter board strike leaves the casting ringing.
    fragment(LOCK, plank, 1, 1.51 * scale, 72, .66, .35)
    fragment(LOCK, grit, 9, 1.42, 44, .75 * crunch, .5)
    knock(LOCK, .46, 51, .97)
    knock(LOCK + 10, .18, 24, 1.14)
    # Remove the slow offset introduced by driving the short, uneven impacts.
    low = 0.
    for i, x in enumerate(out):
        soft = tanh(1.35 * x)
        low += .005 * (soft - low)
        out[i] = soft - low
    return out

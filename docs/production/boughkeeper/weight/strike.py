"""Pruning Strike B. Play from amber, fading the whole voice on interruption.

The blade stop belongs to the machine. Only the game can add the jacket on a hit.
Inputs are peak-normalized 44.1 kHz mono. Leave final level matching to the desk.
"""

from math import exp, sin, sqrt, tanh, tau
from random import Random

RATE = 44100
RELEASE, CLOSE, LATCH = 600, 750, 1100


def _frame(ms):
    return round(ms * RATE / 1000)


def render(take, original, plank, grit):
    if take not in (1, 2):
        raise ValueError(take)
    roll = Random(13471 + take).uniform
    scale = 1 if take == 1 else .967
    grit_gain = 1 if take == 1 else .64

    # Keep a thread of the warning, the sliding edges and the bright double catch.
    release, close = _frame(RELEASE), _frame(CLOSE)
    out = [x * (.14 if i < release else .38) for i, x in enumerate(original)]

    def grain(ms, source, offset, speed, duration, gain, attack):
        """Shape a fragment of recorded friction or cavity knock around a tooth."""
        start = _frame(ms)
        n = min(_frame(duration), len(out) - start)
        first, rise = _frame(offset), _frame(attack)
        low = 0.0
        for i in range(n):
            pos = first + i * speed
            j = int(pos)
            sample = source[j] + (source[j + 1] - source[j]) * (pos - j)
            low += .015 * (sample - low)
            envelope = min(i / rise, ((n - i) / (n - rise))**2)
            out[start + i] += (sample - low) * gain * envelope

    def casing(ms, gain, decay, pitch=1):
        # The casting flexes and settles. Its two upper modes keep the stroke
        # audible when the speaker rolls off the lowest resonance.
        start = _frame(ms)
        for i in range(min(_frame(decay * 7), len(out) - start)):
            t = i / RATE
            phase = tau * scale * pitch * (108 * t + .39 * (1 - exp(-78 * t)))
            body = sin(phase) + .92 * sin(2.18 * phase) + .67 * sin(3.13 * phase)
            out[start + i] += gain * body * exp(-1000 * t / decay)

    # Follow the same accelerating teeth as take A. Grind a different patch
    # of the recording on each pass. Give the second amber flash more torque.
    teeth = 12 if take == 1 else 14
    for tooth in range(teeth):
        u = (sqrt(.47**2 + 4 * .53 * tooth / teeth) - .47) / (2 * .53)
        ms = RELEASE * u
        force = roll(.87, 1.1) * (.72 + .42 * u)
        if tooth == 0 or abs(ms - 400) < 19:
            force *= 1.35
        grain(ms, grit, roll(3, 38), .72 + .54 * u, 91 - 58 * u, .75 * grit_gain * force, 1)
        grain(ms, plank, roll(2, 14), 1.21 + .45 * u, 42 - 17 * u, .17 * force, .6)
        casing(ms, .122 * force, 21 - 5 * u, .94 + .27 * u)

    # The arm unloads into the descending blade. Pull the rough texture
    # backwards up to the snap, with the hard edge of the shears still on top.
    casing(RELEASE, .22, 30)
    grain(RELEASE, plank, 3, 1.18, 87, .33, .6)
    grain(RELEASE, grit, 157, -.94, CLOSE - RELEASE, .74 * grit_gain, 99)
    # A rush of air grows lower as the arm passes the listener.
    air = bass = 0.
    for i in range(release, close):
        u = (i - release) / (close - release)
        air += (.085 - .05 * u) * (roll(-1, 1) - air)
        bass += .017 * (air - bass)
        out[i] += 1.52 * (air - bass) * min(u / .72, (1 - u) / .28)

    # At full travel the stop kicks the same casting, then rebounds on brass.
    casing(CLOSE, .21, 38)
    grain(CLOSE, plank, 4, .94 * scale, 105, .46, .8)
    grain(CLOSE + 7, grit, 10, 1.43, 42, .36, .5)
    for i in range(_frame(155)):
        t = i / RATE
        angle = tau * scale * t
        edge = sin(657 * angle) + .61 * sin(1103 * angle) + .42 * sin(1814 * angle)
        out[close + i] += .11 * edge * exp(-56 * t)

    for delay, force in ((0, .6), (19 + take, 1)):
        casing(LATCH + delay, .079 * force, 13, 1.14)
        grain(LATCH + delay, plank, 5, 1.62, 39, .16 * force, .45)

    return [tanh(x) for x in out]

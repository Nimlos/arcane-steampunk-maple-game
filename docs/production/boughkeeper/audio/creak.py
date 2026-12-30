"""One wet limb bending as the Boughkeeper transfers its weight."""

from math import exp, sin, tanh, tau
from random import Random

RATE = 44100
# End in ms, scale of the limb, then each pull (start ms, span ms, load).
_TAKES = (
    (730, 1.0, ((0, 382, 1), (335, 275, .66))),
    (790, .93, ((0, 246, .78), (213, 358, 1), (541, 136, .46))),
)


def _frames(ms):
    return round(ms * RATE / 1000)


def render(take: int) -> list[float]:
    """Return one unscaled dry mono branch load at 44.1 kHz."""
    if take not in (1, 2):
        raise ValueError("expected creak take 1 or 2")
    end, scale, pulls = _TAKES[take - 1]
    out = [0.0] * _frames(end)
    roll = Random(52317 + take).uniform

    def flex(at, hz, decay, gain):
        # A slip sets the wood vibrating. Damp the treble quickly in wet bark.
        start = _frames(at)
        step = tau * hz * scale / RATE
        life = decay * RATE / 1000
        for i in range(min(round(8 * life), len(out) - start)):
            out[start + i] += gain * sin(step * i) * exp(-i / life)

    for start, span, load in pulls:
        # Fibres stick, then slide together. The slips crowd together under
        # pressure and separate into individual creaks as the limb settles.
        at = start
        while at < start + span:
            u = (at - start) / span
            pressure = sin(tau * .5 * u**.72)
            force = load * (.07 + .93 * pressure) * roll(.66, 1.15)
            bend = 1 - .13 * u + roll(-.023, .023)
            flex(at, 128 * bend, 25, .40 * force)
            flex(at, 253 * bend, 15, .41 * force)
            flex(at, 402 * bend, 11, .33 * force)
            flex(at, 677 * bend, 6, .25 * force)

            # A handful of strands give separately after each deep groan.
            # Offsets and local resonances vary along the grain.
            for _ in range(6):
                lag = roll(0, 1)**2 * 15
                grit = force * roll(.15, .58) * exp(-lag / 12)
                if roll(0, 1) < .5:
                    grit = -grit
                flex(at + lag, roll(436, 550), 6, grit)
                flex(at + lag, roll(861, 1128), 3.8, .83 * grit)
                flex(at + lag, roll(1550, 2360), 1.8, .56 * grit)

            at += roll(.83, 1.19) * (8 + 18 * (1 - pressure)**2)

    # Soften isolated cracks and ease the last vibration to silence.
    dc = 0.0
    for i, x in enumerate(out):
        soft = tanh(x)
        dc += .007 * (soft - dc)
        out[i] = (soft - dc) * min(1, i / _frames(18), (len(out) - 1 - i) / _frames(34))
    return out

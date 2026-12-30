"""Boughkeeper hook B. Leather draws tight, then the wood takes the load."""

from math import exp, sin, tanh, tau

RATE = 44100
# Contact and rebound in ms from audio/hook.py, wood speed, strap offset in ms.
_GRIPS = ((25, 6.2, 1.68, 1), (29, 6.6, 1.54, 4), (23, 5.6, 1.79, 10))


def _texture(samples, speed, offset, count, cutoff):
    """Lift the grain above the rumble, then round off the sharpest edges."""
    slow = rumble = fast = 0.0
    low = 1 - exp(-tau * cutoff / RATE)
    bass = 1 - exp(-tau * 155 / RATE)
    high = 1 - exp(-tau * 1400 / RATE)
    for i in range(count):
        pos = offset * RATE / 1000 + speed * i
        j = int(pos)
        x = samples[j] + (pos - j) * (samples[j + 1] - samples[j])
        slow += low * (x - slow)
        rumble += bass * (x - slow - rumble)
        fast += high * (x - slow - rumble - fast)
        yield fast


def render(take, original, plank, grit):
    """Keep A's click and alternating muted catch. Inputs are peak-normalised."""
    if take not in (1, 2, 3):
        raise ValueError("expected hook take 1, 2 or 3")
    plant, bounce, speed, offset = _GRIPS[take - 1]
    contact = round(plant * RATE / 1000)
    out = [0.39 * x for x in original]

    # The strap is already moving. Let the last fibres slip into the catch.
    end = contact + round(0.005 * RATE)
    for i, x in enumerate(_texture(grit, 1.15, offset, end, 185)):
        out[i] += 0.72 * x * min(1, i / 220, (end - i) / 440)

    # Pitch the board up so its resonances survive small speaker playback.
    count = round(0.059 * RATE)
    for i, x in enumerate(_texture(plank, speed, 0, count, 275)):
        out[contact + i] += 1.06 * x * min(1, i / 35, (count - i) / 1100)

    # Short, uneven wood modes. A second, softer push as the latch seats.
    for delay, level in ((0, 1), (bounce, 0.32)):
        start = round((plant + delay) * RATE / 1000)
        for hz, gain, decay in ((248, 0.35, 0.018), (399, 0.34, 0.011), (583, 0.16, 0.008)):
            rate = tau * hz * (0.8 + speed * 0.12)
            for i in range(start, len(out)):
                t = (i - start) / RATE
                out[i] += level * gain * sin(rate * t) * exp(-t / decay)
    return [tanh(x) for x in out]

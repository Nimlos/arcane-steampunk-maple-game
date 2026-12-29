"""Boughkeeper surviving hit B. Keep A's plate, glass and two banks of mana."""

from math import exp, sin, sqrt, tanh, tau

RATE = 44100
# Follow the two liquid peaks in audio/hurt.py, including the lighter return.
_TAKES = ((1.00, 81, 206, .55), (1.03, 72, 196, .43), (.97, 91, 217, .64))


def render(take, original, plank, grit):
    """Mix a dry take from peak-normalised 44.1 kHz mono inputs."""
    if take not in (1, 2, 3):
        raise ValueError("expected take 1, 2 or 3")
    tune, wash, back, pressure = _TAKES[take - 1]
    out = []
    plate = 0.0
    for sample in original:
        plate += .37 * (sample - plate)
        out.append(.47 * plate + .21 * sample)

    def grain(source, start, offset, speed, duration, attack, level, floor):
        """High-pass and taper Kenney's plank or snow (tools/audio/combat/foley)."""
        first = round(start * RATE / 1000)
        length = round(duration * RATE / 1000)
        part = []
        low = 0.0
        alpha = 1 - exp(-tau * floor / RATE)
        for i in range(length):
            pos = offset * RATE / 1000 + speed * i
            j = int(pos)
            x = source[j] + (pos - j) * (source[j + 1] - source[j])
            low += alpha * (x - low)
            env = min(1, i / (attack * RATE / 1000), (1 - i / length) * 2)
            part.append((x - low) * env)
        # Match pressure across the different recorded textures.
        gain = level / sqrt(sum(x * x for x in part) / length)
        for i, x in enumerate(part, first):
            out[i] += x * gain

    def cavity(start, initial, final, glide, decay, level):
        """A flexing wall drops in pitch. A collapsing air pocket rises."""
        first = round(start * RATE / 1000)
        phase = 0.0
        for i in range(first, len(out)):
            t = (i - first) * 1000 / RATE
            env = (1 - exp(-t / 1.8)) * exp(-t / decay)
            out[i] += level * env * sin(phase)
            phase += tau * tune * (final + (initial - final) * exp(-t / glide)) / RATE

    # Seat the rivets against the hollow casing, then let the wall buckle.
    grain(plank, 0, 0, .95 * tune, 78, .65, .22, 86)
    grain(grit, 2, 5, .86 * tune, 52, 2, .14, 190)
    cavity(.6, 307, 195, 9, 28, .40)
    cavity(2, 402, 338, 6, 19, .23)

    # Wet friction leads the gulp. A smaller bubble breaks off on the way up.
    for start, weight in ((wash, 1), (back, pressure)):
        grain(grit, start - 19, 62, .83 * tune, 94, 29, .084 * weight, 290)
        cavity(start, 146, 269, 20, 23, .38 * weight)
        cavity(start + 14, 221, 405, 12, 14, .21 * weight)

    return [tanh(1.25 * x) for x in out]

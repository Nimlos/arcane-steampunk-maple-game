"""The Traveller's moving sleeve and open palm. Original noise synthesis.

Start once at swing acceptance. A miss and a hit use the same dry movement.
The Dewclaw owns the separate impact sound.
"""
from math import cos, exp, log10, sin, sqrt, tanh, tau
from random import Random

RATE = 44100
# Peak time, air colour, fabric weight and gesture length in milliseconds.
_TAKES = (
    (98, 1.00, 1.00, 164),
    (95, 1.06, 0.88, 159),
    (101, 0.94, 1.08, 171),
    (97, 0.97, 0.94, 162),
    (99, 1.04, 1.12, 167),
)


def render(kind, take):
    """Mono float samples at 44.1 kHz, peak 0.75."""
    if kind != '' or take not in range(len(_TAKES)):
        raise ValueError((kind, take))
    crest, colour, weight, duration = _TAKES[take]
    rng = Random(77449 + take * 17)
    out = [0.0] * round(RATE * duration / 1000)

    def airband(centre, end, q, gain, peak, rise, decay, sleeve=False):
        # A broad band changes colour as the arm accelerates past the ear.
        x1 = x2 = y1 = y2 = 0.0
        grain = 1.0
        for i in range(len(out)):
            t = i * 1000 / RATE
            a = min(1, max(0, (t - peak + 32) / 57))
            hz = (centre + (end - centre) * a * a * (3 - 2 * a)) * colour
            w = tau * hz / RATE
            b = sin(w) / (2 * q)
            x = rng.uniform(-1, 1)
            y = (b * (x - x2) + 2 * cos(w) * y1 - (1 - b) * y2) / (1 + b)
            x2, x1, y2, y1 = x1, x, y1, y
            env = exp(-0.5 * ((t - peak) / (rise if t < peak else decay))**2)
            if sleeve:
                if i % 127 == 0:
                    weave = rng.uniform(0.17, 1.46)
                grain += 0.041 * (weave - grain)
            out[i] += gain * env * y * grain / sqrt(b)

    # Cloth unbunches in two soft folds before the palm pushes the air.
    airband(1800, 3400, .74, .19 * weight, crest - 53, 14, 11, True)
    airband(3300, 2150, .93, .26 * weight, crest - 26, 10, 14, True)
    airband(470, 970, .90, .56, crest - 6, 20, 13)
    airband(1090, 390, 1.13, .78, crest, 14, 11)
    airband(420, 225, .81, .39, crest + 5, 8, 15)
    low = dc = 0.0
    for i, x in enumerate(out):
        # A soft edge followed by a brief, low-pressure wake.
        low += .47 * (x - low)
        dc += .016 * (low - dc)
        fade = min(1, i / 320, (len(out) - 1 - i) / 520)
        out[i] = tanh((low - dc) * 1.10) * fade * fade
    scale = .75 / max(map(abs, out))
    return [x * scale for x in out]


if __name__ == '__main__':
    bank = [render('', i) for i in range(5)]
    assert len(set(map(tuple, bank))) == 5
    for i, data in enumerate(bank):
        assert data == render('', i)
        assert abs(max(map(abs, data)) - .75) < 1e-8
        assert data[0] == data[-1] == 0
        assert abs(sum(data) / len(data)) < .001
        energy = [x * x for x in data]
        tail = sum(energy[8 * RATE // 60:]) / sum(energy)
        width = round(.020 * RATE)
        start = max(range(0, len(data) - width, 44),
                    key=lambda n: sum(energy[n:n + width]))
        peak_ms = (start + width / 2) * 1000 / RATE
        assert tail < .003 and 92 <= peak_ms <= 106
        print(i, f'{peak_ms:.1f} ms peak window, {10 * log10(tail):.1f} dB energy '
                 f'after tick 8, {10 * log10(sum(energy) / len(data)):.1f} dBFS RMS')

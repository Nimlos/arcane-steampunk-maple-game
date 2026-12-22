"""One Dewclaw tripod slipping across rough ground. Original seeded Foley."""

from math import cos, exp, log10, sin, sqrt, tanh, tau
from random import Random

RATE = 44100
# Two delayed toes, three relative loads and total length, in milliseconds.
_STEPS = (
    (17, 44, (0.87, 0.62, 0.98), 90),
    (24, 40, (0.64, 1.00, 0.76), 88),
    (15, 36, (1.00, 0.72, 0.66), 85),
    (22, 49, (0.70, 0.89, 0.96), 96),
    (20, 42, (0.93, 1.00, 0.58), 91),
)


def _frames(ms):
    return round(RATE * ms / 1000)


def _colour(data, centre, q):
    """Broad friction bands. Keep pressure changes independent of bandwidth."""
    theta = tau * centre / RATE
    k = sin(theta) / (2 * q)
    a, b = 2 * cos(theta) / (1 + k), (k - 1) / (1 + k)
    gain = sqrt(3 * k / (1 + k))
    x1 = x2 = y1 = y2 = 0.0
    for x in data:
        y = gain * (x - x2) + a * y1 + b * y2
        yield y
        y2, y1, x2, x1 = y1, y, x1, x


def render(kind, take):
    """Return one mono, 44.1 kHz gesture. All three feet share one voice."""
    if kind not in ('ordinary', 'tough') or take not in range(len(_STEPS)):
        raise ValueError('expected ordinary or tough and take 0–4')
    heavy = kind == 'tough'
    rng = Random(45892 + 23 * take + heavy)
    second, third, loads, length = _STEPS[take]
    out = [0.0] * _frames(length + (13 if heavy else 0))
    scale = rng.uniform(.93, 1.07)
    jitter = rng.uniform

    def brush(start, width, gain, centre, q, pressure=None):
        n = _frames(width)
        friction = _colour((jitter(-1, 1) for _ in range(n)), centre*scale, q)
        first = _frames(start)
        for i, x in enumerate(friction):
            if first+i >= len(out):
                break
            u = i/n
            # A rounded catch followed by a longer, feathered release.
            window = sin(tau * .25 * min(u/.32, (1-u)/.68))**2
            out[first+i] += gain * window * x * (1 if pressure is None else pressure[i])

    # Coarse grains across the track. Every toe crosses the same handful
    # of ridges at a slightly different speed and with different pressure.
    ridges = [jitter(.1, .84) for _ in range(5 if heavy else 8)]
    times = (0, second + (3 if heavy else 0), third + (7 if heavy else 0))
    for toe, (start, load) in enumerate(zip(times, loads)):
        width = jitter(25, 32) + (7 if heavy else 0)
        drag = [0.29] * _frames(width)
        for ridge in ridges:
            middle = width * ridge + jitter(-1, 1)
            half = jitter(1.7, 3.8) * (1.42 if heavy else 1)
            strength = jitter(.32, .82)
            for i in range(max(0, _frames(middle-half)), min(len(drag), _frames(middle+half))):
                drag[i] += strength * cos(tau * .25 * (i*1000/RATE-middle)/half)**2
        # Rough edges catch briefly while the flatter claw slides underneath.
        angle = (1.03, .84, 1.12)[toe] * jitter(.94, 1.06)
        brush(start, width, .72 * load, (1200 if heavy else 1810)*angle, 1.35, drag)
        brush(start+1, width, (.32 if heavy else .45)*load, 3640*angle, 1.1, drag)
        brush(start+2, width, (.63 if heavy else .33)*load, (530 if heavy else 840)*angle, 1.1, drag)
        # A few fibres detach together at the end of the drag.
        for _ in range(3):
            brush(start + jitter(.56, .87)*width, jitter(5, 11),
                  .23*load, jitter(1900, 4200), 1.15)

    # A softer knee fold bridges the three skates. The heavy animal carries
    # more weight through this joint after the last toe has settled.
    brush(1, length-3, .17, 1060 if heavy else 1400, 1.35)
    brush(second, length-second+(12 if heavy else -2), .21 if heavy else .11,
          435 if heavy else 735, 1.25)

    low = dc = 0.0
    for i, x in enumerate(out):
        low += .53 * (x - low)
        y = tanh(.75 * low)
        dc += (1 - exp(-tau * 125 / RATE)) * (y - dc)
        fade = min(1, (len(out) - i - 1) / _frames(8))
        out[i] = (y - dc) * fade * fade
    trim = .75 / max(map(abs, out))
    return [x * trim for x in out]


if __name__ == '__main__':
    for size in ('ordinary', 'tough'):
        bank = [render(size, k) for k in range(5)]
        assert len(set(map(tuple, bank))) == 5
        for index, sound in enumerate(bank):
            assert sound == render(size, index)
            assert sound[0] == sound[-1] == 0
            assert abs(max(map(abs, sound)) - .75) < 1e-8
            power = sum(x*x for x in sound)
            onset = sum(x*x for x in sound[:_frames(3)])
            tail = sum(x*x for x in sound[_frames(90):])
            assert len(sound) <= _frames(120) and tail < .01 * power
            assert onset < .01 * power
            print(f'{size} {index}  {len(sound)*1000/RATE:.1f} ms  '
                  f'{10*log10(power/len(sound)):.1f} dBFS RMS  '
                  f'{100*onset/power:.3f}% in the first 3 ms')

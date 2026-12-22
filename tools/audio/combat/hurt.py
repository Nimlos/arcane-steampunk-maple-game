"""Dewclaw recoil. Two strokes of a ridged claw catching against the shell."""

from math import cos, exp, log10, sin, sqrt, tanh, tau
from random import Random

RATE = 44100
# Contact width, spacing of the ridges, return timing, return pressure.
_TAKES = ((1.00, 1.00, 0, .66), (.95, 1.13, -7, .54), (1.07, .96, 5, .61),
          (1.04, 1.09, -3, .72), (.97, .90, 8, .57))


def _band(data, hz, q):
    """Fixed shell resonance. Compensate for bandwidth on a noisy source."""
    a = tau * hz / RATE
    k = sin(a) / (2 * q + sin(a))
    b, c = 2 * cos(a) * (1 - k), 2 * k - 1
    x1 = x2 = y1 = y2 = 0.0
    for x in data:
        y = sqrt(k) * (x - x2) + b*y1 + c*y2
        x1, x2, y1, y2 = x, x1, y, y1
        yield y


def render(kind, take):
    """Return one surviving hit as mono samples at 44.1 kHz."""
    if kind not in ("ordinary", "tough") or take not in range(len(_TAKES)):
        raise ValueError("expected Dewclaw kind and take 0–4")
    tough = kind == "tough"
    tune, spacing, delay, strength = _TAKES[take]
    rng = Random(35612 + 19*take + tough)
    end = (176 if tough else 207) + delay
    n = round(RATE * end / 1000)
    out = [0.0] * n
    pressure = [0.0] * n
    bridge = [0.0] * n
    size = (.73 if tough else 1) * tune

    def shape(start, peak, release, t):
        if not start < t < release:
            return 0.0
        # The claw takes hold quickly, then loses grip in stages.
        x = (t-start)/(peak-start) if t < peak else (release-t)/(release-peak)
        return sin(x * tau/4)**2

    # A ridged lip catches, slips and drags. Reverse across the same ridges
    # when the animal braces. Adjacent teeth never carry equal loads.
    gap = (6.4 if tough else 4.65)*spacing
    ridges = [(gap*rng.uniform(.78, 1.22), rng.uniform(.53, 1.2)) for _ in range(24)]
    back = (57 if tough else 77) + delay
    for first, peak, last, load, teeth in (
        (0, 20, back+10, 1, ridges),
        (back, back+23, end-31, strength, reversed(ridges)),
    ):
        t = first
        for period, weight in teeth:
            if t >= last:
                break
            length = rng.uniform(1.34, 2.53)
            force = shape(first, peak, last, t+1) * load * weight
            # A broad push, followed by a shorter recoil and some loose fibres.
            for i in range(round(t*RATE/1000), round((t+4*length)*RATE/1000)):
                age = i*1000/RATE - t
                pressure[i] += force * (shape(0, length*.24, length, age)
                                         - .46*shape(length*.55, length, length*2.7, age))
                bridge[i] += force * shape(0, .38, length*2.9, age) * rng.uniform(-1, 1)
            t += period

    def colour(data, forms):
        for hz, q, weight in forms:
            for i, x in enumerate(_band(data, hz*size, q)):
                out[i] += x * weight

    # Rough, slightly voiced stridulation. Mix the ridge motion through
    # the shell and the independent grit of each tooth under tension.
    colour(pressure, [(345, 2.3, .49), (618, 5.4, .44), (1160, 3.3, .23)])
    colour(bridge, [(982, 2.1, 1.45), (1830, 3.1, 1.82), (3860, 1.6, .82)])

    # Load spreads through the plates. A lighter, continuous scrape holds
    # the gesture together through the short pause before the return.
    body, brush = [], []
    for i in range(n):
        t = i*1000/RATE
        body.append(rng.uniform(-1, 1) * shape(0, 15, back+8, t))
        env = .85*shape(0, 9, back+50, t) + .58*shape(back, back+31, end, t)
        brush.append(rng.uniform(-1, 1) * env)
    colour(body, [(204, 2.6, 1.5 if tough else 1.1), (471, 1.8, .84)])
    colour(brush, [(726, 2.7, .81), (1510, 2.2, .72), (3250, 1.3, .39)])

    # Round off the edges while retaining the two distinct pulls.
    rumble = top = 0.0
    drive = .26 / sqrt(sum(x*x for x in out) / n)
    for i, sample in enumerate(out):
        x = tanh(sample * drive)
        rumble += .010 * (x-rumble)
        top += .55 * (x-rumble-top)
        out[i] = top * min(1, (n-1-i)/560)
    gain = .75 / max(map(abs, out))
    return [x * gain for x in out]


if __name__ == "__main__":
    def power(x):
        return sum(v*v for v in x)

    for size, ticks in (("ordinary", 12), ("tough", 8)):
        bank = [render(size, k) for k in range(5)]
        assert len(set(map(tuple, bank))) == 5
        for index, sound in enumerate(bank):
            assert sound == render(size, index)
            assert sound[0] == sound[-1] == 0
            assert abs(sum(sound) / len(sound)) < .001
            assert abs(max(map(abs, sound)) - .75) < 1e-8
            peak = sound.index(max(sound, key=abs)) * 1000 / RATE
            total = power(sound)
            early = power(sound[:round(.005*RATE)]) / total
            tail = power(sound[ticks*RATE//60:]) / total
            assert 14 <= peak <= 40 and early < .005 and tail < .01
            print(f"{size} {index}  {len(sound)*1000/RATE:.1f} ms  "
                  f"{10*log10(total/len(sound)):.1f} dBFS RMS  "
                  f"{peak:.1f} ms to peak  {early:.3%} first 5 ms  "
                  f"{tail:.3%} past stagger")

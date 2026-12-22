"""One Dewclaw settling under its own weight. Dry, mono, no samples."""

from math import cos, exp, sin, sqrt, tanh, tau
from random import Random

RATE = 44100
# Contact angle, first leg buckles, second leg gives, breath pressure, length.
_TAKES = ((1.00, 127, 198, .98, 315), (.95, 116, 188, 1.07, 322),
          (1.07, 144, 191, .93, 305), (.97, 120, 209, 1.04, 313),
          (1.04, 134, 200, .97, 318))


def _n(ms):
    return round(ms * RATE / 1000)


def _band(signal, hz, q):
    """Fixed shell resonance. Compensate for narrower bandwidth."""
    angle = tau * hz / RATE
    a = sin(angle) / (2 * q)
    k = a / (1 + a)
    gain = sqrt(k)
    c, d = 2 * cos(angle) / (1 + a), 2*k - 1
    x1 = x2 = y1 = y2 = 0.0
    for x in signal:
        y = gain * (x - x2) + c*y1 + d*y2
        x2, x1, y2, y1 = x1, x, y1, y
        yield y


def render(kind, take):
    """A rake across the shell, a long breath, two legs folding into the skid."""
    if kind not in ('ordinary', 'tough') or take not in range(5):
        raise ValueError((kind, take))
    heavy = kind == 'tough'
    roll = Random(62304 + take + 33 * heavy).uniform
    angle, first, last, breath, length = _TAKES[take]
    if heavy:
        length = (345, 349, 340, 344, 347)[take]
        first, last = first + 12, last + 8
    scale = angle * (.76 if heavy else 1)
    count = _n(length)
    out = [0.0] * count

    def load(curve, start, peak, end, amount):
        # A patch of the surface takes the load gradually, then slips free.
        lo, mid, hi = map(_n, (start, peak, end))
        for i in range(max(0, lo), min(hi, count)):
            phase = (i-lo)/(mid-lo) if i < mid else (hi-i)/(hi-mid)
            curve[i] += amount * (.5 - .5 * cos(tau*.5*phase))

    def rub(curve, resonances):
        pressure = [roll(-1.73, 1.73) * x for x in curve]
        for hz, q, weight in resonances:
            for i, x in enumerate(_band(pressure, hz, q)):
                out[i] += x * weight

    # Hard ridges on the rim. Short clusters of fibres catch together.
    rim = [0.0]*count
    load(rim, 0, 12, 47, .54)
    load(rim, 14, 28, 73, .37)
    t = .2
    while t < 115:
        stress = .27 + .84 * min(1, t/13) * exp(-max(0, t-30)/25)
        load(rim, t, t+roll(.65, 1.6), t+roll(3.8, 8), stress*roll(.45, 1.26))
        t += roll(3.0, 6.1) * (1.18 if heavy else 1)
    rub(rim, [(558*scale, 3.4, .34), (1325*scale, 3.1, .32),
              (2310*scale, 2.2, .30), (3830*angle, 1.7, .14)])

    # A heavier shell brings a second bearing surface into the drag.
    grit = [0.0]*count
    load(grit, 0, 19, 83, .91)
    load(grit, 64, 104, length-3, .29)
    if heavy:
        load(grit, 24, 40, 105, .29)
    for _ in range(40):
        t = roll(5, length-32)
        load(grit, t, t+roll(1.7, 4), t+roll(8, 22), roll(.09, .27)*(1-t/length))
    rub(grit, [(207*scale, 1.45, .55), (398*scale, 2.6, .31),
               (910*scale, 1.7, .18), (2340*angle, .96, .08)])

    # Air squeezes out as the bead darkens. The irregular throat flutter
    # dies away before the remaining air, leaving a soft unvoiced tail.
    air = [0.0]*count
    load(air, 35, 91, length-4, .41*breath)
    t = roll(39, 51)
    while t < last+12:
        width = roll(8, 13) * (1.32 if heavy else 1)
        load(air, t, t+width*.28, t+width, roll(.58, .98)*breath*(1-t/240))
        t += width * roll(.76, 1.18)
    rub(air, [(493*scale, 5.2, .36), (748*scale, 4.1, .28),
              (1410*scale, 2.5, .15), (2770*angle, 1.6, .06)])

    # Air passing the fine comb inside the shell flutters the membrane.
    # A strip of teeth on one side stutters against the other. Their offset
    # changes erratically, then the pressure gives out.
    comb = [0.0]*count
    t = 59 + roll(0, 7)
    while t < 176:
        pressure = sin(tau * .5 * (t-58)/120)**.7
        pitch = (8.4 if heavy else 6.1)*roll(.86, 1.18)
        for offset, strength in ((0, 1), (roll(1.0, 2.5), -.62)):
            load(comb, t+offset, t+offset+.54, t+offset+1.9, pressure*strength)
        t += pitch
    for hz, q, weight in ((425*scale, 3.3, .18), (684*scale, 3.7, .125)):
        for i, x in enumerate(_band(comb, hz, q)):
            out[i] += x * weight

    # Asymmetric folds. The last foot drags instead of bouncing back up.
    feet = [0.0]*count
    for at, pressure in ((first, .44), (last, .30)):
        load(feet, at-15, at, at+23, pressure)
        for _ in range(5):
            t = at + roll(-7, 14)
            load(feet, t, t+1.4, t+roll(4, 8), pressure * roll(.28, .75))
    rub(feet, [(346*scale, 2.0, .35), (827*scale, 3.8, .26),
               (1930*scale, 2.9, .24), (3220*scale, 2.0, .13)])

    # Soften the small grains and remove DC. Taper before the next swing.
    low = dc = 0
    for i, x in enumerate(out):
        low += .53 * (x - low)
        # Weight rolls over the rim before the folded legs take the load.
        ms = 1000*i/RATE
        release = min(1, max(0, (ms - 41)/20), max(0, (84-ms)/23))
        soft = tanh(low * .38) * (1 - .34*release)
        dc += .009 * (soft - dc)
        out[i] = (soft - dc) * min(1, (count-1-i)/_n(20))
    trim = .75 / max(map(abs, out))
    return [x * trim for x in out]


if __name__ == '__main__':
    from math import isclose, log10

    for kind in ('ordinary', 'tough'):
        takes = [render(kind, i) for i in range(5)]
        for i, data in enumerate(takes):
            assert data == render(kind, i) and data not in takes[:i]
            assert data[0] == data[-1] == 0
            assert len(data) < 21 * RATE // 60
            assert abs(sum(data)/len(data)) < .0001
            peak = max(map(abs, data))
            assert isclose(peak, .75)
            power = [x*x for x in data]
            time = power.index(max(power))*1000/RATE
            assert 16 < time < 50
            edge = sum(power[:_n(10)]) / sum(power)
            assert edge < .05
            rms = 10*log10(sum(power)/len(power))
            print(f'{kind} {i}  {len(data)} frames  {rms:.2f} dBFS RMS  '
                  f'peak at {time:.1f} ms  {edge:.1%} energy in first 10 ms')

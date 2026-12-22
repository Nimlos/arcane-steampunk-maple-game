"""The Traveller absorbs a shove. Seeded fabric, body pressure and breath."""

from math import cos, exp, sin, sqrt, tanh, tau
from random import Random

RATE = 44100
# Body tuning, jacket tension, squeeze and release times (ms), fabric seed.
_TAKES = (
    (1.00, 1.00, 16, 218, 305344),
    (1.04, .94, 19, 232, 305325),
    (.96, 1.05, 14, 204, 305343),
    (1.02, 1.08, 17, 222, 305335),
    (.98, .93, 21, 239, 305312),
)


def _n(ms):
    return round(RATE * ms / 1000)


def _brush(source, hz, q):
    """The same push excites several broad, stationary resonances."""
    angle = tau * hz / RATE
    k = sin(angle) / (2*q + sin(angle))
    b, c = 2*cos(angle)*(1-k), 2*k-1
    gain = sqrt(3*k)
    x1 = x2 = y1 = y2 = 0.0
    for x in source:
        y = gain*(x-x2) + b*y1 + c*y2
        x1, x2, y1, y2 = x, x1, y, y1
        yield y


def render(kind, take):
    """Return one mono, 44.1 kHz contact. Keep it centred on the Traveller."""
    if kind != '' or not isinstance(take, int) or take not in range(len(_TAKES)):
        raise ValueError('expected empty kind and take 0–4')
    size, tension, breath, length, seed = _TAKES[take]
    roll = Random(seed).uniform
    out = [0.0] * _n(length)

    def push(first, peak, end, amount, tones):
        offset = _n(first)
        n = _n(end-first)
        edge = _n(peak-first)
        source = [roll(-1, 1) for _ in range(n)]
        for hz, q, weight in tones:
            for i, x in enumerate(_brush(source, hz, q)):
                f = min(i/edge, (n-i)/(n-edge))
                out[offset+i] += amount * weight * x * (.5-.5*cos(tau*.5*f))

    # The torso gives as the inner padding compresses. Stagger the low bands
    # several ms apart, with the strongest pressure behind the first fold.
    push(0, 14, 53, 1, [(159*size, 1.55, .81), (322*size, 1.6, .44)])
    push(6, 22, 55, 1, [(122*size, 1.95, .62), (268*size, 1.6, .40)])

    # The sleeve pulls tight in a single ragged gesture. Distribute friction
    # across moving folds, leaving the upper mids open for the next blow.
    push(.3, 14, 44, .41, [(697*tension, 1.6, .86), (1830*tension, 1.1, .42)])
    for start in (1, 5, 9, 13, 16, 21, 25, 30):
        middle = start + roll(2.4, 5.2)
        weight = roll(.65, 1.1) * (1 - abs(middle-15)/25)
        push(start, middle, middle+roll(4, 10), weight,
             [(roll(1010, 1540)*tension, 1.25, .46), (roll(2000, 3260), 1.6, .26)])

    # A short grunt catches under the ribs. The breath opens again after
    # the next impact has room to land. Only the low breath lingers in the collar.
    throat = [(596*size, 3.8, .83), (1240*size, 4.1, .47), (2110*size, 2.8, .14)]
    chest = [(433*size, 3.8, .88), (889*size, 3.6, .39)]
    push(breath, breath+15, 60, .34, throat)
    push(62, 85+breath, 154+breath, .23, throat)
    push(74, 106+breath, length-4, .17, chest)
    at = 69
    while at < 148:
        width = roll(9, 21)
        push(at, at+width*.29, at+width, .16*exp(-abs(104-at)/42), chest)
        at += roll(.76, 1.25)*width

    # Roll off rumble and soften the fabric hiss above 3 kHz.
    dc = top = 0.0
    fade = _n(14)
    for i, x in enumerate(out):
        x = tanh(.68*x)
        dc += .009 * (x-dc)
        top += .35 * (x-dc-top)
        out[i] = top * min(1, (len(out)-1-i)/fade)
    gain = .75 / max(map(abs, out))
    return [x*gain for x in out]

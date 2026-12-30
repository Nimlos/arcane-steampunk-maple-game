"""Soft-furred flinch on damage. Use take 1 for jerboa and otter, 2 for deer."""
from math import sin, tau

from sound import Gesture, RATE, frame


def render(take, plank, grit):
    g = Gesture(take, 38193, plank, grit, duration=250)
    # Padded contact and quick compression of the chest.
    g.grain(0, 76, plank, .53, speed=.69, offset=4, cutoff=820)
    g.grain(0, 65, grit, .56, speed=1.22, offset=9, cutoff=2300)
    g.ring(0, 112, 165, 104, .29, rise=3)
    g.ring(2, 78, 368, 216, .27, rise=2)
    g.air(1, 91, 540, 255, .09, crest=.14)

    # A squeezed breath bends up fast and cracks lower as the ribs release.
    voice, length = (765, 113) if take == 1 else (483, 147)
    phase = 0.
    start, count = frame(19), frame(length)
    for i in range(count):
        u = i / count
        pitch = .77 + .65 * (1 - (1-u)**9) - .81*u + .045*sin(17*u)
        phase += tau * voice * pitch / RATE
        breath = min(1, u*7) * (1-u)**1.35
        cry = sin(phase) + .36*sin(2*phase) + .15*sin(3*phase)
        g.out[start+i] += .27 * breath * cry
    g.air(16, 158, 1770, 660, .068, crest=.23, q=2.1)

    # Fur brushes back across the haunch.
    g.grain(79, 159, grit, .39, speed=-.82, offset=150, cutoff=1650, rise=47)
    g.air(96, 154, 1000, 320, .056, crest=.33)
    return g.finish()

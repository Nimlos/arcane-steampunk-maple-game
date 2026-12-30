"""Small mono Foley mixer for the frontier attack studies. Times are milliseconds."""
from math import cos, exp, sin, sqrt, tanh, tau
from random import Random

RATE = 44100


def frame(ms):
    return round(ms * RATE / 1000)


class Gesture:
    def __init__(self, take, seed, plank, grit, duration=1200):
        self.out = [0.] * frame(duration)
        self.plank, self.grit = plank, grit
        self.roll = Random(seed + take).uniform
        self.pitch = (1, .952)[take - 1]

    def _span(self, start, duration):
        first = frame(start)
        count = frame(duration)
        if first < 0 or count <= 0 or first + count > len(self.out):
            raise ValueError(f"gesture exceeds clip at {start} ms + {duration} ms")
        for i in range(count):
            yield first + i, i / count, i / RATE

    def ring(self, start, length, hz, end_hz, gain, rise=1, decay=4):
        """A struck resonance. Pitch settles toward end_hz as the material relaxes."""
        phase = 0.
        for i, u, t in self._span(start, length):
            freq = end_hz + (hz - end_hz) * (1-u)**3
            phase += tau * self.pitch * freq / RATE
            env = min(1, t*1000/rise, (1-u)*7) * exp(-decay*u)
            self.out[i] += gain * env * sin(phase)

    def air(self, start, length, hz, end_hz, gain, crest=.25, q=1.3):
        """Resonant noise with a smooth attack, moving centre and pressure crest."""
        x1 = x2 = y1 = y2 = 0.
        for i, u, _ in self._span(start, length):
            w = tau * self.pitch * (hz + (end_hz-hz)*u) / RATE
            k = sin(w) / (2*q)
            x = self.roll(-1, 1)
            y = (sqrt(3*k)*(x-x2) + 2*cos(w)*y1 - (1-k)*y2) / (1+k)
            x2, x1, y2, y1 = x1, x, y1, y
            env = sin(tau/4 * min(u/crest, (1-u)/(1-crest)))**2
            self.out[i] += gain * env * y

    def grain(self, start, length, source, gain, speed=1, offset=0, cutoff=1600, rise=2):
        """Filter a fragment of either bundled CC0 recording. Stop at its edge."""
        low = 0.
        k = 1 - exp(-tau*cutoff/RATE)
        for i, u, t in self._span(start, length):
            pos = frame(offset) + t * RATE * speed * self.pitch
            j = int(pos)
            if pos < 0 or j+1 >= len(source):
                break
            x = source[j] + (pos-j)*(source[j+1]-source[j])
            low += k * (x-low)
            tail = min(pos if speed < 0 else len(source)-pos, 100.) / 100
            self.out[i] += gain * low * min(1, t*1000/rise, 2*(1-u), tail)

    def finish(self):
        return [tanh(x) for x in self.out]

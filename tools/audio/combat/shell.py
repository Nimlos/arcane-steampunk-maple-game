"""Common shell and grit layers for the Dewclaws. See foley/README.md."""
from array import array
from functools import lru_cache
from math import cos, exp, sin, sqrt, tanh, tau
from pathlib import Path
from random import Random
import sys
import wave

RATE = 44100


@lru_cache
def source(name):
    with wave.open(str(Path(__file__).parent / 'foley' / (name + '.wav'))) as f:
        assert (f.getnchannels(), f.getsampwidth(), f.getframerate()) == (1, 2, RATE)
        data = array('h', f.readframes(f.getnframes()))
    if sys.byteorder != 'little':
        data.byteswap()
    return data


def rasp(heavy, survives, take):
    """Voice the breath behind the plates with a brief, uneven trill."""
    roll = Random(5400 + take * 47 + heavy + 10 * survives).uniform
    size = (.73 if heavy else 1) * (1, .95, 1.07, 1.045, .92)[take]
    ms = (74 if heavy else 96) if survives else (205 if heavy else 174)
    count = round(ms * RATE / 1000)
    # A thin membrane opens gradually and snaps shut. The gaps and the
    # pressure of successive closures wander as less air gets through.
    period = RATE / ((228 if survives else 176) * size)
    air = [0.] * count
    start = 0
    while start < count:
        u = start/count
        gap = int(period * roll(.93, 1.08) * (1 + .13 * u*u))
        width = round(gap * roll(.57, .81))
        pressure = roll(.67, 1) * (.8 + .2 * sin(tau * u * (2 if survives else 4)))
        for j in range(min(count-start, width)):
            phase = j/width
            # The derivative of the airflow excites the shell cavities.
            air[start+j] = pressure * (sin(tau*phase) - .45*sin(2*tau*phase))
        start += gap

    out = [0.] * count
    bands = [(624, 4.5, 1), (1560, 5, .76), (3030, 4, .44)] if survives else [
        (480, 4, 1), (930, 5, .72), (2080, 3.8, .32)]
    for hz, q, weight in bands:
        angle = tau * hz * size / RATE
        k = sin(angle) / (2*q + sin(angle))
        a, b = 2 * cos(angle) * (1-k), 2*k - 1
        prev = older = 0.
        for i, x in enumerate(air):
            y = k * (x - (air[i-2] if i >= 2 else 0)) + a*prev + b*older
            out[i] += y * weight
            older, prev = prev, y
    for i, x in enumerate(out):
        u = i/(count-1)
        out[i] = x * sin(tau * .25 * min(u/.32, (1-u)/.68))**2
    return out


def layer(base, kind, event, take):
    """Press a little wood and loose grain into the animal's own gesture."""
    heavy = kind == 'tough'
    speed = (1.01, .91, 1.08, .955, 1.04)[take]
    grit = 'footstep_snow_00' + str(take % 2)
    out = base.copy()

    power = sum(x*x for x in base)

    def blend(part, start, weight):
        # Match layer energy rather than the height of one loose grain.
        gain = weight * sqrt(power / sum(x*x for x in part))
        for i, x in enumerate(part, start):
            out[i] += x * gain

    def rub(material, at, offset, rate, ms, cutoff, weight):
        # Keep a band of the grain. Fade through both cut edges and spread
        # pressure across the attack, even on the first frame of an impact.
        raw = source(material)
        start, first = round(at * RATE / 1000), round(offset * RATE / 1000)
        length = min(len(out)-start, round(ms * RATE / 1000), int((len(raw)-1-first)/rate))
        part = []
        low = 0
        alpha = 1 - exp(-tau * cutoff / RATE)
        for i in range(length):
            u = first + i*rate
            j = int(u)
            x = raw[j] + (u-j)*(raw[j+1]-raw[j])
            low += alpha*(x-low)
            fade = min(1, i / (.010*RATE), (length-1-i) / (.018*RATE))
            part.append((x-low)*fade*fade)
        blend(part, start, weight)

    if event == 'scuttle':
        rub(grit, 0, 5*take, speed * (1.07 if heavy else 1.46), 84, 450, .48)
    else:
        # Keep the first plate in common. A surviving animal answers it
        # quickly. On defeat, carry the friction under the later leg folds.
        rub('impactPlank_medium_001', 2, take, speed * (1.03 if heavy else 1.54),
            105, 155 if heavy else 235, .51)
        survives = event == 'hurt'
        delay = (48 if heavy else 68) if survives else 51
        blend(rasp(heavy, survives, take), round(delay * RATE / 1000), .4 if survives else .54)
        if survives:
            rub(grit, 49 if heavy else 68, 6*take, 1.42*speed, 92, 370, .36)
        else:
            rub(grit, 101, 3*take, (.78 if heavy else .92)*speed, 185, 265, .42)

    dc = 0
    for i, x in enumerate(out):
        soft = tanh(1.38*x)
        dc += .007*(soft-dc)
        out[i] = (soft-dc) * min(1, (len(out)-1-i)/400)
    trim = .75 / max(map(abs, out))
    return [x*trim for x in out]

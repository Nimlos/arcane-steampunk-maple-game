"""Small offline synthesis helpers. Times are seconds, frequencies are Hz."""
import math

RATE = 48000


def noise(rng, seconds, low, high):
    """Filter seeded white noise, with a short warm-up before the attack."""
    warm = RATE // 100
    samples = [rng.uniform(-1, 1) for _ in range(round(seconds * RATE) + warm)]
    for cutoff, high_pass in ((low, True), (high, False)):
        if not cutoff:
            continue
        alpha = 1 - math.exp(-math.tau * cutoff / RATE)
        for _ in range(2):
            avg = 0.0
            for i, x in enumerate(samples):
                avg += alpha * (x - avg)
                samples[i] = x - avg if high_pass else avg
    samples = samples[warm:]
    rms = math.sqrt(sum(x * x for x in samples) / len(samples))
    return [x / rms for x in samples]


def tone(seconds, hz, decay, end_hz=None):
    """Damped sine with an optional linear frequency sweep."""
    slope = (end_hz - hz) / seconds if end_hz is not None else 0
    return [math.sin(math.tau * t * (hz + 0.5 * slope * t)) * math.exp(-t / decay)
            for i in range(round(RATE * seconds)) for t in (i / RATE,)]


def layer(out, samples, start, gain, attack, decay=None):
    offset = round(start * RATE)
    for i, sample in enumerate(samples[:len(out) - offset]):
        t = i / RATE
        envelope = min(1, t / attack)
        if decay is not None:
            envelope *= math.exp(-t / decay)
        out[offset + i] += sample * gain * envelope

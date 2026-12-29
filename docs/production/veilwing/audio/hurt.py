"""Veilwing surviving a hit. Alternate takes on recoil, replace on defeat."""

from math import sin, tanh, tau
from random import Random

RATE = 44100
# End of feather trail (ms), voice scale, time to the crest of the cry (ms).
_TAKES = ((210, 1.0, 15), (230, 0.91, 21))


def _frame(ms):
    return round(ms * RATE / 1000)


def render(take: int) -> list[float]:
    """Return one dry 44.1 kHz mono reaction, starting on the confirmed hit."""
    if take not in (1, 2):
        raise ValueError("expected hurt take 1 or 2")
    end, pitch, crest = _TAKES[take - 1]
    between = Random(76230 + take).uniform
    out = [0.0] * _frame(end)

    def ruffle(start, peak, stop, edge, gain):
        # A band of noise darkens as the feathers slide back into place.
        fast = slow = air = 0.0
        for i in range(_frame(start), _frame(stop)):
            ms = i * 1000 / RATE
            u = min((ms - start) / (peak - start), (stop - ms) / (stop - peak))
            k = edge * (1 - 0.55 * (ms - start) / (stop - start))
            fast += k * (between(-1, 1) - fast)
            slow += 0.2 * k * (fast - slow)
            air += k * (fast - slow - air)
            out[i] += gain * air * sin(tau * u / 4) ** 2

    # The folded wing catches air. Keep the first 45 ms under the jacket.
    ruffle(0, 8, 63, 0.16, 1.45)
    for start in (2, 11, 24, 106, 122, 141):
        at = start + between(-1, 3)
        ruffle(at, at + between(4, 10), at + 35, between(0.31, 0.5), 0.46)
    ruffle(88, 132, end, 0.12, 1.05)

    # The beak opens at 50 ms and closes at 100 ms. Two slightly divergent
    # voices catch together on the way up, then break into a muffled croak.
    main = rasp = flutter = 0.0
    opening = _frame(50)
    for i in range(_frame(80)):
        ms = 1000 * i / RATE
        rise = min(1, ms / crest)
        fall = min(1, max(0, (ms - crest) / (54 - crest)))
        hz = pitch * (680 + 545 * rise * (2 - rise) - 735 * fall)
        flutter += 0.044 * (between(-1, 1) - flutter)
        main += tau * hz * (1 + 0.19 * flutter) / RATE
        rasp += tau * hz * (0.95 - 0.22 * fall) / RATE
        cry = sin(main) + 0.42 * sin(rasp) + 0.34 * (1 - fall) * sin(2 * main)
        breath = min(1, ms / 6) * (1 - ms / 80) ** 1.3
        out[opening + i] += 0.76 * breath * cry

    return [tanh(x) for x in out]

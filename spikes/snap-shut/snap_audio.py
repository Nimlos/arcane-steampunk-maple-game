"""Fit the approved Snap Shut XII air and whistles to the live claw."""
from array import array
import math

from trial_pcm import MS, RATE, read, write

TICK = RATE // 60
# The common intake starts just after 950 ms. Split at the zero crossing
# half a millisecond before the first jaw sample to keep the attack intact.
INTAKE = 950 * MS
SPLIT = 960 * MS - MS // 2


def _sweep(flight, length):
    """Waveform-similarity overlap-add keeps the two whistles at source pitch."""
    # Read 12 ms grains at normal speed. Space their centres across the
    # entire take and blend their overlapping halves over about 6 ms.
    grains = 27
    hop, remainder = divmod(length, grains + 1)
    if remainder:
        raise ValueError("Snap Shut sweep must fit whole half-grains")
    mixed = list(flight[:2 * hop])
    fade = [(1 - math.cos(math.pi * i / (hop - 1))) / 2 for i in range(hop)]
    for j in range(1, grains):
        pos = round(j * (len(flight) - 2 * hop) / (grains - 1))
        a = mixed[-hop:]
        # Search within ±2.5 ms for a matching whistle phase. Pin the
        # first and last grains to preserve the original attack and fade.
        if j < grains - 1:
            def match(start):
                b = flight[start:start + hop]
                return sum(x * y for x, y in zip(a, b)) / math.sqrt(1 + sum(y * y for y in b))
            pos = max(range(pos - 120, pos + 121), key=match)
        b = flight[pos:pos + hop]
        mixed[-hop:] = [x + (y - x) * w for x, y, w in zip(a, b, fade)]
        mixed.extend(flight[pos + hop:pos + 2 * hop])
    # Preserve the flight's energy over the shorter throw. This gain
    # applies only to the air and whistles, never the intake or contact.
    gain = math.sqrt(sum(x * x for x in flight) / sum(x * x for x in mixed))
    return array("h", (round(gain * x) for x in mixed))


def prepare(snap, out):
    """Create cues for the alternate mix from the hash-verified XII export."""
    flight = read(snap["flight"], 700)
    miss = read(snap["miss"], 1600)
    intake = miss[INTAKE:SPLIT]
    write(out, "fresh-flight", _sweep(flight, 11 * TICK - len(intake)) + intake)

    # A two-update close tap leaves room for one puff at the crest and
    # the complete intake, with a four-millisecond taper on either side.
    close = flight[600 * MS:600 * MS + 2 * TICK - len(intake)]
    for i in range(192):
        for j in (i, -1 - i):
            close[j] = round(close[j] * i / 192)
    write(out, "fresh-close", close + intake)

    for take in "12345":
        write(out, "fresh-bite" + take, read(snap[take], 1600)[SPLIT:])
    write(out, "fresh-miss", miss[SPLIT:])
    write(out, "fresh-recall", miss[1230 * MS:])

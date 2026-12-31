"""Split the approved Trade Places II wind into throw, exchange and catch."""

from array import array

from trial_pcm import MS, read, write


def _fade(samples, length, start):
    for i in range(length):
        index = i if start else -1 - i
        u = i / length
        samples[index] = round(samples[index] * u * u * (3 - 2 * u))


def prepare(wheel, out):
    clean = read(wheel["trade-clean"], 1600)
    caught = read(wheel["trade"], 1600)
    catch = 1040 * MS
    if clean[:catch] != caught[:catch]:
        raise ValueError("Trade Places recordings diverge before the catch")

    # The wheel seats after 200 ms. Let its wind recede through the end
    # of the toss, before the two strands start to cross at 632 ms.
    throw = clean[240 * MS:632 * MS]
    _fade(throw, 120 * MS, start=False)

    # In Escape the press falls 12 updates (200 ms) after the exchange.
    # Place the crossing at +40 ms and retain the whole natural release.
    swap = clean[catch - 200 * MS:1328 * MS]
    _fade(swap, 25 * MS, start=True)

    # The confirmed take includes the clean exchange. Leave that voice
    # running and add just the difference when a blow reaches the wheel.
    shock = array("h", (a - b for a, b in zip(caught[catch:], clean[catch:])))
    for name, samples in (("throw", throw), ("swap", swap), ("shock", shock)):
        write(out, "fresh-" + name, samples)

"""Rebuild the original and weighted takes for the crossings and library."""
import math
import runpy
import struct
import wave
from pathlib import Path

RATE = 44100
PRODUCTION = Path(__file__).resolve().parents[2]


def write(folder, name, samples, scale=32767):
    pcm = [round(x * scale) for x in samples]
    if not any(pcm) or max(map(abs, pcm)) >= 32767:
        raise ValueError(f"{name}: silent or clipped")
    with wave.open(str(folder / f"{name}.wav"), "wb") as w:
        w.setparams((1, 2, RATE, 0, "NONE", ""))
        w.writeframes(struct.pack(f"<{len(pcm)}h", *pcm))
    power = sum(x*x for x in samples) / len(samples)
    print(f"{name:14} {len(samples)*1000/RATE:4.0f} ms  "
          f"{20*math.log10(max(map(abs,samples))):5.1f} dB peak  {10*math.log10(power):5.1f} dB RMS")


def takes(folder, cue, peaks):
    render = runpy.run_path(str(folder / f"{cue}.py"))["render"]
    result = []
    for number, peak in enumerate(peaks, 1):
        raw = render(number)
        # Keep the waterfall's circular join intact.
        if cue != "falls":
            dc = sum(raw) / len(raw)
            raw = [(x-dc)*min(1, i/16, (len(raw)-1-i)/220) for i, x in enumerate(raw)]
        gain = 10**(peak/20) / max(map(abs, raw))
        samples = [v*gain for v in raw]
        write(folder, f"{cue}-{number}", samples)
        result.append(samples)
    return result


def gaits(folder, hooks, scale):
    # The library triggers one file at clip start. Offset the second plant
    # to pose 9. The interactive crossing fires each plant separately.
    for gait, ms in [('patrol', 800), ('pursuit', 400)]:
        gap = RATE * ms // 1000 - len(hooks[0])
        write(folder, gait, hooks[0] + [0.0]*gap + hooks[1], scale)


def main():
    keeper = PRODUCTION / "boughkeeper/audio"
    takes(keeper, "falls", [-12])
    hooks = takes(keeper, "hook", [-13, -16, -14])
    for cue, count, peak in [("hurt", 3, -7), ("defeat", 2, -6), ("creak", 2, -10),
                             ("leaves", 2, -10), ("strike", 2, -8)]:
        takes(keeper, cue, [peak]*count)
    gaits(keeper, hooks, 32767)
    bird = PRODUCTION / "veilwing/audio"
    takes(bird, "wing", [-12, -14, -13])
    for cue, peak in [("stone", -9), ("hurt", -8), ("defeat", -7), ("dive", -8)]:
        takes(bird, cue, [peak]*2)


def weighted():
    keeper, bird = (PRODUCTION / name / "weight" for name in ("boughkeeper", "veilwing"))
    matcher = runpy.run_path(str(keeper / "match.py"))
    for folder, cues in [(keeper, matcher["TAKES"]),
                         (bird, dict(wing=3, hurt=2, defeat=2, dive=2))]:
        for cue, count in cues.items():
            matcher["build"](cue, count, folder)

    # Keep both B plants bit-identical to their solo takes in the library.
    hooks = [matcher["read"](keeper / f"hook-{n}.wav") for n in (1, 2)]
    gaits(keeper, hooks, 32768)


if __name__ == "__main__":
    main()
    weighted()

"""Render only B. Match each whole gesture against the original at 44.1 kHz."""
import math
import runpy
import struct
import wave
from pathlib import Path

HERE = Path(__file__).resolve().parent
ORIGINAL = HERE.parent / "audio"
FOLEY = HERE.parents[3] / "tools/audio/combat/foley"
TAKES = {"hook": 3, "hurt": 3, "strike": 2, "defeat": 2}
RATE = 44100


def read(path):
    with wave.open(str(path), "rb") as f:
        if f.getparams()[:3] != (1, 2, RATE):
            raise ValueError(f"{path}: expected mono 16-bit 44100 Hz")
        n = f.getnframes()
        return [v / 32768 for v in struct.unpack(f"<{n}h", f.readframes(n))]


def normalized(samples):
    peak = max(map(abs, samples))
    return [v / peak for v in samples]


def biquad(samples, b0, b1, b2, a1, a2):
    x1 = x2 = y1 = y2 = 0.
    for x in samples:
        y = b0*x + b1*x1 + b2*x2 - a1*y1 - a2*y2
        yield y
        x1, x2, y1, y2 = x, x1, y, y1


def energy(samples):
    # K weighting at 44.1 kHz. No programme gate on sub-400 ms effects.
    shelf = biquad(samples, 1.53084123, -2.65098, 1.16907908, -1.66365511, .71259543)
    weighted = biquad(shelf, 1, -2, 1, -1.98916967, .98919904)
    return sum(v*v for v in weighted)


def match(original, raw):
    if len(raw) != len(original) or not all(map(math.isfinite, raw)):
        raise ValueError("invalid render or changed timing")
    dc = sum(raw) / len(raw)
    dry = [(x-dc)*min(1, i/16, (len(raw)-1-i)/220) for i, x in enumerate(raw)]
    gain = math.sqrt(energy(original) / energy(dry))
    pcm = [round(x*gain*32768) for x in dry]
    peak = max(map(abs, pcm)) / 32768
    if not 0 < peak < .95:
        raise ValueError(f"check headroom before export, peak {peak:.3f}")
    delta = 10*math.log10(energy(v/32768 for v in pcm) / energy(original))
    if abs(delta) > .05:
        raise ValueError(f"level mismatch {delta:.3f} dB")
    return pcm, delta, 20*math.log10(peak)


def build(cue, count, folder=HERE):
    render = runpy.run_path(str(folder / f"{cue}.py"))["render"]
    for take in range(1, count+1):
        name = f"{cue}-{take}.wav"
        original = read(folder.parent / "audio" / name)
        plank = normalized(read(FOLEY / "impactPlank_medium_001.wav"))
        grit = normalized(read(FOLEY / f"footstep_snow_00{(take-1)%2}.wav"))
        raw = render(take, normalized(original), plank, grit)
        pcm, delta, peak = match(original, raw)
        with wave.open(str(folder / name), "wb") as w:
            w.setparams((1, 2, RATE, 0, "NONE", ""))
            w.writeframes(struct.pack(f"<{len(pcm)}h", *pcm))
        print(f"{name:14} {len(pcm)*1000/RATE:4.0f} ms  {delta:+.4f} dB vs A  {peak:.1f} dBFS peak")


if __name__ == "__main__":
    for cue, count in TAKES.items():
        build(cue, count)

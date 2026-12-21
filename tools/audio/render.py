"""Render the Traveller's original movement one-shots. No external samples."""
import math
from pathlib import Path
import struct
import wave

from dsp import RATE
from steps import step
from jump import jump
from land import land
from grass import grass
from pipe import pipe

OUT = Path(__file__).resolve().parents[2] / "cmd/game/sounds"


def render(name, samples, peak_db):
    # Remove DC and taper the edges, keeping the initial strike sharp.
    mean = sum(samples) / len(samples)
    for i, x in enumerate(samples):
        fade = min(1, i / (RATE * 0.0005), (len(samples) - 1 - i) / (RATE * 0.012))
        samples[i] = (x - mean) * fade
    gain = 10 ** (peak_db / 20) / max(map(abs, samples))
    pcm = [round(x * gain * 32767) for x in samples]
    with wave.open(str(OUT / (name + ".wav")), "wb") as file:
        file.setparams((1, 2, RATE, 0, "NONE", ""))
        file.writeframes(struct.pack(f"<{len(pcm)}h", *pcm))
    power = sum(x * x for x in pcm) / (32767 ** 2 * len(pcm))
    print(f"{name:8} {len(pcm) * 1000 / RATE:3.0f} ms  {peak_db:3} dB peak  {10 * math.log10(power):5.1f} dB RMS")


if __name__ == "__main__":
    OUT.mkdir(exist_ok=True)
    for i in range(6):
        render(f"walk{i}", step(False, i), -16)
        render(f"run{i}", step(True, i), -13)
        render(f"grass{i}", grass(i), -16)
        render(f"pipe{i}", pipe(i), -17)
    for i in range(4):
        render(f"jump{i}", jump(i), -12)
        render(f"land{i}", land(False, i), -11)
        render(f"drop{i}", land(True, i), -8)

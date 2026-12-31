"""Make a blind Grand Assembly comparison from two local PCM renders."""
import argparse
import base64
import hashlib
import json
import math
from pathlib import Path

from trial_pcm import RATE, read

HERE = Path(__file__).parent
ORIGINAL = {
    "deploy": "adea76630c2b0791ef285e36bc09583b3593566b07fc51631fa3287637337cf9",
    "clamp": "2cfacf91232fd37c19b6ca136baff231148dee8f8f6207a2277261988d6b225b",
    "clamp-empty": "f00d881db5374c19f9993aa8352b4081625f02e72d9bff9c651336045ba9a1e7",
}


def filter_stage(samples, b, a):
    x1 = x2 = y1 = y2 = 0.
    for x in samples:
        y = b[0]*x + b[1]*x1 + b[2]*x2 - a[0]*y1 - a[1]*y2
        x1, x2, y1, y2 = x, x1, y, y1
        yield y


def loudness(samples):
    """Mono BS.1770 K weighting at 48 kHz, 400 ms windows with 75% overlap."""
    shelf = filter_stage(samples, (1.53512485958697, -2.69169618940638, 1.19839281085285),
                          (-1.69065929318241, .73248077421585))
    weighted = filter_stage(shelf, (1, -2, 1), (-1.99004745483398, .99007225036621))
    power = [(y / 32768)**2 for y in weighted]
    hop = RATE // 10
    blocks = [sum(power[i:i+4*hop]) / (4*hop) for i in range(0, len(power)-4*hop+1, hop)]
    audible = [v for v in blocks if v > 10**((-70 + .691) / 10)]
    if not audible:
        raise ValueError("silent comparison")
    gate = sum(audible) / len(audible) / 10
    kept = [v for v in audible if v > gate]
    return -.691 + 10 * math.log10(sum(kept) / len(kept))


def build(old, target):
    clips = {}
    for cue, digest in ORIGINAL.items():
        name = "fresh-" + cue
        reference = (old / (name + ".wav")).read_bytes()
        if hashlib.sha256(reference).hexdigest() != digest:
            raise ValueError("expected revision 9 " + cue)
        variants = [""] if cue == "clamp-empty" else ["", "2", "3"]
        files = [reference] + [(HERE / "sounds" / (name + n + ".wav")).read_bytes() for n in variants]
        tracks = []
        for raw in files:
            wav = base64.b64encode(raw).decode()
            pcm = read(wav)
            # Use the same one-second spacing and 75 ms lead-in as
            # the isolated A/B player so the meter sees the same onset.
            lead = RATE * 75 // 1000
            level = loudness(([0]*lead + list(pcm) + [0]*(RATE-lead-len(pcm))) * 6)
            tracks.append((wav, level))
        quietest = min(level for _, level in tracks)
        print(cue, "LUFS before matching", [round(level, 2) for _, level in tracks])
        clips[cue] = [{"wav": wav, "gain": .72 * 10**((quietest-level)/20)}
                      for wav, level in tracks]
    page = (HERE / "assembly_review.html").read_text()
    target.write_text(page.replace("/*CLIPS*/", json.dumps(clips)))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("original", type=Path, help="directory with the three revision 9 WAVs")
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    build(args.original, args.output)

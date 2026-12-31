"""Prepare the reviewed recordings and render the crab for the private trial."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import shutil
import sys

from trial_pcm import MS, read, write
import assembly_clamp
import assembly_deploy
import grenade_audio
import snap_audio
import wheel_audio

HERE = Path(__file__).resolve().parent
OUT = HERE / "sounds"
GAME = HERE.parents[1] / "cmd/game/sounds"
# codex-machinist-sound revisions II, III and XII, respectively.
WHEEL = "b039140ab8842e3feb41ba6c7498412572d6e22fb006569b075a0a40c3a78ff7"
GRENADE = "4b4939297640d9144d4c44ccbc395d71f6c3021c6947ed5840896ce8e873771f"
SNAP = "c3335d521383ba5d7f7cfba6afadb5e161f8b650a21c02b429401713fe914f41"


def recordings(folder, digest):
    data = (folder / f"{digest}.html").read_bytes()
    if hashlib.sha256(data).hexdigest() != digest:
        raise ValueError(f"Unexpected studio export for {digest}")
    marker, key = ("const pack=", "clips") if digest == SNAP else ("const data=", "sounds")
    payload, _ = json.JSONDecoder().raw_decode(data.decode().split(marker, 1)[1])
    return payload[key]


def excerpt(name, source, start_ms, end_ms):
    samples = read(source)
    if end_ms * MS > len(samples):
        raise ValueError(f"Short recording for {name}")
    samples = samples[start_ms * MS:end_ms * MS]
    # Four milliseconds of fade at each edit keeps cuts between samples quiet.
    for i in range(192):
        for j in (i, -1 - i):
            samples[j] = round(samples[j] * i / 192)
    write(OUT, name, samples)


def prepare(folder):
    wheel = recordings(folder, WHEEL)
    grenade = recordings(folder, GRENADE)
    snap = recordings(folder, SNAP)
    snap_audio.prepare(snap, OUT)
    wheel_audio.prepare(wheel, OUT)
    grenade_audio.prepare(grenade, OUT)
    assembly_deploy.prepare(OUT)
    assembly_clamp.prepare(OUT)

    # Keep the previous edits available for a same-gain comparison.
    excerpt("flight", snap["flight"], 517, 700)
    for take in "12345":
        excerpt("bite" + take, snap[take], 950, 1540)
    excerpt("miss", snap["miss"], 950, 1540)
    excerpt("recall", snap["miss"], 1230, 1540)

    excerpt("throw", wheel["trade-clean"], 250, 450)
    excerpt("swap", wheel["trade-clean"], 850, 1300)
    excerpt("shock", wheel["trade"], 1040, 1600)

    excerpt("lob", grenade["grenade-full"], 110, 410)
    excerpt("fuse", grenade["grenade-full"], 560, 1760)
    excerpt("burst", grenade["grenade"], 1120, 1600)
    excerpt("ready", grenade["grenade-reset"], 0, 240)
    for cue in ("contact", "ordinary-hurt", "ordinary-defeat", "swing"):
        shutil.copyfile(GAME / "shell" / f"{cue}-1.wav", OUT / f"{cue}.wav")
    shutil.copyfile(GAME / "score/reedbank.ogg", OUT / "reedbank.ogg")


def install():
    """Give native builds this user's effects without embedding the private bank."""
    if sys.platform == "darwin":
        cache = Path.home() / "Library/Caches"
    elif sys.platform == "win32":
        cache = Path(os.environ["LocalAppData"])
    else:
        cache = Path(os.environ.get("XDG_CACHE_HOME") or Path.home() / ".cache")
    target = cache / "beyond-the-aetherline" / "machinist"
    target.mkdir(mode=0o700, parents=True, exist_ok=True)
    for cue in [*sorted(OUT.glob("fresh-*.wav")), OUT / "fuse.wav", OUT / "burst.wav", OUT / "ready.wav"]:
        shutil.copyfile(cue, target / cue.name)
    print(f"Installed the Machinist game effects in {target}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("folder", type=Path, nargs="?",
                        default=Path.home() / ".local/share/arcane-art/public/files")
    parser.add_argument("--install", action="store_true",
                        help="also save the final effects to the local game cache")
    args = parser.parse_args()
    prepare(args.folder)
    if args.install:
        install()

"""Write the self-contained Boughkeeper comparison to stdout."""
import json
import sys

from match import HERE, ORIGINAL, TAKES

ROOT = HERE.parents[3]
sys.path.insert(0, str(ROOT / "tools/art"))

import gallery
import monsters
from artkit.context import ArtContext


def export():
    ctx = ArtContext.from_env(ROOT)
    form = next(f for f in monsters.package(ctx)["forms"] if f["id"] == "boughkeeper")
    studies = ROOT / "docs/art/studies"
    hero = gallery.entry(ctx, "Studies", studies / "first-crossing-motion/traveller.png")
    player = {name: faces["original"] for name, faces in monsters.clips_for(hero).items()
              if name in ("idle", "run")}
    audio = {}
    for version, folder in (("A", ORIGINAL), ("B", HERE)):
        for cue, count in TAKES.items():
            for n in range(1, count+1):
                audio[f"{version}-{cue}-{n}"] = monsters.encoded((folder / f"{cue}-{n}.wav").read_bytes())
    audio["falls"] = monsters.encoded((ORIGINAL / "falls-1.wav").read_bytes())
    for cue in ("swing", "contact"):
        path = ROOT / f"cmd/game/sounds/shell/{cue}-1.wav"
        audio[cue] = monsters.encoded(path.read_bytes())
    sheet, = form["sheets"]
    data = dict(audio=audio, counts=TAKES, sheet=sheet, anchor=form["anchor"], lift=form["lift"],
                clips={name: faces["right"] for name, faces in form["clips"].items()},
                forest=monsters.png(studies / "boughkeeper-crossing/mist.png"),
                hero=hero["image"], player=player)
    return (HERE / "compare.html").read_text().replace("/*DATA*/", json.dumps(data))


if __name__ == "__main__":
    print(export())

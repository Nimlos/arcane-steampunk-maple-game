"""Export a standalone, silent review from the same clips as the Monster Library."""
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
sys.path.insert(0, str(ROOT / "tools/art"))

import gallery
import monsters
from artkit.context import ArtContext


def export():
    ctx = ArtContext.from_env(ROOT)
    form = next(f for f in monsters.package(ctx)["forms"] if f["id"] == "boughkeeper")
    hero = gallery.entry(ctx, "Studies", ROOT / "docs/art/studies/first-crossing-motion/traveller.png")
    player = {name: faces["original"] for name, faces in monsters.clips_for(hero).items()
              if name in ("idle", "run", "hurt")}
    keeper, = form["sheets"]
    data = dict(keeper=keeper, portrait=form["portrait"], clips=form["clips"],
                anchor=form["anchor"], contact=form["contact"], lift=form["lift"],
                hero=hero["image"], player=player,
                forest=monsters.png(ROOT / "docs/art/studies/boughkeeper-crossing/mist.png"))
    return (HERE / "crossing.html").read_text().replace("/*DATA*/", json.dumps(data))


if __name__ == "__main__":
    print(export())

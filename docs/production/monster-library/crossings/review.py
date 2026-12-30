"""Export both playable crossings in a single offline review."""
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
PRODUCTION = HERE.parents[1]
ROOT = PRODUCTION.parents[1]
sys.path.insert(0, str(ROOT / "tools/art"))

import gallery
import monsters
from artkit.context import ArtContext


def sounds(files):
    return [monsters.encoded(path.read_bytes()) for path in files]


def study(form, scene, cues):
    sheet, = form["sheets"]
    folder = PRODUCTION / form["id"]
    audio = {}
    for name, count in cues.items():
        # Leave warnings that belong to the scenery on their original track.
        source = folder / ("audio" if name in {"creak", "leaves", "stone"} else "weight")
        audio[name] = sounds(source / f"{name}-{i}.wav" for i in range(1, count+1))
    return dict(audio=audio, sheet=sheet, portrait=form["portrait"], clips=form["clips"],
                anchor=form["anchor"], contact=form["contact"], lift=form["lift"],
                scene=monsters.png(ROOT / "docs/art/studies" / scene))


def export():
    ctx = ArtContext.from_env(ROOT)
    forms = {f["id"]: f for f in monsters.package(ctx)["forms"]}
    hero = gallery.entry(ctx, "Studies", ROOT / "docs/art/studies/first-crossing-motion/traveller.png")
    player = {name: faces["original"] for name, faces in monsters.clips_for(hero).items()
              if name in ("idle", "run", "hurt")}
    game = ROOT / "cmd/game/sounds"
    shared = {cue: sounds(game / "shell" / f"{cue}-{i}.wav" for i in range(1, 4))
              for cue in ("contact", "swing")}
    shared["run"] = sounds(game / f"run{i}.wav" for i in range(4))
    shared["falls"] = sounds([PRODUCTION / "boughkeeper/audio/falls-1.wav"])
    data = dict(hero=hero["image"], player=player, audio=shared,
                boughkeeper=study(forms["boughkeeper"], "boughkeeper-crossing/mist.png",
                                  dict(creak=2, leaves=2, hook=3, hurt=3, defeat=2, strike=2)),
                veilwing=study(forms["veilwing"], "veilwing-ledge/ledge.png",
                               dict(wing=3, stone=2, hurt=2, defeat=2, dive=2)))
    template = (HERE / "crossing.html").read_text()
    script = (HERE / "listening.js").read_text()
    return template.replace("/*LISTENING*/", script).replace("/*DATA*/", json.dumps(data))


if __name__ == "__main__":
    print(export())

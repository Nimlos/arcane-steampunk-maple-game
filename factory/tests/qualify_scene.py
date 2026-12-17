"""Opt-in real Glasswater packet qualification. No coordinator, board or publication."""
import argparse
import json
import os
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "lib"))
from factorykit import artist, config, scene_review as review, workers  # noqa: E402


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("fixture", type=Path, help="isolated copy under /tmp")
    parser.add_argument("role", choices=["compositor-review", "compositor-verify"])
    parser.add_argument("--resume", action="store_true")
    args = parser.parse_args()
    base = args.fixture.resolve()
    if base.parent != Path("/tmp") or not base.name.startswith("protocol-172-"):
        parser.error("use a dedicated /tmp/protocol-172-* copy")
    role = config.role(config.load(), args.role)
    layout = "docs/art/scenes/glasswater-station/scene.json"
    target = base / "glasswater-yard-v1.png"
    approved = json.loads((config.REPO / "docs/art/targets/approved.json").read_text())
    if review.sha(review.read(target)) != approved[target.stem]:
        parser.error("unapproved target")
    folder = base / "frames/gallery.out"
    with tempfile.TemporaryDirectory() as tmp:
        studio = Path(tmp).resolve()
        artist.write(studio, {layout: review.read(base / layout)})
        artist.stage_motion(studio, folder, layout)
    index = review.read(folder / "scene-glasswater-station-motion.md")
    data, manifest = review.plan(folder, "glasswater-station",
                                 json.loads(review.read(base / layout)), layout, index)
    # First assigned packet at X0 and X304, last outward packet and first return.
    spans = list(review.batches(data["sheets"]))
    selected = []
    for group in ("x0", "x304", "out", "back"):
        ranges = [(i, j) for i, j in spans if data["sheets"][i]["group"] == group]
        i, j = ranges[-1 if group == "out" else 0]
        selected.extend(data["sheets"][i:j])
    data["sheets"] = selected
    inputs = [base / f"{name}.md" for name in ("issue", "feedback-4", "implement", "checks")]
    _, brief = review.packet_instructions(role, inputs)
    identity = review.sha((manifest + brief + role.model + role.effort +
                           review.sha(review.read(Path(review.__file__)))).encode())
    archive = base / "qualification"
    work = archive / role.name / identity
    if work.resolve() != work:
        parser.error("unsafe output")
    work.mkdir(parents=True, exist_ok=True)
    first = work / "0000-0006.json"
    if args.resume != first.exists():
        parser.error("unexpected resume state")
    saved = review.read(first) if args.resume else None
    budget = review.Budget(work / "budget.json", 600)
    env = {"HOME": str(Path.home()), "PATH": "/usr/bin:/bin", "LANG": "C.UTF-8"}
    logs, errors = [], []
    tools = config.REPO if (config.REPO / ".venv").exists() else config.REPO.parents[1]

    def command(root, output):
        return artist.command(role, root, output, tools)

    launch = review.packet_launcher(work, budget, command, workers._run, env, logs, errors)
    print(work, flush=True)

    def interrupted(root, images, prompt, key):
        if not args.resume and first.exists():
            raise InterruptedError("planned stop after persisted X0")
        if args.resume and key == "0000-0006":
            raise RuntimeError("repeated X0")
        if budget.totals["calls"] >= 8:
            raise RuntimeError("qualification call limit")
        code, text = launch(root, images, prompt, key)
        print(key, code, text[:110], budget.totals, flush=True)
        if code:
            raise RuntimeError(errors[-1][-700:])
        return code, text

    try:
        stop, evidence = review.inspect(role, folder, archive, data, identity, target, brief, interrupted)
        if stop:
            raise RuntimeError(stop)
        if not args.resume or evidence.count("INSPECTED") < 4 or review.read(first) != saved:
            raise RuntimeError("incomplete qualification or changed initial checkpoint")
        print("Resumed without replay.", len(selected), "sheets,", sum(s["count"] for s in selected), "frames")
    except InterruptedError:
        if args.resume or not first.exists():
            raise
        print("Checkpoint persisted. Restart with --resume.")
    finally:
        tag = "resume" if args.resume else "first"
        review.atomic(work / f"{tag}.json", dict(stdout=logs, stderr=errors))


if __name__ == "__main__":
    main()

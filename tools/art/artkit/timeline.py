"""Pixelaite frame timing shared by the gallery and scene player."""
from pathlib import Path

from artkit.context import ArtContext
from artkit.lua import ArtError, run_sprite


def timeline(ctx: ArtContext, source: Path, png: Path, width: int, height: int):
    if not source.is_file():
        raise ArtError(f"Missing animation source: {source}")
    if source.resolve() != source:
        raise ArtError(f"linked source: {source}")
    sprite = run_sprite(ctx, source, seed=1)
    durations = [f["duration"] for f in sprite["frames"]]
    tags = sprite["tags"]
    if (width, height) != (sprite["w"] * len(durations), sprite["h"]):
        raise ArtError(f"{png}: strip dimensions disagree with {source}")
    if any(not isinstance(ms, int) or ms <= 0 for ms in durations):
        raise ArtError(f"{source}: expected positive frame durations in ms")
    for tag in tags:
        if not 1 <= tag["from"] <= tag["to"] <= len(durations):
            raise ArtError(f"{source}: invalid frame range for {tag['name']}")
    return sprite["w"], durations, tags

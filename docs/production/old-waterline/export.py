"""Export and test the isolated Old Waterline room from a worktree root.

    PIXELAITE_PX="$PWD/../../tools/pixelaite/px/px.lua" \
      ../../.venv/bin/python docs/production/old-waterline/export.py "$(mktemp -d)"

The two JSON files use existing art paths. Nothing is registered or embedded.
"""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[3] / "tools/art"))
import export_hunts


if __name__ == "__main__":
    export_hunts.main(legacy=True)

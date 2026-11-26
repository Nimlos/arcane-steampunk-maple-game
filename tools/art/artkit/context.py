"""Where the art runner finds the repo, its assets, and pixelaite."""

import os
from dataclasses import dataclass
from pathlib import Path


@dataclass(frozen=True)
class ArtContext:
    root: Path
    assets: Path
    px_lua: Path
    pixelaite: Path

    @classmethod
    def from_env(cls, root: Path) -> "ArtContext":
        """$PIXELAITE_PX overrides px.lua, so a factory worktree can use the main checkout's submodule."""
        root = Path(root).resolve()
        px_lua = Path(os.environ.get("PIXELAITE_PX") or root / "tools/pixelaite/px/px.lua").resolve()
        return cls(root=root, assets=root / "assets", px_lua=px_lua, pixelaite=px_lua.parent.parent)

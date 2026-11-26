"""Shared fixtures for the art runner tests: a tiny repo with an 8x8 skeleton."""

import json
import os
import shutil
import tempfile
import unittest
from pathlib import Path

from artkit.assets import Asset
from artkit.context import ArtContext

REPO = Path(__file__).resolve().parents[3]

PALETTE = """return {
  {"outline", "#1b1420"},
  {"brass",   "#b88a3a"},
  {"rune",    "#3fc1c9"},
}
"""

# An 8x8, two-frame skeleton with the same fields and functions as spike 1's.
SKELETON = """local M = {}
M.W, M.H = 8, 8
M.palette = require("palette")
M.order = { "base", "hat" }
M.frames = { { dy = 0, ms = 200 }, { dy = 1, ms = 200 } }
M.tags = { {"idle", 1, 2} }
function M.anchors(f) return { top = {4, 1 + M.frames[f].dy} } end
function M.sprite()
  local s = px.sprite{ w = M.W, h = M.H, palette = M.palette }
  for f = 1, #M.frames do
    s:cel("_frame", f)
    s:duration(f, M.frames[f].ms)
  end
  for _, t in ipairs(M.tags) do s:tag(t[1], t[2], t[3]) end
  return s
end
function M.each(s, name, fn)
  for f = 1, #M.frames do fn(s:cel(name, f), M.anchors(f), f) end
end
return M
"""

KINDS = {"body": [8, 8], "gear": [8, 8], "prop": [8, 8]}

# A prop with one brass pixel at (1, 1).
DOT = """local s = px.sprite{ w = 8, h = 8, palette = require("palette") }
s:layer("x"):px(1, 1, "brass")
return s
"""

# The body: layer "base" fills the bottom half in both frames.
BODY = """local sk = require("skeleton")
local s = sk.sprite()
sk.each(s, "base", function(c) c:fill(0, 4, 8, 4, "outline") end)
return s
"""

# Gear: layer "hat" draws on the top anchor in both frames.
GEAR = """local sk = require("skeleton")
local s = sk.sprite()
sk.each(s, "hat", function(c, a) c:fill(a.top[1] - 1, a.top[2], 3, 2, "brass") end)
return s
"""

# Gear that creates "hat" before "base", both on pixel (1, 1). The skeleton
# order (base, hat) must put the hat on top.
GEAR_HAT_THEN_BASE = """local sk = require("skeleton")
local s = sk.sprite()
sk.each(s, "hat", function(c) c:px(1, 1, "rune") end)
sk.each(s, "base", function(c) c:px(1, 1, "outline") end)
return s
"""
HAT_RGB = (0x3F, 0xC1, 0xC9)


def make_repo(tmp: Path) -> ArtContext:
    assets = tmp / "assets"
    assets.mkdir(parents=True)
    (assets / "palette.lua").write_text(PALETTE)
    (assets / "skeleton.lua").write_text(SKELETON)
    (assets / "kinds.json").write_text(json.dumps(KINDS))
    return ArtContext.from_env(tmp)


def make_asset(ctx: ArtContext, rel: str, kind: str, pole: str, lua: str) -> Asset:
    path = ctx.assets / rel
    path.mkdir(parents=True, exist_ok=True)
    (path / "asset.json").write_text(json.dumps({"kind": kind, "pole": pole}))
    (path / "sprite.lua").write_text(lua)
    return Asset(path, kind, pole)


class TempRepoCase(unittest.TestCase):
    def setUp(self):
        self.tmp = Path(tempfile.mkdtemp(prefix="arttest-"))
        os.environ.setdefault("PIXELAITE_PX", str(REPO / "tools/pixelaite/px/px.lua"))

    def tearDown(self):
        shutil.rmtree(self.tmp, ignore_errors=True)


ART_PY = Path(__file__).resolve().parents[1] / "art.py"


def run_cli(ctx: ArtContext, *args: str):
    """Run art.py against the temp repo, as a subprocess."""
    import subprocess
    import sys
    env = dict(os.environ, PIXELAITE_PX=str(ctx.px_lua))
    return subprocess.run([sys.executable, str(ART_PY), "--root", str(ctx.root), *args],
                          capture_output=True, text=True, env=env)


def render(ctx: ArtContext, asset: Asset) -> None:
    p = run_cli(ctx, "render", str(asset.path))
    if p.returncode != 0:
        raise AssertionError(f"render failed: {p.stdout}{p.stderr}")


def rules(findings) -> list[str]:
    return sorted(f.rule for f in findings)

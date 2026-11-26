"""Watercolor concept sheets, rendered with pixelaite's paint/render.py from a folder under assets/.

pixelaite serves its own folder and loads scripts from its assets/. To render a script that
lives in this repo, a temporary folder stands in for pixelaite's root: it links pixelaite's
paint/ folder and the concept folder, so nothing is written inside the submodule.
"""

import importlib.util
import tempfile
from pathlib import Path

from artkit.context import ArtContext
from artkit.lua import ArtError

SETUP = ("run `.venv/bin/pip install -r tools/art/requirements.txt`, "
         "`.venv/bin/python -m playwright install chromium`, "
         "and `(cd tools/pixelaite/paint && npm ci)`")


def load_renderer(ctx: ArtContext):
    path = ctx.pixelaite / "paint" / "render.py"
    if not path.exists():
        raise ArtError(f"{path} not found: run `git submodule update --init`")
    if not (ctx.pixelaite / "paint" / "node_modules" / "p5.brush").exists():
        raise ArtError(f"p5.brush is not installed: {SETUP}")
    try:
        import playwright  # noqa: F401
    except ImportError:
        raise ArtError(f"Playwright is not installed: {SETUP}") from None
    spec = importlib.util.spec_from_file_location("pixelaite_paint_render", path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def render_concept(ctx: ArtContext, concept_dir: Path) -> None:
    """Write concept_dir/render.png (the painting) and preview.png (pixelaite's critique sheet)."""
    concept_dir = concept_dir.resolve()
    if not (concept_dir / "paint.js").exists():
        raise ArtError(f"no paint.js in {concept_dir}")
    renderer = load_renderer(ctx)
    with tempfile.TemporaryDirectory(prefix="art-concept-") as tmp:
        root = Path(tmp)
        (root / "paint").symlink_to(ctx.pixelaite / "paint", target_is_directory=True)
        (root / "assets").mkdir()
        (root / "assets" / "concept").symlink_to(concept_dir, target_is_directory=True)
        renderer.ROOT, renderer.ASSETS = root, root / "assets"
        try:
            frames, *_ = renderer.render_png("assets/concept/paint.js")
        except Exception as e:  # pixelaite raises RuntimeError for JS errors, Playwright its own errors
            raise ArtError(f"watercolor render failed: {e}\nIf Chromium is missing: {SETUP}") from None
    frames[0].save(concept_dir / "render.png")
    renderer.preview(frames[0], concept_dir / "preview.png")

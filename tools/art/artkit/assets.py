"""Finding assets: every folder under assets/ that holds an asset.json."""

import json
from dataclasses import dataclass
from pathlib import Path

POLES = {"good", "evil", "both"}


@dataclass(frozen=True)
class Asset:
    path: Path
    kind: str
    pole: str

    @property
    def script(self) -> Path:
        return self.path / "sprite.lua"


@dataclass(frozen=True)
class AssetError:
    """A folder with an asset.json that can't be read as an asset."""
    path: Path
    message: str


def read_asset(path: Path) -> Asset | AssetError:
    try:
        meta = json.loads((path / "asset.json").read_text())
    except (OSError, json.JSONDecodeError) as e:
        return AssetError(path, f"asset.json isn't valid JSON: {e}")
    if not isinstance(meta, dict) or not isinstance(meta.get("kind"), str):
        return AssetError(path, 'asset.json needs a "kind" string')
    if meta.get("pole") not in POLES:
        return AssetError(path, f'asset.json "pole" must be one of {", ".join(sorted(POLES))}')
    return Asset(path, meta["kind"], meta["pole"])


def find_assets(assets_root: Path) -> list[Asset | AssetError]:
    """Every asset under assets_root, sorted by path. Concept sheets are skipped: they aren't sprites."""
    if not assets_root.exists():
        return []
    concept = assets_root / "concept"
    found = [read_asset(meta.parent) for meta in assets_root.rglob("asset.json")
             if concept not in meta.parents]
    # A sprite.lua without an asset.json would otherwise escape the lint entirely.
    found += [AssetError(script.parent, "sprite.lua without an asset.json: add one with its kind and pole")
              for script in assets_root.rglob("sprite.lua")
              if concept not in script.parents and not (script.parent / "asset.json").exists()]
    # Generated comparison sheets are local. Production PNGs must be registered.
    for group in ("sprites", "gear"):
        for png in (assets_root / group).rglob("*"):
            if png.suffix.lower() != ".png" or png.name == "preview.png":
                continue
            if png.name != "render.png" or not (png.parent / "asset.json").is_file():
                found.append(AssetError(png, "expected render.png beside asset.json and sprite.lua"))
    return sorted(found, key=lambda a: a.path)


def load_kinds(assets_root: Path) -> dict[str, tuple[int, int]]:
    path = assets_root / "kinds.json"
    if not path.exists():
        return {}
    return {k: (int(v[0]), int(v[1])) for k, v in json.loads(path.read_text()).items()}

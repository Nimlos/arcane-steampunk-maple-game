"""Pack the private, unapproved city paintings into one offline review."""
import base64
import hashlib
import json
from pathlib import Path
import sys

here = Path(__file__).resolve().parent
desk = Path.home() / ".local/share/arcane-art/public/files"


def painting(path, expected=None):
    if expected and not path.exists():
        path = desk / (expected + ".png")
    data = path.read_bytes()
    if expected and hashlib.sha256(data).hexdigest() != expected:
        raise ValueError(f"{path} differs from the reviewed image")
    return "data:image/png;base64," + base64.b64encode(data).decode("ascii")


def section(text, heading):
    marker = f"\n## {heading}\n"
    if text.count(marker) != 1:
        raise ValueError(f"Expected a single {heading} section")
    return text.split(marker)[1].split("\n## ")[0].strip()


def records():
    """Use the direction given to the artists, including each area's audio brief."""
    direction = (here / "city-feel.md").read_text()
    cities = json.loads((here / "cities.json").read_text())
    for city in cities:
        hook, life, aim, _ = section(direction, city["name"]).split("\n\n")
        feeling, voice = hook.splitlines()
        city["feeling"] = feeling.strip("*")
        city["voice"] = voice.strip("*")
        city["life"] = life.replace("\n", " ")
        city["aim"] = aim.removeprefix("**In the picture.** ").replace("\n", " ")
        brief = (here.parent / city["id"] / "brief.md").read_text()
        city["corner"] = section(brief, "Around the corner").replace("\n", " ")
        city["sound"] = section(brief, "Audio").replace("\n", " ")
    return cities


def export():
    cities = records()
    for city in cities:
        base = here / "private" / city["id"]
        path = base.with_suffix(".png")
        if "first" in city:
            first = city["first"]
            first["image"] = painting(path, first["sha256"])
            version = city["review"].rsplit(".", 1)[1]
            path = base.with_name(f"{base.name}-v{version}.png")
        city["image"] = painting(path, city["sha256"])
    plaza = painting(here / "../../art/targets/founders-plaza-camera-v1.png")
    payload = json.dumps({"cities": cities, "plaza": plaza}, ensure_ascii=False)
    return (here / "cities.html").read_text().replace("/*PAINTINGS*/null", payload.replace("<", r"\u003c"))


if __name__ == "__main__":
    sys.stdout.write(export())

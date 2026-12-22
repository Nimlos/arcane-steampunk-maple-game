"""Write the standalone camera and traveller scale review to stdout."""
from base64 import b64encode
from hashlib import sha256
import json
from pathlib import Path
import re

HERE = Path(__file__).resolve().parent
ART = HERE.parents[1] / "art"
TARGETS = ART / "targets"
STRIPS = {
    "motion.png": ART / "studies/traveller-motion/motion.png",
    "traveller.png": ART / "studies/first-crossing-motion/traveller.png",
}


def embed(name, registry):
    if name.startswith("targets/"):
        path = ART / name
        data = path.read_bytes()
        if sha256(data).hexdigest() != registry.get(path.stem):
            raise ValueError(f"Unverified target {name}")
    else:
        data = STRIPS.get(name, HERE / name).read_bytes()
    return "data:image/png;base64," + b64encode(data).decode()


if __name__ == "__main__":
    page = (HERE / "preview.html").read_text()
    approved = json.loads((TARGETS / "approved.json").read_text())
    print(re.sub(r"@((?:targets/)?[a-z0-9-]+\.png)@",
                 lambda match: embed(match[1], approved), page))

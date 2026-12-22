"""Rebuild the mono game takes for the Traveller and both Dewclaw sizes."""
import argparse
from array import array
import math
from pathlib import Path
import sys
import wave

import contact
import defeat
import hurt
import scuttle
import shell
import swing


def render(folder):
    folder.mkdir(exist_ok=True, parents=True)
    groups = [(kind, sound) for kind in ("ordinary", "tough")
              for sound in (scuttle, hurt, defeat)]
    groups += [("", contact), ("", swing)]
    for kind, module in groups:
        key = (kind + "-" if kind else "") + module.__name__
        takes = set()
        for i in range(5):
            data = module.render(kind, i)
            if kind:
                data = shell.layer(data, kind, module.__name__, i)
            assert all(math.isfinite(x) for x in data)
            assert abs(max(map(abs, data)) - .75) < .001
            assert abs(data[0]) < .001 and abs(data[-1]) < .001
            samples = array("h", (round(x * 32767) for x in data))
            if sys.byteorder != "little":
                samples.byteswap()
            raw = samples.tobytes()
            takes.add(raw)
            with wave.open(str(folder / f"{key}-{i+1}.wav"), "wb") as file:
                file.setparams((1, 2, shell.RATE, 0, "NONE", ""))
                file.writeframes(raw)
        assert len(takes) == 5
        print(f"{key}: {len(takes)} takes")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path,
                        default=Path(__file__).resolve().parents[3] / "cmd/game/sounds/shell")
    render(parser.parse_args().out)

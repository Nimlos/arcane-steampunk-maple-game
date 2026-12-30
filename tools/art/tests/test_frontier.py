"""Cross-check all sets of field studies against the release clock used by the guide."""
import json
import struct
import unittest
import wave

from PIL import Image

import gallery
import monsters
from artkit.context import ArtContext
from tests.helpers import REPO


class FrontierTest(unittest.TestCase):
    def test_timing_and_art(self):
        for batch in ("frontier", "shore", "ridge", "orchard", "thaw", "strand", "foragers",
                      "basalt", "gale", "mist", "reef"):
            with self.subTest(batch=batch):
                self.check_batch(batch)

    def check_batch(self, batch):
        ctx = ArtContext.from_env(REPO)
        production = REPO / "docs/production"
        roster = json.loads((production / f"monster-library/{batch}/roster.json").read_text())
        forms = {r["id"]: r for r in monsters.monster_records.load(REPO)}
        outer = batch in ("basalt", "gale", "mist")
        reef = batch == "reef"
        shared = outer or reef or batch in ("orchard", "thaw", "strand")
        revisited = batch == "foragers"
        terrain = "current" if batch in ("orchard", "thaw", "strand", "foragers") else batch
        if outer:
            terrain = "outer"
        backdrop = REPO / f"docs/art/studies/{terrain}-routes/routes.png"
        scenes = monsters.clips_for(gallery.entry(ctx, "Studies", backdrop))
        if revisited:
            self.assertEqual(set(roster), {"dewclaw-ordinary", "dewclaw-tough", "leaf-tailed-dormouse"})
            for key, record in roster.items():
                self.assertIn(record["stage"], scenes)
                original = forms[key]
                for field in ("id", "contact", "appearances", "stats", "level"):
                    self.assertEqual(original[field], original["study"][field])
                self.assertNotEqual(original["source"], original["study"]["source"])
        else:
            self.assertEqual(len(roster), 5 if reef else 10)
        if reef:
            self.assertEqual(set(scenes), {r['stage'] for r in roster.values()})
            for key, record in roster.items():
                self.assertEqual(record['site'], 'N15')
                self.assertIn(forms[key]['rank'], ('Ordinary', 'Tough'))
                if record['effect'] == 'burst':
                    self.assertGreater(record['delay'], 0)
                if record['effect'] == 'wave':
                    self.assertLess(record['origin'], record['reach'])
                    self.assertGreater(record['delay'], 0)
                    self.assertGreater(record['height'], 0)
        if shared:
            self.assertEqual(sum('compare' in r for r in roster.values()), 2 if reef else 5)
            self.assertEqual(sum(r['kind'] == 'Machine' for r in roster.values()), 2 if reef else 3)
            for record in roster.values():
                self.assertIn(record['stage'], scenes)
                if record['effect'] in ('shot', 'jet'):
                    self.assertEqual(len(record['muzzle']), 2)
                    self.assertGreater(record['delay'], 0)
                    if outer or reef:
                        self.assertLess(record['muzzle'][0], record['reach'])
                if outer or reef:
                    self.assertLessEqual(record['delay'], 300)
                    self.assertIn(record['response'], {'Jump', 'Step back', 'Take cover',
                                                       'Slip behind', 'Climb high'})
        elif not revisited:
            self.assertEqual(roster.keys(), scenes.keys())
        timing = dict(idle=[150]*8, patrol=[100]*8, turn=[100]*6, pursuit=[50]*8,
                      hurt=[50]*5, defeat=[100]*8, attack=[100]*12)
        for key in roster:
            with self.subTest(form=key):
                row = forms[key]["study"] if revisited else forms[key]
                if 'compare' in roster[key]:
                    other = forms[roster[key]['compare']]
                    self.assertNotEqual(row['id'], other['id'])
                    self.assertEqual(row['speciesId'], other['speciesId'])
                    self.assertEqual(row['lift'], other['lift'])
                path = monsters.monster_records.strip_path(REPO / row["source"])
                strip = gallery.entry(ctx, "Studies", path)
                clips = monsters.clips_for(strip)
                w, h = strip["w"], strip["h"]
                self.assertEqual(set(clips), set(timing))
                self.assertEqual(row["anchor"][0], w//2)
                with Image.open(path) as image:
                    self.assertEqual(image.size, (110*w, h))
                    for action, ms in timing.items():
                        right, left = (clips[action][face] for face in ("right", "left"))
                        self.assertEqual(right["ms"], ms)
                        self.assertEqual(left["ms"], ms)
                        for a, b in zip(right["frames"], left["frames"]):
                            bounds = [image.crop((i*w, 0, (i+1)*w, h)).convert("RGBA").getbbox()
                                      for i in (a, b)]
                            # Some drawings pivot on the centre pixel, others on the cell seam.
                            if outer or reef:
                                for x, y, end, bottom in bounds:
                                    self.assertGreater(min(x, y, w-end, h-bottom), 0,
                                                       f"{key} {action} {a}/{b} touches edge")
                            x, y, end, bottom = bounds[0]
                            self.assertLessEqual(max(abs(i-j) for i, j in zip(
                                bounds[1], (w-end, y, w-x, bottom))), 1)
                self.assertEqual(row["sounds"]["attack"], f"docs/production/{key}/attack-1.wav")
                takes = []
                for i in (1, 2):
                    with wave.open(str(production / key / f"attack-{i}.wav")) as cue:
                        self.assertEqual(cue.getparams()[:4], (1, 2, 44100, 52920))
                        samples = struct.unpack("<52920h", cue.readframes(52920))
                        self.assertLess(max(map(abs, samples)), 14700)
                        self.assertEqual(samples[0], 0)
                        self.assertEqual(samples[-1], 0)
                        self.assertTrue(any(samples[:22050]))
                        self.assertTrue(any(samples[30870:35280]))
                        takes.append(samples)
                self.assertNotEqual(*takes)

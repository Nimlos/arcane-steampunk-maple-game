"""Check the first landmark pass against the ten approved Set 2 paintings."""
from collections import Counter
from io import BytesIO
import unittest

from PIL import Image

import hunts
import landmarks
import review


class LandmarkTest(unittest.TestCase):
    def test_inventory_and_native_placements(self):
        rows = landmarks.load(review.ROOT)
        self.assertEqual(len(rows), 10)
        totals = Counter()
        locations = {s['slug']: s for s in hunts.studies(review.ROOT)}
        for slug, row in rows.items():
            with self.subTest(slug=slug):
                totals.update(row['counts'])
                self.assertIn(row['view'], range(1, len(locations[slug]['stops']) + 1))
                self.assertEqual(row['painting'], (
                    review.ROOT / 'docs/production' / slug / 'concept-01.png').read_bytes())
                with Image.open(BytesIO(row['png'])) as image:
                    alpha = image.getchannel('A')
                    left, top, right, bottom = alpha.getbbox()
                    self.assertGreater(min(left, top, image.width-right, image.height-bottom), 0)
                    self.assertEqual(alpha.getextrema(), (0, 255))
                    for x, y in row['positions']:
                        self.assertTrue(x+left < 640 and x+right > 0)
                        self.assertTrue(y+top < 360 and y+bottom > 0)
        self.assertEqual(totals, dict(create=168, adapt=45, reuse=26))
        self.assertEqual(sum(len(r['positions']) for r in rows.values()), 11)

    def test_plan_requires_a_tracking_issue_and_holds_followup_work(self):
        for row in landmarks.load(review.ROOT).values():
            with self.subTest(slug=row['slug']):
                with self.assertRaises(ValueError):
                    landmarks.inventory(row, None)
                plan = landmarks.inventory(row, 1)
                counts = row['counts']
                self.assertEqual(Counter(a['mode'] for a in plan['assets']),
                                 Counter(create=1, reuse=counts['reuse'],
                                         hold=counts['create']-1+counts['adapt']))
                self.assertEqual(len({a['name'] for a in plan['assets']}), len(plan['assets']))
                self.assertEqual(plan['assets'][0]['name'], row['name'])
                self.assertEqual(plan['target'], row['target'])

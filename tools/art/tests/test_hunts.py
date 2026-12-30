"""Private environment studies must keep proposed trails separate from room exits."""
import unittest

import hunts
import review
import world
from tests.test_gallery_check import _chromium


class HuntStudyTest(unittest.TestCase):
    def test_briefs_and_pins(self):
        regions, places = world.atlas(review.ROOT)
        by_id = {p["id"]: p for p in places}
        for item in hunts.studies(review.ROOT):
            with self.subTest(slug=item["slug"]):
                place = by_id[item["id"]]
                self.assertEqual(world.stage(place), "Planned")
                self.assertEqual(place["study"]["batch"], item.get("batch", 1))
                text = hunts.brief(review.ROOT, item["slug"])
                self.assertIn(str(item["count"]), text["Art inventory"])
                self.assertIn(item["levels"], text["Experience"])
                self.assertIn(f'{len(item["stops"])*640:,}', text["Route"])
                if "point" in item:
                    x, y = item["point"]
                    outline = next(r["outline"] for r in regions if r["id"] == item["region"])
                    crossings = sum((ay > y) != (by > y) and
                                    x < ax+(y-ay)*(bx-ax)/(by-ay)
                                    for (ax, ay), (bx, by) in zip(outline, outline[1:]))
                    self.assertEqual(crossings % 2, 1)

    @unittest.skipUnless(_chromium(), "needs Chromium")
    def test_route_studies(self):
        from playwright.sync_api import sync_playwright

        actor = hunts.traveller(review.ROOT)
        with sync_playwright() as pw:
            browser = pw.chromium.launch()
            errors = []
            for item in hunts.studies(review.ROOT):
                with self.subTest(slug=item["slug"]):
                    tab = browser.new_page(offline=True, viewport=dict(width=360, height=800))
                    tab.on("pageerror", lambda e: errors.append(str(e)))
                    tab.set_content(hunts.page(review.ROOT, item, actor))
                    self.assertTrue(tab.evaluate("document.getElementById('scene').naturalWidth >= 640"))
                    self.assertTrue(tab.evaluate("document.body.scrollWidth <= innerWidth"))
                    result = tab.evaluate("""() => {
                        $('route').click(); $('tour').click();
                        const seen=new Set(),back=new Set();
                        for(let i=0;i<5000 && tour;i++){
                          tick();
                          if(player.ground)(tour===1?seen:back).add(player.y);
                        }
                        draw();
                        return [tour,player.x,Math.min(...seen),back.size,document.body.scrollWidth<=innerWidth];
                    }""")
                    self.assertEqual(result[0], 0)
                    self.assertLessEqual(result[1], 80)
                    self.assertEqual(result[2], min(y for _, _, y in item["ledges"]))
                    self.assertGreater(result[3], 0)
                    self.assertTrue(result[4])
                    tab.close()
            self.assertFalse(errors)
            browser.close()

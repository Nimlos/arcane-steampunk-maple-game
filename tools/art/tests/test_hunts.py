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

    @unittest.skipUnless(_chromium(), "needs Chromium")
    def test_waterline_matches_scene_and_walks_both_ways(self):
        from playwright.sync_api import sync_playwright
        import scene

        root = review.ROOT
        item = next(i for i in hunts.studies(root) if i["slug"] == "old-waterline")
        layout = scene.pack(root, root / "docs/art/scenes/old-waterline/scene.json")
        self.assertEqual(len(layout["images"]), 28)
        stages = [l for l in layout["scene"]["layers"] if l["id"].startswith("stage-")]
        self.assertEqual([[l["x"], l["x"]+144, l["y"]] for l in stages], item["ledges"])
        with sync_playwright() as pw:
            browser = pw.chromium.launch()
            errors = []
            screen = browser.new_page(offline=True)
            screen.set_content(scene.page(layout))
            screen.wait_for_selector("#png[href]", state="attached")
            tab = browser.new_page(offline=True, viewport=dict(width=360, height=800))
            tab.on("pageerror", lambda e: errors.append(str(e)))
            tab.set_content(hunts.page(root, item, hunts.traveller(root), playable=True))
            tab.wait_for_selector("#options")
            tab.evaluate("setPaused(true)")
            self.assertTrue(tab.evaluate("document.documentElement.scrollWidth <= innerWidth"))
            self.assertEqual(tab.get_attribute("#roster", "aria-pressed"), "false")
            for x in layout["scene"]["cameraStops"] + [330, 1100, 2020]:
                expected = screen.evaluate("""x=>{
                    const slider=document.querySelector('#camera');
                    slider.value=x; slider.dispatchEvent(new Event('input'));
                    return document.querySelector('#png').href;
                }""", x)
                actual = tab.evaluate("""x=>{
                    clock=0; place(x+320); draw();
                    return $('layout').toDataURL();
                }""", x)
                self.assertTrue(actual == expected, f"Walk and scene differ at X {x}")
            tab.locator("#stops button").nth(1).click()
            before = tab.evaluate("$('layout').toDataURL()")
            tab.click("#roster")
            self.assertTrue(tab.evaluate("$('layout').toDataURL()") != before)
            report = tab.evaluate("""()=>{
                const results=[];
                for(const dir of [1,-1])for(const climb of [true,false]){
                    place(dir===1?80:width-80);
                    pressed.add(dir===1?'right':'left');
                    const hits=new Set();
                    for(let n=0;n<1350;n++){
                        jump=climb&&player.ground&&ledges.some(([a,b,y])=>{
                            const dx=dir===1?a-player.x:player.x-b;
                            return y<player.y&&dx>=48&&dx<48+step;
                        });
                        tick();
                        if(player.y>floor||player.y<body.height_px)throw Error('Out of bounds');
                        ledges.forEach(([a,b,y],i)=>{
                            if(player.ground&&player.y===y&&player.x-half>=a&&player.x+half<=b)hits.add(i);
                        });
                    }
                    results.push([hits.size,player.y,dir===1?width-player.x:player.x]);
                }
                $('tour').click();
                const sections=new Set();
                for(let n=0;n<3000&&tour;n++){sections.add(tour+'-'+Math.floor(player.x/640));tick()}
                return [results,tour,sections.size,player.x];
            }""")
            self.assertEqual(report, [[[3, 256, 12], [0, 256, 12]]*2, 0, 10, 80])
            self.assertFalse(errors)
            browser.close()

    @unittest.skipUnless(_chromium(), "needs Chromium")
    def test_set_two_environment_walks(self):
        from playwright.sync_api import sync_playwright

        root = review.ROOT
        actor = hunts.traveller(root)
        items = [i for i in hunts.studies(root) if i.get("batch") == 2 and i["slug"] != "old-waterline"]
        self.assertEqual(len(items), 9)
        with sync_playwright() as pw:
            browser = pw.chromium.launch()
            errors = []
            for item in items:
                with self.subTest(slug=item["slug"]):
                    self.assertEqual(item["scene"], item["slug"])
                    self.assertEqual(item["walkthrough"], item["slug"]+"-walk")
                    tab = browser.new_page(offline=True, viewport=dict(width=360, height=800))
                    tab.on("pageerror", lambda e: errors.append(str(e)))
                    tab.set_content(hunts.page(root, item, actor, playable=True))
                    tab.wait_for_selector("#options")
                    self.assertTrue(tab.locator("#roster").is_hidden())
                    report = tab.evaluate("""()=>{
                        place(width-80);
                        clock=5500;
                        setPaused(true);
                        $('replay').click();
                        if(paused||clock!==0||camera!==(data.walk.focus-1)*640)throw Error('Replay failed');
                        $('tour').click();
                        setPaused(true);
                        const landed=new Set(),visited=new Set();
                        for(let i=0;i<5000&&tour;i++){
                            visited.add(tour+'-'+Math.floor(player.x/640));
                            tick();
                            if(player.y>floor||player.y<body.height_px)throw Error('Out of bounds');
                            if(player.ground)ledges.forEach(([a,b,y],j)=>{
                                if(player.y===y&&player.x-half>=a&&player.x+half<=b)landed.add(j);
                            });
                        }
                        const result=[tour,player.x<=80,landed.size,visited.size,
                                      document.documentElement.scrollWidth<=innerWidth,!!data.walk.candidate];
                        // Miss the jump off each platform in both directions. A lower
                        // shelf can catch the player before they reach the bank.
                        for(const [a,b,y] of ledges)for(const dir of [-1,1]){
                            place(dir>0?b-half:a+half);
                            if(player.y!==y)throw Error('Incorrect starting ledge');
                            pressed.add(dir>0?'right':'left');
                            for(let t=0;t<2000&&player.y<floor;t++)tick();
                            if(!player.ground||player.y!==floor)throw Error('Missed recovery');
                        }
                        return result;
                    }""")
                    self.assertEqual(report, [0, True, len(item["ledges"]), len(item["stops"])*2, True, False])
                    tab.close()
            self.assertFalse(errors)
            browser.close()

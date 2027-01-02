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

    def test_approved_paintings_and_footing(self):
        import json
        from export_hunts import check_shelves

        root = review.ROOT
        index = json.loads((root / "data/routes/hunts/index.json").read_text())
        routes = json.loads((root / "data/world/routes.json").read_text())
        rooms = {room["id"]: room for room in routes["rooms"]}
        for item in hunts.studies(root):
            if "scene" not in item or item.get("batch", 1) == 2:
                continue
            slug = item["slug"]
            with self.subTest(slug=slug):
                layout = json.loads((root / "docs/art/scenes" / slug / "scene.json").read_text())
                self.assertEqual(layout["target"], slug + "-v1")
                self.assertEqual((root / "docs/art/targets" / (slug + "-v1.png")).read_bytes(),
                                 (root / "docs/production" / slug / "concept-01.png").read_bytes())
                check_shelves(item, layout["layers"])
                if item.get("previewOnly"):
                    self.assertNotIn(slug, index)
                    self.assertNotIn(item["id"], rooms)
                    continue
                room = rooms[item["id"]]
                self.assertEqual(room["scene"], slug)
                self.assertEqual(index[slug], {k: room[k] for k in ("title", "code", "label", "region", "point")})
                route = json.loads((root / "data/routes/hunts" / (slug + ".json")).read_text())
                self.assertEqual(route["shelves"], item["ledges"])
                self.assertEqual(route["floor"], item["floor"])
                self.assertEqual(route["exits"], [])
                self.assertEqual(route["patrols"], [])

    def test_solid_banks_follow_the_terrain(self):
        import json

        # Each of these terrain tiles covers one screen. The offset is
        # measured from the top of its drawing to the walking surface.
        tiles = {"snow-line": ("crevasse-3", 14),
                 "cooled-flows": ("crust-4", 10),
                 "floating-stones": ("bluff-3", 6)}
        for slug, (tile, offset) in tiles.items():
            with self.subTest(slug=slug):
                item = next(i for i in hunts.studies(review.ROOT) if i["slug"] == slug)
                folder = review.ROOT / "docs/art/scenes" / slug
                room = json.loads((review.ROOT / "data/routes/hunts" / (slug+".json")).read_text())
                self.assertEqual(item["banks"], room["banks"])
                for filename in ("scene.json", "game.json"):
                    layers = json.loads((folder / filename).read_text())["layers"]
                    layer = next(l for l in layers if l["id"] == tile)
                    self.assertEqual(layer.get("parallax", 100), 100)
                    self.assertEqual(layer.get("scale", 100), 100)
                    x = layer["x"]
                    self.assertEqual(item["banks"], [[x, x+640, layer["y"]+offset]])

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
                        const seen=new Set(),back=new Set(),landed=new Set();
                        for(let i=0;i<5000 && tour;i++){
                          tick();
                          if(player.ground)(tour===1?seen:back).add(player.y);
                          if(player.ground&&tour===1)ledges.forEach(([a,b,y],j)=>{
                            if(player.y===y&&player.x-half>=a&&player.x+half<=b)landed.add(j);
                          });
                        }
                        draw();
                        return [tour,player.x,Math.min(...seen),back.size,document.body.scrollWidth<=innerWidth,landed.size];
                    }""")
                    self.assertEqual(result[0], 0)
                    self.assertLessEqual(result[1], 80)
                    self.assertEqual(result[2], min(y for _, _, y in item["ledges"]))
                    self.assertGreater(result[3], 0)
                    self.assertTrue(result[4])
                    if "scene" not in item:
                        self.assertEqual(result[5], len(item["ledges"]))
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
        self.assertIn("docs/art/studies/shipyard-shelves-gantry/gantry.png", layout["images"])
        stages = [l for l in layout["scene"]["layers"] if l["id"].startswith("stage-")]
        import export_hunts
        export_hunts.check_shelves(item, stages)
        self.assertEqual(item["ledges"][:3], [[1360,1504,208],[1536,1680,160],[1712,1856,208]])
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
                            return y<=player.y&&dx>=48&&dx<48+step;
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
            self.assertEqual(report, [[[len(item["ledges"]), 256, 12], [0, 256, 12]]*2, 0, 10, 80])
            self.assertFalse(errors)
            browser.close()

    @unittest.skipUnless(_chromium(), "needs Chromium")
    def test_commissioned_environment_walks(self):
        from playwright.sync_api import sync_playwright

        root = review.ROOT
        actor = hunts.traveller(root)
        items = [i for i in hunts.studies(root) if "scene" in i]
        timelines = {}
        for batch in range(1, 9):
            self.assertEqual(sum(i.get("batch", 1) == batch for i in items), 10)
        with sync_playwright() as pw:
            browser = pw.chromium.launch()
            errors = []
            for item in items:
                with self.subTest(slug=item["slug"]):
                    self.assertEqual(item["scene"], item["slug"])
                    self.assertEqual(item["walkthrough"], item["slug"]+"-walk")
                    tab = browser.new_page(offline=True, viewport=dict(width=360, height=800))
                    tab.on("pageerror", lambda e: errors.append(str(e)))
                    tab.set_content(hunts.page(root, item, actor, playable=True, timelines=timelines))
                    tab.wait_for_selector("#options")
                    has_study = item["slug"] == "old-waterline"
                    self.assertEqual(tab.locator("#roster").is_hidden(), not has_study)
                    self.assertIn(str(len(item["ledges"])), tab.inner_text("#ledges"))
                    for i in range(len(item["stops"])):
                        self.assertTrue(any(640*i <= (a+b)/2 < 640*(i+1) or a <= 640*i < b
                                            for a, b, _ in item["ledges"]), i)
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
                        // Sets 3 through 8 allow a 6 px margin on either side
                        // of the guided takeoff. Try the high route both ways.
                        if(data.batch>=3 && data.batch<=8){
                            for(const dir of [1,-1])for(const distance of [42,48,54]){
                                place(dir>0?80:width-80);
                                pressed.add(dir>0?'right':'left');
                                const hits=new Set();
                                for(let t=0;t<5000 && player.x>40 && player.x<width-40;t++){
                                    if(player.ground){
                                        for(const [i,[a,b,y]] of ledges.entries()){
                                            if(player.y===y && player.x-half>=a && player.x+half<=b)hits.add(i);
                                        }
                                        jump=climbs.some(([a,b,y])=>{
                                            const dx=dir>0?a-player.x:player.x-b;
                                            return y<=player.y && dx>=distance && dx<distance+step;
                                        });
                                    }
                                    tick();
                                }
                                if(hits.size!==ledges.length)throw Error(
                                    'Missed platform at takeoff distance '+distance+' direction '+dir);
                            }
                        }
                        // Miss the jump off each platform in both directions. A lower
                        // shelf can catch the player before they reach the bank.
                        for(const [a,b,y] of ledges)for(const dir of [-1,1]){
                            place(dir>0?b-half:a+half);
                            if(player.y!==y)throw Error('Incorrect starting ledge');
                            pressed.add(dir>0?'right':'left');
                            const recovered=()=>player.ground&&terrain.some(([l,r,h])=>
                              player.y===h&&player.x+half>l&&player.x-half<r);
                            for(let t=0;t<2000&&!recovered();t++)tick();
                            if(!recovered())throw Error('Missed recovery');
                        }
                        return result;
                    }""")
                    self.assertEqual(report, [0, True, len(item["ledges"]), len(item["stops"])*2, True, has_study])
                    tab.close()
            self.assertFalse(errors)
            browser.close()

import base64
import json
import unittest

from PIL import Image

import review
import review_server
import world
from tests.helpers import TempRepoCase
from tests.test_gallery_check import _chromium


class WorldTest(TempRepoCase):
    def test_project_locations_and_outlines(self):
        regions, places = world.atlas(review.ROOT)
        for r in regions:
            self.assertEqual(r["outline"][0], r["outline"][-1])
        for p in places:
            if "scene" in p:
                self.assertTrue((review.ROOT / "docs/art/scenes" / p["scene"] / "scene.json").is_file())
        with self.assertRaisesRegex(ValueError, "Open boundary"):
            world.outline("a", [{"regions": ["a"], "points": [[0, 0], [1, 1]]}])

    def test_settlement_gates(self):
        continent = self.tmp / "data/world/continent.json"
        continent.parent.mkdir(parents=True, exist_ok=True)
        continent.write_bytes((review.ROOT / "data/world/continent.json").read_bytes())
        registry = self.tmp / "docs/production/world-map/art.json"
        registry.parent.mkdir(parents=True, exist_ok=True)
        city = dict(id="city-n07", region="N07", title="Veyra", kind="City", scene="city-n07")
        for bad in [{}, [96, 448], {"east": True}, {"west": -1}, {"east": 96, "west": 96}]:
            with self.subTest(gates=bad):
                registry.write_text(json.dumps([dict(city, gates=bad)]))
                with self.assertRaisesRegex(ValueError, "Invalid settlement gates"):
                    world.atlas(self.tmp)

    def test_production_stages(self):
        place = {}
        for field, stage in [(None, "Planned"), ("concept", "Concept"),
                             ("frames", "In production"), ("tour", "Walkable"),
                             ("roster", "Populated"), ("room", "Playable")]:
            if field:
                place[field] = True
            self.assertEqual(world.stage(place), stage)
        self.assertEqual(world.stage({"production": True}), "In production")
        self.assertEqual(world.stage({"playtest": "world-game", "game": "world.html"}), "Playable")
        self.assertEqual(world.stage({"arrivalView": 3, "frames": True}), "In production")
        self.assertEqual(world.stage({"playtest": "world-game", "tour": "walk.html"}), "Walkable")
        self.assertEqual(world.stage({"walkthrough": "unpublished"}), "Planned")
        self.assertEqual(world.stage({"roster": ["candidate"]}), "Planned")

    def test_incomplete_road_stays_a_proposal(self):
        routes = [dict(a="town", b="city", kind="Land")]
        graph = dict(rooms=[dict(id="east", kind="Road"), dict(id="west", kind="Road")],
                     links=[["town", "east"], ["west", "city"]])
        world.mark_connections(routes, graph)
        self.assertNotIn("via", routes[0])
        self.assertNotIn("connected", routes[0])
        graph["links"].append(["city", "east"])
        world.mark_connections(routes, graph)
        self.assertEqual(routes[0]["via"], "Road")

    def check_networks(self, tab, graph):
        # A road or ferry is a room in the game and a single line in the atlas.
        from collections import defaultdict

        neighbours = defaultdict(set)
        for a, b in graph["links"]:
            neighbours[a].add(b)
            neighbours[b].add(a)
        opening = review.ROOT / "data/routes/caelbridge"
        for room in json.loads((opening / "route.json").read_text())["rooms"]:
            exits = json.loads((opening / (room + ".json")).read_text())["exits"]
            neighbours[room].update(e["to"] for e in exits)
        for r in graph["rooms"]:
            if r["kind"] in {"Road", "Ferry"}:
                a, b = neighbours.pop(r["id"])
                neighbours[a].remove(r["id"])
                neighbours[b].remove(r["id"])
                neighbours[a].add(b)
                neighbours[b].add(a)

        seen = set()
        for code in tab.evaluate("data.regions.map(r=>r.id)"):
            current = tab.evaluate("""code=>{
              document.querySelector('#region').value=code;
              mapView();
              const net=region(code).network, links={};
              const drawn=[...document.querySelectorAll('#regional .tracksMap g g path:last-child')];
              for(const id of Object.keys(net.grid)){
                if(atlas.has(id))links[id]=[];
              }
              net.links.forEach(({a,b},i)=>{
                if(drawn[i].classList.contains('proposal'))return;
                links[a].push(net.exits[b]||b);
                if(!net.exits[b])links[b].push(a);
              });
              return links;
            }""", code)
            for key, destinations in current.items():
                self.assertNotIn(key, seen)
                self.assertCountEqual(destinations, neighbours[key], f"{code} {key}")
                seen.add(key)
        self.assertEqual(seen, set(neighbours))

    @unittest.skipUnless(_chromium(), "needs Chromium")
    def test_planned_crossings_and_playable_exits(self):
        from playwright.sync_api import sync_playwright

        regions, places = world.atlas(review.ROOT)
        with sync_playwright() as pw:
            browser = pw.chromium.launch()
            import export_world
            routes_file = review.ROOT / "data/world/routes.json"
            graph = json.loads(routes_file.read_text())
            self.assertEqual(export_world.compile_routes(review.ROOT, browser), graph, "Run tools/art/export_world.py")
            study = world.study_network(review.ROOT, browser)
            routes = world.connect(review.ROOT, regions, places, study)
            world.mark_connections(routes, graph)
            self.assertEqual(sum(r["kind"] == "Land" for r in routes), 32)
            roads = [r for r in routes if "wilderness" in r]
            self.assertEqual(roads, [r for r in routes if r["kind"] == "Land"])
            self.assertEqual(len({r["key"] for r in roads}), 32)
            self.assertEqual([sum(column) for column in zip(*(r["wilderness"] for r in roads))],
                             [215, 53, 38, 14])
            self.assertEqual(sum(r["wilderness"][2] == 0 for r in roads), 13)
            self.assertEqual(sum(r["kind"] == "Ferry" for r in routes), 2)
            self.assertEqual(sum(r.get("via") == "Road" for r in routes), 31)
            self.assertEqual(sum(r.get("via") == "Ferry" for r in routes), 2)
            self.assertEqual(sum(p.get("room", False) for p in places), 8)
            self.assertEqual(sum(p.get("settlement", False) for p in places), 24)
            by_id = {p["id"]: p for p in places}
            for p in places:
                if p.get("room"):
                    record = review.ROOT / "data/routes/caelbridge" / (p["id"]+".json")
                    dest = {door["to"] for door in json.loads(record.read_text())["exits"]}
                    links = {e[end] for e in routes for end in ("a", "b")
                             if e["kind"] == "Exit" and p["id"] in (e["a"], e["b"])}
                    self.assertEqual(links - {p["id"]}, dest)
                if p["id"] == "fern-pools":
                    p["tour"] = "walk.html"
                if p["id"] in {"city-n03", "city-n07"}:
                    self.assertEqual(p["playtest"], "world-game")
                    p.update(game="world.html", viewer="layers.html", arrivalView=3,
                             frames=[dict(x=i*640, file="data:,") for i in range(5)])
                if p["id"] == "drying-canopy":
                    p.update(tour="canopy.html", viewer="layers.html", landmark={"view": 3},
                             frames=[dict(x=i*640, file="data:,") for i in range(len(p["study"]["stops"]))])
                p["stage"] = world.stage(p)
            self.assertEqual(by_id["reedbank"]["roster"], ["Dewclaw"] * 3)
            self.assertEqual(by_id["fern-pools"]["stage"], "Walkable")
            self.assertEqual(by_id["n08-h1"]["stage"], "Planned")
            world.trails.attach(review.ROOT, places, routes, graph)
            world.trails.regional_maps(review.ROOT, regions, places, routes)
            outlines = {r["id"]: r["outline"] for r in regions}
            hunts = {p["id"] for p in places if p["kind"] == "Hunting ground"}
            for key in hunts:
                p = by_id[key]
                self.assertTrue(export_world.inside(p["point"], outlines[p["region"]]), key)
            trips = [r for r in routes if "trails" in r]
            self.assertEqual(len(trips), 35)
            mapped = [stop for r in trips for stop in
                      {stop for path in r["trails"] for stop in path} if stop in hunts]
            self.assertCountEqual(mapped, hunts)
            self.assertEqual(sum(r.get("via") == "Ferry" for r in trips), 3)
            self.assertEqual(by_id["fern-pools"]["playtest"], "world-game")
            tab = browser.new_page(offline=True)
            tab.set_default_timeout(3000)
            errors = []
            tab.on("pageerror", lambda e: errors.append(str(e)))
            tab.set_content(world.page(dict(regions=regions, places=places, routes=routes,
                                             painted="data:,", pixel="data:,")))
            self.check_networks(tab, graph)
            tab.evaluate("location.hash='N07'")
            tab.wait_for_selector('#regional .waypoint[href="#city-n07"]')
            self.assertEqual(tab.locator('#regional .borderExit').count(), 7)
            self.assertEqual(tab.locator('#regional .empty[data-place^="H"]').count(), 5)
            self.assertEqual(tab.locator('#regional .proposal').count(), 9 if 'sky-anchor' in hunts else 10)
            # Follow the direct Veyra to Kite School road.
            road = tab.locator('#regional g:has(> .hit[data-trip="N07-08"]) > .road')
            road.scroll_into_view_if_needed()
            x, y = road.evaluate("""p=>{
                const mid=p.getPointAtLength(p.getTotalLength()/2).matrixTransform(p.getScreenCTM());
                return [mid.x,mid.y];
            }""")
            tab.mouse.click(x, y)
            tab.wait_for_selector('#itinerary .journey [data-place="floating-stones"]')
            tab.click("#wilderness")
            tab.wait_for_selector("#roads a")
            self.assertEqual(tab.locator("#roads a").count(), 32)
            self.assertIn("320 planned places", tab.inner_text("#count"))
            for width in (320, 390, 1280):
                tab.set_viewport_size(dict(width=width, height=1200))
                self.assertTrue(tab.evaluate("""() => [...document.querySelectorAll('path.pick')].every(p=>{
                    const mid=p.getPointAtLength(p.getTotalLength()/2).matrixTransform(p.getScreenCTM());
                    return document.elementFromPoint(mid.x,mid.y)===p;
                })"""), width)
            # Click the visible line at its midpoint, away from the endpoint pins.
            x, y = tab.locator('path.pick[data-trip="03-N03"]').evaluate("""p=>{
                const mid=p.getPointAtLength(p.getTotalLength()/2).matrixTransform(p.getScreenCTM());
                return [mid.x,mid.y];
            }""")
            tab.mouse.click(x, y)
            tab.wait_for_selector('#itinerary [data-stop="shipyard-shelves"]')
            self.assertEqual(tab.locator(".journey .waypoint").count(), 8)
            tab.click('.journey [data-place="D1"]')
            self.assertIn("Whale Stair", tab.inner_text(".journeyHint"))
            self.assertEqual(tab.locator(".tracksMap .lit").count(), 2)
            tab.click('button:text("Expand map")')
            self.assertFalse(tab.is_visible("#landPlan"))
            tab.click('button:text("Restore map")')
            tab.click('#itinerary a[href="#wilderness"]')
            tab.wait_for_selector("#itinerary", state="hidden")
            tab.select_option("#roadFilter", "plain")
            self.assertEqual(tab.locator("#roads a").count(), 13)
            tab.click('#roads a[href="#wilderness-03-n03"]')
            tab.wait_for_selector("path.selected")
            self.assertIn("6 places", tab.text_content("#allocation"))
            tab.select_option("#roadFilter", "all")
            tab.click('#roads a[href="#wilderness-09-10"]')
            tab.wait_for_selector('#allocation a[href="#N08"]')
            self.assertEqual(tab.locator("path.selected").count(), 2)
            self.assertEqual(tab.locator("#allocation .mix b").all_text_contents(), ["5", "2", "2", "1"])
            self.assertEqual(tab.locator(".endpoint").count(), 2)
            self.assertEqual(tab.locator("path.Ferry").count(), 0)
            self.assertEqual(tab.locator("#itinerary .branch").count(), 5)
            self.assertEqual(tab.locator("#itinerary .step.next").count(), 0)
            self.assertEqual(tab.locator("#itinerary .step.live").count(), 12)
            tab.click('#roads a[href="#wilderness-n02-02"]')
            tab.wait_for_selector('#itinerary [data-stop="reedbank"]')
            self.assertEqual(tab.locator("#itinerary .step.next").count(), 2)
            self.assertEqual(tab.locator(".journey .proposal").count(), 2)
            self.assertEqual(tab.locator('.journey [data-place="loom-reach"]').count(), 1)
            tab.focus('.journey [data-place="bobbin-bank"]')
            self.assertEqual(tab.locator(".tracksMap .lit").count(), 3)
            for width in (320, 740, 1280):
                tab.set_viewport_size(dict(width=width, height=1200))
                self.assertTrue(tab.evaluate("""()=>{
                  const pins=[...document.querySelectorAll('.waypoint')].map(p=>p.getBoundingClientRect());
                  return [...document.querySelectorAll('.tracksMap path:last-child')].every(line=>
                    [0,line.getTotalLength()].every(d=>{
                      const end=line.getPointAtLength(d).matrixTransform(line.getScreenCTM());
                      return pins.some(p=>Math.hypot(end.x-p.x-p.width/2,end.y-p.y-p.height/2)<1);
                    }));
                }"""), width)
            tab.click('.journey a[href="#orchard"]')
            tab.click('#info a[href="#wilderness-n02-02"]')
            tab.click('#sea a[href="#wilderness-n14-n15"]')
            tab.click('#itinerary a[href="#outer-reef"]')
            tab.wait_for_selector('.neighbors a[href="#basalt-dock"]')
            tab.click('#info a[href="#wilderness-n14-n15"]')
            tab.click("#woods")
            tab.click("#pinView")
            tab.wait_for_selector(".pin.local")
            self.assertEqual(tab.locator(".pin.local").count(), 12)
            self.assertEqual(tab.locator("path.Mist").count(), 4)
            self.assertEqual(tab.locator("path.Cliff").count(), 4)
            self.assertEqual(tab.locator("path.Optional").count(), 4)
            for width in (320, 390, 740, 1280, 1700):
                tab.set_viewport_size(dict(width=width, height=1200))
                tab.wait_for_function("document.querySelector('#regions').viewBox.baseVal.width === (innerWidth<=620?320:555)")
                self.assertTrue(tab.evaluate("""() => [...document.querySelectorAll('.pin')].every(a=>{
                  const b=a.getBoundingClientRect();
                  return document.elementFromPoint(b.x+b.width/2,b.y+b.height/2)?.closest('a')===a;
                })"""), width)
                self.assertTrue(tab.evaluate("document.body.scrollWidth <= innerWidth"))
            tab.click("#routes")
            self.assertFalse(tab.is_visible("#lines"))
            tab.click('[data-stage="Walkable"]')
            self.assertEqual(tab.locator(".card").count(), 1)
            tab.click('.pin[href="#fern-pools"]')
            tab.wait_for_selector("#stage")
            self.assertEqual(tab.inner_text("#stage"), "Walkable")
            self.assertEqual(set(tab.locator(".neighbors a").evaluate_all("aa=>aa.map(a=>a.hash)")),
                             {"#n08-d2", "#town-10", "#n08-f1"})
            tab.click('a[href="#n08-d2"]:visible')
            tab.wait_for_selector("#stage:text('Planned')")
            self.assertFalse(tab.is_visible(".pair"))
            self.assertIn("N08/B/D2", tab.input_value("#brief"))
            tab.click("#parent")
            tab.click("#delta")
            tab.click("#routes")
            tab.wait_for_selector('path.Trail')
            self.assertEqual(tab.locator('path.Trail').count(), 8)
            self.assertEqual(by_id['paper-fleet']['study']['to'], ['town-02'])
            self.assertEqual(by_id['quiet-sluice']['study']['to'], ['sluice'])
            tab.click('.pin[href="#bobbin-bank"]')
            tab.wait_for_selector('#proposal')
            self.assertEqual(set(tab.locator(".neighbors a").evaluate_all("aa=>aa.map(a=>a.hash)")),
                             {"#landing", "#kite-weir", "#lantern-fen"})
            tab.click("#allStudies")
            tab.wait_for_selector('#batches [aria-current][href="#hunts-1"]')
            for batch in (7, 6, 3, 4, 5, 1, 2):
                tab.click(f'#batches [href="#hunts-{batch}"]')
                tab.wait_for_selector(f'#batches [aria-current][href="#hunts-{batch}"]')
                expected = {p["id"] for p in places if p.get("study", {}).get("batch") == batch}
                self.assertEqual(len(expected), 10)
                self.assertEqual(set(tab.locator("#plates .card").evaluate_all(
                    "cards=>cards.map(a=>a.hash.slice(1))")), expected)
                if batch == 6:
                    tab.click('#plates a[href="#last-keel"]')
                    tab.wait_for_selector('#proposal summary')
                    self.assertFalse(tab.locator('#proposal details').evaluate('el=>el.open'))
                    tab.click('#proposal summary')
                    self.assertIn(by_id["last-keel"]["study"]["artReview"], tab.inner_text('#proposal'))
                    tab.click('#allStudies')
                if batch == 3:
                    tab.click('#plates a[href="#quiet-sluice"]')
                    tab.wait_for_selector('#setNav:visible')
                    self.assertIn('For review', tab.inner_text('#proposal'))
                    tab.click('#setNav a:last-child')
                    tab.wait_for_selector('#name:text("Salt Mirror")')
                    tab.click('#allStudies')
            self.assertIn("1 walkable", tab.inner_text("#subtitle"))
            tab.click('#plates a[href="#drying-canopy"]')
            tab.wait_for_selector('#camera a.button')
            self.assertIn("Pilots’ mirror 3 / 5", tab.inner_text("#camera"))
            tab.click('#camera [aria-label="Previous view"]')
            self.assertIn("Root shelf 2 / 5", tab.inner_text("#camera"))
            tab.click("#allStudies")
            tab.click('#batches [href="#hunts"]')
            tab.wait_for_selector('#batches [aria-current][href="#hunts"]')
            self.assertEqual(tab.locator("#plates .card").count(), sum("study" in p for p in places))
            tab.click('#plates a[href="#kite-weir"]')
            tab.wait_for_selector("#name:text('Kite Weir')")
            tab.click("#parent")
            tab.click('.card[href="#reedbank"]')
            tab.wait_for_selector("#stage:text('Playable')")
            self.assertIn("3 × Dewclaw", tab.inner_text("#info"))
            # Settlements share the hunt download but have no hunt study.
            tab.evaluate("location.hash = 'city-n03'")
            tab.wait_for_selector("#name:text('Keelward')")
            self.assertEqual(tab.inner_text("#stage"), "Playable")
            self.assertIn("choose Keelward", tab.inner_text("#info"))
            self.assertIn("In-game roads", tab.text_content("#info"))
            self.assertIn("In-game exits", tab.text_content("#info"))
            self.assertNotIn("Proposed · Land", tab.text_content("#info"))
            self.assertEqual(set(tab.locator(".neighbors a").evaluate_all("aa=>aa.map(a=>a.hash)")),
                             {"#town-03", "#caelbridge", "#town-09", "#shipyard-shelves"})
            self.assertIn("View 3 / 5", tab.inner_text("#camera"))
            self.assertTrue(tab.get_attribute("#camera a.button", "href").endswith("world.html"))
            tab.evaluate("location.hash = 'city-n07'")
            tab.wait_for_selector("#name:text('Veyra')")
            self.assertEqual(tab.inner_text("#stage"), "Playable")
            self.assertIn("choose Veyra", tab.inner_text("#info"))
            self.assertEqual(set(tab.locator(".neighbors a").evaluate_all("aa=>aa.map(a=>a.hash)")),
                             {"#town-05", "#town-08", "#town-09", "#town-10", "#town-11", "#town-12",
                              "#floating-stones", "#fall-curtain"})
            self.assertIn("View 3 / 5", tab.inner_text("#camera"))
            room = next(r for r in graph["rooms"] if r["id"] == "city-n07")
            self.assertEqual(room["gates"], by_id["city-n07"]["gates"])
            self.assertFalse(errors, errors)
            browser.close()

    def test_private_concept(self):
        place = {"review": "grove"}
        world.add_review(place, [], self.tmp, None)
        self.assertNotIn("preview", place)
        bad = dict(slug="grove", file="../reviews.json", cover="a"*64 + ".png")
        with self.assertRaisesRegex(ValueError, "Invalid review"):
            world.add_review(place, [bad], self.tmp, None)

    def test_walkthrough_is_optional_and_local(self):
        place = {"walkthrough": "trail"}
        world.add_walkthrough(place, [], self.tmp)
        self.assertNotIn("tour", place)
        with self.assertRaisesRegex(ValueError, "Invalid walkthrough"):
            world.add_walkthrough(place, [dict(slug="trail", file="../index.html")], self.tmp)

    @unittest.skipUnless(_chromium(), "needs Chromium")
    def test_world_export_and_desk(self):
        from playwright.sync_api import sync_playwright

        def write(path, data):
            file = self.tmp / path
            file.parent.mkdir(parents=True, exist_ok=True)
            file.write_text(json.dumps(data))

        def png(path, colour):
            file = self.tmp / path
            file.parent.mkdir(parents=True, exist_ok=True)
            Image.new("RGB", (4, 4), colour).save(file)
            return file.read_bytes()

        site = self.tmp / "public"
        cover = png("docs/production/world-map/continent-01.png", "blue")
        concept = png("docs/art/studies/map-continent/continent.png", "red")
        path = "docs/art/scenes/test/box.png"
        png(path, "green")
        write("data/world/continent.json", dict(
            regions=[dict(id="N01", label="Wood", anchor=[200, 200], sites=[], detail="Forest")],
            edges=[dict(regions=["N01"], points=[[0, 0], [500, 0], [500, 500], [0, 0]])]))
        write("docs/production/world-map/art.json", [
            dict(id="grove", title="Grove", region="N01", kind="Hunt", review="grove"),
            dict(id="hut", title="Hut", region="N01", kind="Town", scene="test", walkthrough="hut-tour", playtest="hut-game")])
        write("docs/art/scenes/test/scene.json", dict(
            version=1, title="Hut", width=4, height=4, cameraStops=[0, 2],
            layers=[dict(id="box", image=path, x=0, y=0)]))

        def publish(slug, data, files):
            row, blobs = review.prepare(slug, slug, "Studio", "Inspect", "Art", None,
                                        "a"*40, data, ".html", cover)
            blobs.update(files)
            return review.publish(site, [(row, blobs)])[0]

        publish("grove", b'<img id="scene" src="data:image/png;base64,' +
                base64.b64encode(concept) + b'">', {})
        publish("world-art", b"<html>Old map</html>", {})
        tour = publish("hut-tour", b"<html>Walk</html>", {})
        game = publish("hut-game", b"<html>Play</html>", {})
        html, _, files = world.build(self.tmp, site)
        latest = publish("world-art", html, files)
        desk = "https://studio.test/"
        with sync_playwright() as pw:
            browser = pw.chromium.launch()
            tab = browser.new_page(viewport={"width": 390, "height": 844})
            tab.set_default_timeout(4000)
            tab.route("**/*", lambda route: route.fulfill(
                path=review_server.resource(site, route.request.url.split(".test")[1])))
            tab.goto(desk + "#world/grove")
            tab.wait_for_url(desk + "files/" + latest["file"] + "#grove")
            self.assertEqual(tab.get_attribute("#concept img", "src"), review.digest(concept)+".png")
            self.assertEqual(tab.inner_text("#status"), "Pending")
            tab.click('#detail a[href="#"]')
            tab.click("#pixel")
            tab.click(".pin")
            tab.wait_for_selector("#description")
            tab.fill("#search", "hut")
            self.assertEqual(tab.locator(".card").count(), 1)
            tab.click('.card[href="#hut"]')
            self.assertEqual(tab.get_attribute("#camera a:text('Walk the route')", "href"), tour["file"])
            self.assertEqual(tab.get_attribute("#camera a.button", "href"), game["file"])
            before = tab.get_attribute("#frame img", "src")
            tab.click('[aria-label="Next view"]')
            self.assertNotEqual(before, tab.get_attribute("#frame img", "src"))
            self.assertTrue(tab.evaluate("document.body.scrollWidth <= innerWidth"))
            # A town with an authored room should open on the view nearest
            # the Traveller's spawn, even if a street extends to its left.
            write("data/world/hut.room.json", dict(spawn=[4, 3]))
            town = dict(id="hut", settlement=True, scene="test")
            world.add_scene(self.tmp, browser, town, lambda data, *args: review.digest(data))
            self.assertEqual(town["arrivalView"], 2)
            self.assertEqual(town["thumbnail"], town["frames"][1]["file"])
            browser.close()

"""Exercise both directions of the standalone H3 preview in offline Chromium."""
from pathlib import Path
import sys
from playwright.sync_api import sync_playwright


def check(file):
    with sync_playwright() as pw:
        browser = pw.chromium.launch()
        tab = browser.new_page(offline=True, reduced_motion="reduce")
        errors = []
        tab.on("pageerror", lambda error: errors.append(str(error)))
        tab.goto(file.resolve().as_uri())
        tab.wait_for_selector("#stops button")
        report = tab.evaluate("""() => {
          const runs=[];
          for(const direction of [1,-1])for(const climb of [true,false]){
            place(direction===1?data.start:width-80);
            const visited=new Set(), sections=new Set();
            let peak=0;
            for(let step=0;step<1600;step++){
              const leap=climb&&data.branches.some(([a,b,y])=>{
                const dx=direction===1?a-player.x:player.x-b;
                return y<player.y&&dx>=48&&dx<51;
              });
              move(direction,leap);
              sections.add(Math.floor(player.x/640));
              peak=Math.max(peak,floor-player.y);
              if(player.y>floor||player.y<body.height_px)throw Error('Out of view');
              if(player.ground)for(const [i,[a,b,y]] of data.branches.entries()){
                if(player.y===y&&player.x-half>=a&&player.x+half<=b)visited.add(i);
              }
            }
            runs.push([direction,climb,sections.size,visited.size,peak,player.x]);
          }
          return runs;
        }""")
        for direction, climb, sections, visited, peak, end in report:
            assert sections == 6 and visited == (8 if climb else 0), report
            assert (end > 3800 if direction == 1 else end < 40), report
            print("Direction", direction, "branches", visited, "peak", peak, "end", end)
        tab.click("#tour")
        tab.evaluate("""() => {
          pause(true);
          const landings=new Set();
          for(let n=0;n<1600&&touring;n++){
            tick();
            if(player.ground&&player.y<floor)landings.add(player.y);
          }
          if(touring||player.x<3700||landings.size!==3)throw Error('Incomplete tour');
        }""")
        for i in range(6):
            tab.locator("#stops button").nth(i).click()
            assert tab.evaluate("camera") == 640*i
        tab.click("#guide")
        assert tab.get_attribute("#guide", "aria-pressed") == "true"
        tab.set_viewport_size({"width": 375, "height": 812})
        assert tab.evaluate("document.body.scrollWidth <= innerWidth")
        assert not errors, errors
        browser.close()


if __name__ == "__main__":
    check(Path(sys.argv[1]))

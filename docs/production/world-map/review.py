"""Make a self-contained review of an atlas study."""
import argparse
import base64
from pathlib import Path
import re
import sys

folder = Path(__file__).parent


def illustrated(page, scripts=(), images=()):
    template = (folder / page).read_text()
    for script in scripts:
        tag = f'<script src="{script}"></script>'
        source = (folder / script).read_text()
        if template.count(tag) != 1 or "</script" in source.lower():
            raise ValueError(f"Expected one safe script for {script}")
        template = template.replace(tag, f"<script>\n{source}</script>")
    for image in ("continent-01.png", *images):
        tag = f'src="{image}"'
        if template.count(tag) != 1:
            raise ValueError(f"Expected one reference to {image}")
        data = base64.b64encode((folder / image).read_bytes()).decode("ascii")
        template = template.replace(tag, f'src="data:image/png;base64,{data}"')
    return template


def sites():
    return illustrated(
        "caelbridge-sites.html",
        ("caelbridge-sites.js",),
        (
            "caelbridge-shores-01.png",
            "../../art/targets/caelbridge-panorama-v1.png",
            "../../art/targets/glasswater-landing-v2.png",
        ),
    )


def review():
    from markdown_it import MarkdownIt

    template = (folder / "compare.html").read_text()
    report = (folder / "research.md").read_text()
    # Local references are useful in Git. The review site serves only the export.
    report = re.sub(r"\[([^\]]+)\]\((?!https://)[^)]+\)", r"\1", report)
    report = report.replace(" in the interactive atlas.", " above.")
    article = MarkdownIt("commonmark", {"html": False}).enable("table").render(report)
    article = article.replace("<table>", '<div class="scroll"><table>')
    article = article.replace("</table>", "</table></div>")
    article = article.replace("<h2>", '<a href="#top">Back to the maps ↑</a><h2>')
    return template.replace('href="research.md"', 'href="#research"').replace(
        "<!-- Research is embedded here for the private site. -->",
        '<article id="research">' + article + '<a href="#top">Back to the maps ↑</a></article>',
    )


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--settlements", action="store_true", help="explore towns and job family homes")
    mode.add_argument("--levels", action="store_true", help="compare proposed hunting ranges")
    mode.add_argument("--journeys", action="store_true", help="compare routes between all 24 settlements")
    mode.add_argument("--forest", action="store_true", help="compare waterfall forest densities")
    mode.add_argument("--towns", action="store_true", help="explore towns and cities together")
    mode.add_argument("--cities", action="store_true", help="compare major city placements")
    mode.add_argument("--sites", action="store_true", help="compare Caelbridge sites")
    mode.add_argument("--regions", action="store_true", help="export the regional field guide")
    mode.add_argument("--continent", action="store_true", help="export the terrain drawing")
    args = parser.parse_args()
    network = ("caelbridge-sites.js", "city-sites.js", "town-sites.js", "journeys.js")
    if args.settlements:
        sys.stdout.write(illustrated("settlements.html", ("regions.js", *network, "levels.js")))
    elif args.levels:
        sys.stdout.write(illustrated("levels.html", ("regions.js", *network, "levels.js")))
    elif args.journeys:
        sys.stdout.write(illustrated("journeys.html", network))
    elif args.forest:
        sys.stdout.write(illustrated("forest.html", ("regions.js", "town-sites.js", "forest.js")))
    elif args.towns or args.cities:
        sys.stdout.write(illustrated(
            "town-sites.html" if args.towns else "city-sites.html",
            ("regions.js", "caelbridge-sites.js", "city-sites.js", "town-sites.js"),
        ))
    elif args.sites:
        sys.stdout.write(sites())
    elif args.regions:
        sys.stdout.write(illustrated(
            "regions.html",
            ("regions.js", "caelbridge-sites.js"),
            ("caelbridge-shores-01.png",),
        ))
    elif args.continent:
        sys.stdout.write(illustrated("continent.html"))
    else:
        sys.stdout.write(review())

"""Make a self-contained review of an atlas study."""
import argparse
import base64
from pathlib import Path
import re
import sys

folder = Path(__file__).parent


def continent(*, regions=False):
    template = (folder / ("regions.html" if regions else "continent.html")).read_text()
    if regions:
        tag = '<script src="regions.js"></script>'
        script = (folder / "regions.js").read_text()
        if template.count(tag) != 1 or "</script" in script.lower():
            raise ValueError("Expected one safe region data script")
        template = template.replace(tag, f"<script>\n{script}</script>")
    image = folder / "continent-01.png"
    source = f'src="{image.name}"'
    if template.count(source) != 1:
        raise ValueError(f"Expected one reference to {image.name}")
    data = base64.b64encode(image.read_bytes()).decode("ascii")
    return template.replace(source, f'src="data:image/png;base64,{data}"')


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
    mode.add_argument("--regions", action="store_true", help="export the regional field guide")
    mode.add_argument("--continent", action="store_true", help="export the terrain drawing")
    args = parser.parse_args()
    if args.continent or args.regions:
        sys.stdout.write(continent(regions=args.regions))
    else:
        sys.stdout.write(review())

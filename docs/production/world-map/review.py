"""Render the studio comparison as a standalone page with its research appendix."""
from pathlib import Path
import re
import sys

from markdown_it import MarkdownIt


def review():
    folder = Path(__file__).parent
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
    sys.stdout.write(review())

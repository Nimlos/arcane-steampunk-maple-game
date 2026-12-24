"""Count public travel examples for the city placement study, offline.

The letters identify areas in two published lists. No game maps or game
files are required. The lists are separate and have different coverage.
"""
from collections import Counter
from itertools import combinations, permutations


# MS-Classic, https://ms-classic.com/tools/world-map
# Victoria Island walking component, Classic World v1.0.0. One letter for
# each town area, in page order. Check that the area summaries agree.
WALKS = {"L": "H", "H": "LKES", "E": "PH", "P": "EKS", "K": "HPS", "S": "KHP"}

# Nexon, https://support-maplestory.nexon.com/hc/en-us/articles/204741705-What-s-the-best-way-to-travel-in-Maple-World
# First four departure lists only. V Victoria, E Edelstein, R Ereve, O Orbis,
# D Ludibrium, L Leafre, M Mu Lung, A Ariant. Count each pair once.
RIDES = {"V": "ORE", "E": "VO", "R": "VO", "O": "VDLMARE"}


def links(rows):
    return {tuple(sorted((a, b))) for a, ends in rows.items() for b in ends}


def walking_counts():
    """Enumerate all short and long itineraries on the six-area summary."""
    if any(a not in WALKS[b] for a, row in WALKS.items() for b in row):
        raise ValueError("Check the two directions of each area connection")
    by_length = Counter()
    choices = Counter()
    near_shortest = 0
    for start, end in combinations(WALKS, 2):
        others = sorted(WALKS.keys() - {start, end})
        lengths = []
        for count in range(len(others) + 1):
            for via in permutations(others, count):
                trip = (start, *via, end)
                if all(b in WALKS[a] for a, b in zip(trip, trip[1:])):
                    lengths.append(count + 1)
        if not lengths:
            raise ValueError(f"No journey between {start} and {end}")
        by_length.update(lengths)
        choices[len(lengths)] += 1
        # The shortest journey itself counts once. Tied alternatives count too.
        if len(lengths) > 1 and lengths[1] <= lengths[0] + 1:
            near_shortest += 1
    return by_length, choices, near_shortest


if __name__ == "__main__":
    lengths, choices, short = walking_counts()
    print(f"{len(WALKS)} town areas, {len(links(WALKS))} walking links")
    print(f"{lengths.total()} itineraries by length", dict(sorted(lengths.items())))
    print(f"{choices.total()} pairs by itinerary count", dict(sorted(choices.items())))
    print(f"{short} pairs with an alternative within one extra link")
    rides = links(RIDES)
    print(f"{len(rides)} station pairs among {len(set().union(*rides))} destinations")
    for stops in (12, 18, 24, 30):
        count = stops * len(links(WALKS)) // len(WALKS)
        print(f"{stops} settlements, {count} links, {count - (stops - 1)} above minimum")

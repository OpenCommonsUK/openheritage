"""The trees of the woods in woods.geojson, for where the survey of tree heights is missing or misses them.

Only each wood's edge is known, and what grows there. Where each tree stands is a guess.
"""

import zlib

import numpy as np
from shapely import contains_xy, transform
from shapely.geometry import LineString, shape

from .grids import burn, cells

WIDE = {"motorway": 12, "trunk": 5, "primary": 5, "secondary": 5, "tertiary": 4}  # metres from the middle of a road to the trees
ROAD, RAILWAY, RIVER = 2.5, 4.5, 6
LOW = 2.2  # metres. An estimate of tree heights is seldom quite 0 where there are none


def places(wood, grid):
    """Where a wood's trees stand, the same every time: x, y, which of its `plants` each is, and how large beside the others."""
    tags, edge = wood["properties"], transform(shape(wood["geometry"]), grid.to_grid)
    random = np.random.default_rng(zlib.crc32(wood["id"].encode()))
    gap = tags["spacing"]
    west, south, east, north = edge.bounds
    x, y = np.meshgrid(np.arange(west, east + gap, gap), np.arange(south, north + gap, gap))
    x[1::2] += gap / 2
    x, y = (each.ravel() + random.uniform(-0.38, 0.38, each.size) * gap for each in (x, y))
    share = np.array([line.get("share", 1) for line in tags["plants"]], float)
    which = random.choice(len(share), x.size, p=share / share.sum())
    size = random.uniform(0.75, 1.2, x.size)
    inside = contains_xy(edge, x, y)
    return x[inside], y[inside], which[inside], size[inside]


def planted(job, osm, closed, canopy, crowns=None):
    """Every tree to add: kind, x, y, height and spread. None is on `closed` ground, a road or a railway, or in a mapped tree.

    `crowns` is where the trees that the survey found are drawn. A wood that `fills_gaps` gets trees between them, wherever the
    survey measured leaves, and as high as it measured.
    """
    found = []
    closed = closed | (burn(_ways(osm), job.extent, 1) > 0)
    plants = job.place.library.plants
    for wood in job.place.woods:
        lines, fills = wood["properties"]["plants"], wood["properties"].get("fills_gaps", False)
        taken = closed | (crowns | (canopy <= LOW) if fills else canopy > LOW)
        for x, y, which, size in zip(*places(wood, job.grid)):
            row, column = cells([(x, y)], job.extent, 1)
            row, column = row[0], column[0]
            if not (0 <= row < closed.shape[0] and 0 <= column < closed.shape[1]) or taken[row, column]:
                continue
            line = lines[which]
            height = canopy[row, column] / size if fills else line.get("height") or plants[line["plant"]]["height"]
            spread = min(height * 0.32, wood["properties"]["spacing"] * 0.75)
            found.append((line["plant"], x, y, height * size, max(spread * size, 0.5)))
    return found


def _ways(osm):
    for way in osm.ways:
        tags = osm.tags[way]
        kind = tags.get("highway")
        other = RAILWAY if "railway" in tags else RIVER if tags.get("waterway") == "river" else 0
        reach = WIDE.get(kind, ROAD) if kind else other
        line = osm.line(way) if reach else []
        if len(line) > 1:
            yield LineString(line).buffer(reach)

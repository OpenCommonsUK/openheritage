"""The OpenStreetMap data around a place, by the ids used in the rest of the repository, such as `w135475998`."""

import json
import math
import re
from functools import cache
from itertools import combinations

import numpy as np
from shapely.geometry import LineString, Polygon
from shapely.geometry import box as rectangle
from shapely.ops import linemerge, polygonize, unary_union


class Osm:
    """`nodes`, `ways` and `relations` hold the elements, and `tags` the tags of all three."""

    def __init__(self, path, grid):
        self.grid = grid
        elements = json.loads(path.read_text(encoding="utf-8"))["elements"]
        kind = {"node": "n", "way": "w", "relation": "r"}
        by_id = {f"{kind[e['type']]}{e['id']}": e for e in elements}
        self.tags = {name: e.get("tags", {}) for name, e in by_id.items()}
        self.nodes = {name: (e["lon"], e["lat"]) for name, e in by_id.items() if name[0] == "n"}
        self.members = {
            name: [(f"{kind[m['type']]}{m['ref']}", m["role"]) for m in e["members"]]
            for name, e in by_id.items()
            if name[0] == "r"
        }
        self._ways = {name: [f"n{n}" for n in e["nodes"]] for name, e in by_id.items() if name[0] == "w"}
        # Ways that run off the edge of the download lack some of their points, so they can't be drawn.
        self.ways = {name: nodes for name, nodes in self._ways.items() if len(nodes) > 1 and all(n in self.nodes for n in nodes)}
        self.line = cache(self._line)
        self.area = cache(self._area)

    def lonlat(self, way):
        return [self.nodes[n] for n in self.ways[way]]

    def point(self, node):
        return self.grid.to_grid(self.nodes[node])

    def _line(self, way):
        """A way as eastings and northings."""
        return self.grid.to_grid(self.lonlat(way))

    def closed(self, way):
        return way in self.ways and len(self.ways[way]) > 3 and self.ways[way][0] == self.ways[way][-1]

    def _area(self, name):
        """A closed way or a multipolygon as a shape."""
        if name[0] == "w":
            shape = Polygon(self.line(name)) if self.closed(name) else Polygon()
            return shape if shape.is_valid else shape.buffer(0)
        rings = {True: [], False: []}
        for member, role in self.members[name]:
            if member in self.ways:
                rings[role == "inner"].append(LineString(self.line(member)))
        if any(member not in self.ways for member, role in self.members[name] if role != "inner"):
            rings[False] += joins(rings[False])
        outside, holes = (
            unary_union(list(polygonize(unary_union(lines)))) if lines else Polygon() for lines in (rings[False], rings[True])
        )
        return outside.difference(holes)

    def shape(self, name):
        """An area where the element is one, otherwise its line."""
        if name[0] == "r" or (self.closed(name) and "highway" not in self.tags[name] and "barrier" not in self.tags[name]):
            return self.area(name)
        return LineString(self.line(name))

    def buildings(self):
        """Every building outline, by id."""
        found = {name: self.area(name) for name in self.ways if "building" in self.tags[name]}
        for name in self.members:
            if "building" in self.tags[name]:
                found[name] = self.area(name)
        return {name: shape for name, shape in found.items() if not shape.is_empty}

    def parts(self):
        """Every part of a building that is drawn by itself, by id."""
        found = {name: self.area(name) for name in (*self.ways, *self.members) if "building:part" in self.tags[name]}
        return {name: shape for name, shape in found.items() if "building" not in self.tags[name] and not shape.is_empty}

    def retaining_walls(self):
        """The lines of the walls that hold up a bank, apart from those in a tunnel or a cutting under the ground."""
        walls = [w for w in self.ways if self.tags[w].get("barrier") == "retaining_wall" and "layer" not in self.tags[w]]
        return [LineString(self.line(w)) for w in walls]

    def passages(self):
        """The lines of the ways that go through a building at the level of the ground."""
        kinds = ("building_passage", "yes")
        ways = [way for way in self.ways if "highway" in self.tags[way] and self.tags[way].get("tunnel") in kinds]
        ways = [way for way in ways if "layer" not in self.tags[way]]
        return [LineString(self.line(way)) for way in ways]

    def drawn_water(self, settings, box, quays=None):
        """The lakes and rivers that a place's settings name, each cut off at the edge of the box.

        Only those between quays if `quays` is True, and only the others if it is False.
        """
        names = [name for name in _named(settings) if quays in (None, between_quays(self.tags[name["osm"]]))]
        return [shape for shape, _ in self.water_levels({"water": names}, box)]

    def water_levels(self, settings, box):
        """The same shapes, each with its height where the settings give one. A river that is only mapped as a line comes with
        its width. Where a line runs over other water, that is what is drawn, because water can be seen through."""
        names = _named(settings)
        found = [(self._under_piers(self.area(name["osm"])), name.get("level")) for name in names if "width" not in name]
        for name in names:
            if "width" in name:
                line = LineString(self.line(name["osm"])).buffer(name["width"] / 2)
                found.append((line.difference(unary_union([shape for shape, _ in found])), name.get("level")))
        found = [(shape.intersection(rectangle(*box)), level) for shape, level in found]
        return [(shape, level) for shape, level in found if not shape.is_empty]

    def _under_piers(self, shape):
        """A lake with the water under its piers too, because some mappers take the shore round the outside of a pier."""
        piers = [self.line(name) for name in self.ways if self.tags[name].get("man_made") == "pier" and not self.closed(name)]
        piers = [LineString(line).buffer(2.5, cap_style="flat") for line in piers]
        near = [pier for pier in piers if pier.intersects(shape)]
        return unary_union([shape, *(pier.intersection(shape.buffer(2)) for pier in near)]) if near else shape

    def tidal_water(self, settings):
        """The part of the `water` in these settings that rises and falls with the tide."""
        names = [name["osm"] for name in _named(settings) if "width" not in name]
        return unary_union([self.area(name) for name in names if self.tags[name].get("tidal") == "yes"])

    def water(self):
        """Lakes, ponds and rivers. A river that is only mapped as a line is drawn 4.4 m wide."""
        found = {}
        for name in (*self.ways, *self.members):
            tags = self.tags[name]
            if tags.get("natural") == "water":
                found[name] = self._under_piers(self.area(name))
            elif tags.get("waterway") == "river" and name[0] == "w":
                found[name] = LineString(self.line(name)).buffer(2.2)
        return {name: shape for name, shape in found.items() if not shape.is_empty}


def _named(settings):
    """The `water` in a place's settings, each as a dictionary with its id."""
    names = settings.get("water", [])
    return [{"osm": name} if isinstance(name, str) else name for name in ([names] if isinstance(names, (str, dict)) else names)]


def between_quays(tags):
    """Whether water lies between walls: a dock, or a river with tides. It is flat and has no reeds along it."""
    walled = tags.get("water") in ("lock", "basin", "dock", "harbour", "canal")
    return walled or tags.get("tidal") == "yes" or bool(re.search(r"\b(Dock|Basin|Harbour)\b", tags.get("name", "")))


def joins(lines):
    """Straight lines between the loose ends of an outline that is only partly in the download, nearest ends first. A long loch
    or a wood that runs off the edge is then still a shape, right inside the download and only roughly so outside it."""
    if not lines:
        return []
    chains = getattr(linemerge(lines), "geoms", None) or [linemerge(lines)]
    ends = [end for chain in chains if not chain.is_ring for end in (chain.coords[0], chain.coords[-1])]
    found = []
    while ends:
        first, second = min(combinations(range(len(ends)), 2), key=lambda pair: math.dist(ends[pair[0]], ends[pair[1]]))
        found.append(LineString([ends[first], ends[second]]))
        ends = [end for i, end in enumerate(ends) if i not in (first, second)]
    return found


def metres(line):
    return float(np.hypot(*np.diff(line, axis=0).T).sum())

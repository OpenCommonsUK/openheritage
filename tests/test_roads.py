"""Tests that streets have clear edges, with pavements and lines only where they belong."""

import json

import pytest

pytest.importorskip("scipy")
pytest.importorskip("rasterio")

from shapely.geometry import LineString, Point

from pipeline.landscape import roads
from pipeline.landscape.osm import Osm

BOX = 0, 0, 400, 400


class Flat:
    """A grid whose metres are the numbers that it is given."""

    def to_grid(self, points):
        import numpy as np

        return np.asarray(points, float)


def town(tmp_path, street, houses=True, **more):
    """One street from west to east, with a side street to the north and houses along the west half."""
    nodes = {1: (0, 200), 2: (200, 200), 3: (400, 200), 4: (200, 400)}
    ways = [([1, 2], street), ([2, 3], street), ([2, 4], {"highway": "residential", "sidewalk": "no"})]
    if houses:
        for x in range(10, 180, 20):
            first = len(nodes) + 1
            nodes |= {first + i: p for i, p in enumerate([(x, 210), (x + 8, 210), (x + 8, 220), (x, 220)])}
            ways.append(([first, first + 1, first + 2, first + 3, first], {"building": "yes"}))
    elements = [{"type": "node", "id": i, "lon": x, "lat": y} for i, (x, y) in nodes.items()]
    elements += [{"type": "way", "id": i, "nodes": n, "tags": t} for i, (n, t) in enumerate(ways, 1)]
    path = tmp_path / "osm.json"
    path.write_text(json.dumps({"elements": elements}), encoding="utf-8")
    return roads.streets(Osm(path, Flat()), {}, BOX, **more)


def test_a_street_has_a_pavement_only_beside_buildings(tmp_path):
    shapes, _ = town(tmp_path, {"highway": "tertiary", "width": "6"})
    assert shapes["asphalt"].contains(Point(100, 202.9)) and not shapes["asphalt"].contains(Point(100, 203.1))
    assert shapes["pavement"].contains(Point(100, 204)) and shapes["pavement"].contains(Point(100, 196))
    assert not shapes["pavement"].intersects(Point(350, 204))
    assert shapes["pavement"].intersection(shapes["asphalt"]).area < 0.01


def test_openstreetmap_decides_where_it_says(tmp_path):
    shapes, _ = town(tmp_path, {"highway": "tertiary", "width": "6", "sidewalk": "left"})
    assert shapes["pavement"].contains(Point(350, 204)) and not shapes["pavement"].intersects(Point(100, 196))
    shapes, lines = town(tmp_path, {"highway": "tertiary", "width": "6", "sidewalk": "no", "lane_markings": "no"})
    assert shapes["pavement"].is_empty and not lines


def test_white_lines_stop_before_a_junction(tmp_path):
    _, lines = town(tmp_path, {"highway": "tertiary", "width": "6"})
    assert [line.bounds[::2] for line in lines] == [(0, 194), (206, 400)]
    assert not town(tmp_path, {"highway": "residential"})[1]


def test_a_garden_keeps_its_own_paths(tmp_path):
    shapes, lines = town(tmp_path, {"highway": "tertiary", "width": "6"}, without=[LineString([(300, 200), (400, 200)]).buffer(20)])
    assert not shapes["asphalt"].intersects(Point(350, 200)) and max(line.bounds[2] for line in lines) <= 280.01


def test_pieces_are_packed_as_steps(tmp_path):
    shapes, _ = town(tmp_path, {"highway": "tertiary", "width": "6"})
    pieces = roads._squares(shapes["asphalt"], BOX, (100, 100))
    x = [sum(ring[0 : i + 1 : 2]) / 100 + 100 for piece in pieces for ring in piece for i in range(0, len(ring), 2)]
    assert min(x) == 0 and max(x) == 400


def test_grass_verges_beside_isolated_buildings(tmp_path):
    street = {"highway": "unclassified"}
    shapes, _ = town(tmp_path, street, infer_pavements=False)
    assert shapes["pavement"].is_empty and not shapes["asphalt"].is_empty
    shapes, _ = town(tmp_path, street | {"sidewalk": "both"}, infer_pavements=False)
    assert not shapes["pavement"].is_empty

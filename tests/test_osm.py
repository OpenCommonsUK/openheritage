"""Whether something in the guide is marked where it is mapped. The shapes are made up, so this doesn't ask OpenStreetMap."""

from types import SimpleNamespace

import numpy as np
import pytest

from pipeline import osm
from pipeline.check import Report

STEP = 1 / 111_320  # about a metre of latitude


def square(first, middle, half):
    """The corners of a square, and a way round them."""
    x, y = middle
    corners = [(x - half, y - half), (x + half, y - half), (x + half, y + half), (x - half, y + half)]
    nodes = [{"type": "node", "id": first + i, "lon": a * STEP, "lat": b * STEP} for i, (a, b) in enumerate(corners)]
    return [*nodes, {"type": "way", "id": first, "nodes": [first, first + 1, first + 2, first + 3, first]}]


def pond(tags):
    """Something 200 m across with a hole 60 m across in the middle."""
    members = [{"type": "way", "ref": 10, "role": "outer"}, {"type": "way", "ref": 20, "role": "inner"}]
    relation = {"type": "relation", "id": 1, "tags": {"type": "multipolygon", **tags}, "members": members}
    return [*square(10, (0, 0), 100), *square(20, (0, 0), 30), relation]


LAKE = pond({"natural": "water"})
LINE = [
    {"type": "node", "id": 1, "lon": -50 * STEP, "lat": 0},
    {"type": "node", "id": 2, "lon": 50 * STEP, "lat": 0},
    {"type": "way", "id": 3, "nodes": [1, 2], "tags": {"waterway": "weir"}},
]
VILLAGE = [{"type": "node", "id": 5, "lon": 0, "lat": 0}]


@pytest.mark.parametrize(
    "mapped, ids, marker, words",
    [
        ({"r1": LAKE}, "r1", (65, 0), ""),
        ({"r1": LAKE}, "r1", (300, 0), "200 m outside it"),
        ({"r1": LAKE}, "r1", (97, 0), "at the very edge"),
        ({"r1": LAKE}, "r1", (0, 0), "30 m outside it"),  # on the island
        ({"r1": pond({"building": "yes"})}, "r1", (0, 0), ""),  # in the courtyard
        ({"w3": LINE}, "w3", (0, 10), ""),
        ({"w3": LINE}, "w3", (0, 60), "60 m from it"),
        ({"w3": LINE, "r1": LAKE}, "w3;r1", (0, 65), ""),  # the area counts and the line doesn't
        ({"n5": VILLAGE}, "n5", (30, 0), ""),
        ({"n5": VILLAGE}, "n5", (70, 0), "70 m from it"),
        ({}, "w9", (0, 0), "no longer on OpenStreetMap"),
    ],
)
def test_a_marker_has_to_be_on_the_thing_it_names(monkeypatch, tmp_path, mapped, ids, marker, words):
    monkeypatch.setattr(osm, "elements", mapped.get)
    feature = {"id": "thing", "geometry": {"coordinates": [n * STEP for n in marker]}, "properties": {"osm": ids}}

    def problems():
        report = Report()
        osm._check_marker(tmp_path / "guide.geojson", feature, report)
        return "".join(report.problems)

    found = problems()
    assert words in found if words else not found
    if "Try [" in found:  # the point it offers has to pass
        feature["geometry"]["coordinates"] = [float(n) for n in found.split("Try [")[1].split("]")[0].split(", ")]
        assert not problems()


@pytest.mark.parametrize(
    "mapped, words",
    [
        ({"w1": 10, "w2": 80, "w3": 150}, ""),  # each stretch of a long wall is near the one before it
        ({"w3": 150, "w2": 80, "w1": 10}, ""),
        ({"w1": 10, "w2": 800}, "is 800 m from w2"),  # a mistyped id
        ({f"w{turn}": 150 * np.exp(1j * np.radians(turn)) for turn in range(0, 360, 20)}, ""),  # a wall all the way round
        ({"w1": 150}, "is 150 m from w1"),
        ({"w1": 10, "w2": None}, "w2 is no longer on OpenStreetMap"),
    ],
)
def test_every_id_of_a_building_is_near_it_or_near_another(monkeypatch, tmp_path, mapped, words):
    def found(name):
        if (away := mapped[name]) is not None:
            return square(int(name[1:]) * 10, (np.real(away), np.imag(away)), 0.5)[:4] + [
                {"type": "way", "id": int(name[1:]), "nodes": [int(name[1:]) * 10 + i for i in (0, 1, 2, 3, 0)]}
            ]

    monkeypatch.setattr(osm, "elements", found)
    monkeypatch.setattr(osm, "_suggest", lambda building: "")
    report = Report()
    osm._check_ids(SimpleNamespace(osm=list(mapped), anchor=(0, 0), path=tmp_path / "wall.geojson"), report)
    assert len(report.problems) == bool(words)
    assert words in "".join(report.problems)

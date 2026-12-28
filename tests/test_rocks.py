"""Rocks that are drawn stone by stone: where the stones are, how high they are, and mistakes in rocks.geojson."""

import base64
import json
import shutil

import numpy as np
import pytest
from scipy.spatial import cKDTree
from shapely import transform
from shapely.geometry import box, mapping

from pipeline.check import Report, check_place
from pipeline.landscape import rocks
from pipeline.landscape.tiles import UNDER_ROCKS, _under_rocks
from pipeline.place import PLACES, Place

HERE = [462500, 374500]  # in the middle of Clumber Park


def test_stones_are_as_wide_as_they_should_be():
    x, y, rock = rocks.middles([(box(100, 200, 130, 220), 0.5)], 0.5)
    each = 30 * 20 / len(x)
    assert each == pytest.approx(0.5**2 * 0.75**0.5, rel=0.03), "the area of a hexagon that is half a metre across"
    assert (x.min(), y.min()) > (100, 200) and (x.max(), y.max()) < (130, 220) and not rock.any()


def test_changing_an_outline_leaves_the_other_stones():
    small, large = (set(zip(*rocks.middles([(box(100, 200, right, 220), 0.5)], 0.5)[:2])) for right in (110, 130))
    assert small < large


def test_the_first_rock_has_the_stones_where_two_overlap():
    first, second, other = box(0, 0, 10, 10), box(5, 0, 20, 10), box(0, 0, 9, 9)
    x, _, rock = rocks.middles([(first, 0.5), (second, 0.5), (other, 1)], 0.5)
    assert (rock[x < 10] == 0).all() and (rock[x > 10] == 1).all()


def test_a_stone_is_as_high_as_the_middle_point_on_it():
    stones = np.array([[0, 0], [1, 0], [2, 0], [9, 9]])
    points = np.array([[0, 0], [0.1, 0], [0, 0.1], [2, 0.1], [50, 50]])
    height = rocks.heights(stones, points, [3, 90, 4, 6, 70])
    assert height[0] == 4, "a bird over the stone makes no difference"
    assert height[2] == 6
    assert height[1] == 5, "no point is on it, so it is between the two beside it"
    assert np.isnan(height[3]), "nothing is near it"
    assert np.isnan(rocks.heights(stones, np.empty((0, 2)), [])).all()


def test_the_map_can_put_every_stone_back():
    x, y, rock = rocks.middles([(box(105, 193, 150, 230), 0.5)], 0.5)
    height, colours = x / 10 - 12, np.c_[x, y, x] % 256
    packed = rocks.packed([100, 200], x, y, height, rock, colours)
    read = {name: np.frombuffer(base64.b64decode(packed[name]), kind) for name, kind in (("at", "<u2"), ("height", "<i2"))}
    found = []
    for square, first, count in packed["squares"]:
        corner = [packed["west"] + square % packed["cols"] * rocks.CELL, packed["south"] + square // packed["cols"] * rocks.CELL]
        found.append(read["at"].reshape(-1, 2)[first : first + count] / 1000 + corner)
    found = np.concatenate(found) + [100, 200]
    assert len(found) == packed["n"] == len(x)
    far, which = cKDTree(np.c_[x, y]).query(found)
    assert far.max() < 0.001 and len(set(which)) == len(x)
    assert np.abs(read["height"] / 100 - (found[:, 0] / 10 - 12)).max() < 0.02


def test_the_ground_is_kept_below_the_stones():
    ground = np.full((40, 40), 2.0)
    rock = np.zeros((40, 40), bool)
    rock[10:30, 10:30] = True
    ground[rock] = 9
    ground[15, 15] = 1  # a gap between the columns, down to the sea
    under = _under_rocks(ground, rock)
    assert (under[~rock] <= 2).all() and (under[rock] <= 2).all()
    assert under[15, 15] <= 1 - UNDER_ROCKS
    assert (under[0:8] == 2).all(), "nothing changes away from the rock"


@pytest.fixture
def folder(tmp_path):
    """Clumber Park with a good rock in it, which it doesn't have."""
    folder = tmp_path / "clumber-park"
    folder.mkdir()
    for name in ("place.json", "datapackage.json"):
        shutil.copy(PLACES / "clumber-park" / name, folder / name)
    settings = json.loads((folder / "place.json").read_text())
    del settings["guide"]  # it lists what isn't in this copy
    (folder / "place.json").write_text(json.dumps(settings))
    known = {name: {"basis": "typical"} for name in ("heights", "rock", "width")}
    outline = {"basis": "measured", "sources": ["environment-agency-lidar"]}
    write(folder, {
        "type": "FeatureCollection",
        "format": 1,
        "how": "Made up, to test with.",
        "evidence": {"outline": outline, **known},
        "features": [rock("the-rock", HERE), rock("other-rock", [HERE[0] + 50, HERE[1]])],
    })  # fmt: skip
    return folder


def rock(name, at):
    outline = transform(box(at[0], at[1], at[0] + 20, at[1] + 20), Place(PLACES / "clumber-park").grid.to_lonlat)
    tags = {"kind": "columns", "rock": "basalt", "width": 0.5}
    return {"type": "Feature", "id": name, "geometry": json.loads(json.dumps(mapping(outline))), "properties": tags}


def write(folder, content):
    (folder / "rocks.geojson").write_text(json.dumps(content))


def problems(folder):
    report = Report()
    check_place(folder, report)
    return "\n".join(report.problems)


def test_good_rocks_pass(folder):
    assert problems(folder) == ""


@pytest.mark.parametrize(
    "edit, words",
    [
        (lambda f: f["evidence"].pop("heights"), "needs to say how 'heights' is known"),
        (lambda f: f["evidence"]["outline"].update(sources=["a-book"]), "source 'a-book' isn't in this place's datapackage.json"),
        (lambda f: f.update(how="Traced from Google Earth."), "mentions 'Google', which is copyright"),
        (lambda f: f["features"][1].update(id="the-rock"), "two rocks have the id 'the-rock'"),
        (lambda f: [point.reverse() for point in _ring(f)], "Longitude comes before latitude"),
        (lambda f: _ring(f).__setitem__(slice(1, 3), _ring(f)[2:0:-1]), "crosses or touches itself"),
        (lambda f: _ring(f, whole=True).append(_ring(f)), "has a hole in it"),
        (lambda f: f["features"][0]["properties"].update(rock="lava"), "lava"),
        (lambda f: f["features"][0]["properties"].update(kind="boulders"), "columns"),
        (lambda f: f["features"][0]["properties"].update(width=0.01), "0.2"),
        (lambda f: f["features"][0]["properties"].pop("width"), "needs 'width'"),
        (lambda f: f["evidence"].update(colour={"basis": "guess"}), "colour"),
    ],
)
def test_mistakes_in_rocks(folder, edit, words):
    content = json.loads((folder / "rocks.geojson").read_text())
    edit(content)
    write(folder, content)
    assert words in problems(folder)


def _ring(content, whole=False):
    rings = content["features"][0]["geometry"]["coordinates"]
    return rings if whole else rings[0]

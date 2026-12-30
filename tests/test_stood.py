"""Where a photographer stood, worked out from points in a made-up photograph. The browser is left out."""

import math

import numpy as np
import pytest
from PIL import Image

from pipeline import stood
from pipeline.place import PLACES, Place
from pipeline.shapes import Problem

SIZE = 960, 640
TOWER = [[0, 0, 0], [6, 0, 0], [0, 0, 15], [6, 0, 15], [6, 5, 15], [6, 0, 9], [18, 1, 7], [18, 1, 0], [12, -2, 4], [2, 0, 3]]
# x, y, z, heading, tilt, how long the lens is in pixels, roll
CAMERA = [22, -21, 1.6, math.radians(125), 0.2, 800, 0.01]


@pytest.fixture
def points():
    points = np.array(TOWER, float)
    return points, stood.project(CAMERA, points, SIZE)


def test_finds_the_camera(points):
    found = stood.find(*points, SIZE)
    assert np.hypot(*(found[:2] - CAMERA[:2])) < 0.3
    assert math.degrees(abs(found[3] - CAMERA[3])) < 0.5
    assert found[5] == pytest.approx(CAMERA[5], rel=0.03)


def test_one_wrong_point_stands_out(points):
    points, seen = points
    wrong = seen.copy()
    wrong[6] += [70, 0]
    found = stood.find(points, wrong, SIZE)
    misses = np.hypot(*(stood.project(found, points, SIZE) - wrong).T)
    assert misses.argmax() == 6 and misses[6] > 3 * np.delete(misses, 6).max()
    assert np.hypot(*(found[:2] - CAMERA[:2])) < 2


def test_says_when_the_points_cannot_tell(points):
    points, _ = points
    flat = points * [1, 0, 1]  # all on one wall
    head_on = [6, -40, 1.6, math.radians(90), 0.15, 1500, 0]
    unsure = stood.doubt(head_on, flat, stood.project(head_on, flat, SIZE), SIZE)
    assert unsure > 3 * stood.doubt(CAMERA, points, stood.project(CAMERA, points, SIZE), SIZE)


def test_sets_the_photograph_beside_the_map(points, monkeypatch, tmp_path):
    place = Place(PLACES / "clumber-park")
    chapel = next(each for each in place.buildings if each.id == "chapel")
    photo = tmp_path / "clumber-park" / "photos" / "commons-1.webp"
    photo.parent.mkdir(parents=True)
    Image.new("RGB", SIZE, "red").save(photo)
    file = tmp_path / "points.csv"
    lines = [",".join(map(str, [*point, *pixel])) for point, pixel in zip(TOWER, points[1])]
    file.write_text("\n".join(["x,y,z,across,down", *lines]))
    shots = []

    def pictures(slug, wanted):
        shots.extend(wanted)
        return iter([Image.new("RGB", (1600, 890), "blue")])

    monkeypatch.setattr(stood, "BUILD", tmp_path)
    monkeypatch.setattr(stood, "STOOD", tmp_path / "stood")
    monkeypatch.setattr(stood, "pictures", pictures)
    found = stood.stood("clumber-park", "chapel", "commons-1", file)

    assert not any(far for *_, far in found["misses"])
    # The position is on the ground, turned with the building, and the map looks the way that the bearing says
    east, north = place.grid.to_grid(chapel.anchor)
    turn = math.radians(chapel.model.get("turn", 0))
    here = np.array(place.grid.to_grid((found["longitude"], found["latitude"]))) - [east, north]
    there = [22 * math.cos(turn) + 21 * math.sin(turn), 22 * math.sin(turn) - 21 * math.cos(turn)]
    assert np.hypot(*(here - there)) < 0.5
    page = stood.from_there("clumber-park", "commons-1", found["shot"])
    [shot] = shots
    ahead = np.array(place.grid.to_grid(shot["at"][:2])) - place.grid.to_grid(shot["eye"])
    assert math.degrees(math.atan2(*ahead)) % 360 == pytest.approx(found["bearing"], abs=1)
    assert shot["high"] == pytest.approx(chapel.tags["ele"] + 1.6, abs=0.3)
    assert Image.open(page).size == (1350 * 2 + 10, 900)


@pytest.mark.parametrize(
    ("text", "says"),
    [
        ("x,y\n1,2", "needs a first line"),
        ("x,y,z,across,down\n1,2,3,4,", "isn't a number"),
        ("x,y,z,across,down\n1,2,3,4,5", "at least 6"),
    ],
)
def test_says_what_is_wrong_with_the_file(tmp_path, text, says):
    file = tmp_path / "points.csv"
    file.write_text(text)
    with pytest.raises(Problem, match=says):
        stood._read(file)

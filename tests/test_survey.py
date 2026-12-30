"""The table and the slide of `survey`, the water that `water` finds, and where `views` stands. The surveys are made up."""

import json
import math
from types import SimpleNamespace

import numpy as np
import pytest
from test_compare import PAVILION, PLACE

from pipeline import views
from pipeline.landscape import compare, survey
from pipeline.place import PLACES, Place
from pipeline.scene import Scene
from pipeline.shapes import Problem

GROUND = PAVILION.tags["ele"]


def job(place=PLACE):
    return SimpleNamespace(place=place, grid=place.grid, extent=place.settings["extent"])


def use(monkeypatch, read):
    monkeypatch.setattr(survey, "Heights", lambda job: SimpleNamespace(measured=True, around=lambda shape: read))


def seen(east=0, north=0):
    """A survey of the pavilion, which stands so many metres from where it is drawn."""
    scene = Scene(PLACE)
    scene.building(PAVILION, PAVILION.shown)
    corners = scene.mesh.arrays()[0] + [*scene.origin, 0]
    flat = corners.reshape(-1, 3)[:, :2]
    low, high = np.floor(flat.min(0)) - 1, np.ceil(flat.max(0)) + 1
    top = np.pad(np.nan_to_num(compare.from_above(corners, low, high), nan=GROUND), 40, constant_values=GROUND)

    def read(x, y):
        column = np.floor((x - east - low[0]) / compare.STEP).astype(int) + 40
        row = np.floor((y - north - low[1]) / compare.STEP).astype(int) + 40
        return np.full(np.shape(x), GROUND), top[row, column]

    return read


def test_the_table_is_in_the_axes_of_the_shape(monkeypatch):
    use(monkeypatch, seen())
    found = survey.survey(job(), "cricket-pavilion")
    middle = found.heights[len(found.y) // 2, len(found.x) // 2]
    assert middle > 2 and found.heights[0, 0] == pytest.approx(0, abs=0.01)
    assert not found.slide and "✗" not in str(found)


def test_says_how_far_a_shape_has_to_move(monkeypatch):
    use(monkeypatch, seen(1.5, -1))
    along, across, now, there = survey.survey(job(), "cricket-pavilion").slide
    turn = math.radians(PAVILION.model.get("turn", 0))
    east, north = along * math.cos(turn) - across * math.sin(turn), along * math.sin(turn) + across * math.cos(turn)
    assert (east, north) == pytest.approx((1.5, -1), abs=0.6)
    assert there > now


def test_a_building_that_is_not_there():
    with pytest.raises(Problem, match="no palace"):
        survey.survey(job(), "palace")


@pytest.fixture
def moat(monkeypatch, tmp_path):
    """A place whose ground is at 20 metres, with water 5 metres wide and 40 long, 2 metres lower."""
    place = Place(PLACES / "clumber-park")
    zero = place.grid.to_grid(PAVILION.anchor)

    def read(x, y):
        wet = (np.abs(x - zero[0]) < 20) & (np.abs(y - zero[1]) < 2.5)
        return np.where(wet, 18.0, 20.0), np.full(np.shape(x), 20.0)

    use(monkeypatch, read)
    (tmp_path / "datapackage.json").write_text((place.folder / "datapackage.json").read_text())
    place.folder = tmp_path
    return place, PAVILION.anchor[::-1]


def test_draws_water_where_the_ground_is_flat_and_low(moat):
    place, at = moat
    path, area = survey.water(job(place), "moat", at)
    assert area == pytest.approx(200, rel=0.3)
    assert "still-water" in path.with_suffix(".scad").read_text()
    facts = json.loads(path.read_text())["properties"]
    assert facts["ele"] == pytest.approx(18.1) and facts["evidence"]["outline"]["basis"] == "measured"


def test_no_water_outside_the_place(moat):
    with pytest.raises(Problem, match="outside"):
        survey.water(job(moat[0]), "moat", (51.5, -0.1))


def test_looks_from_four_sides_with_all_of_it_in_the_picture():
    shots = [shot for _, shot in views._from_each_side(PLACE, PAVILION)]
    zero = np.array(PLACE.grid.to_grid(PAVILION.anchor))
    eyes = np.array([PLACE.grid.to_grid(shot["eye"]) for shot in shots])
    front, right, back, left = eyes - eyes.mean(0)
    assert np.dot(front, back) < 0 and np.dot(right, left) < 0
    assert abs(np.dot(front, right)) < 0.05 * np.linalg.norm(front) * np.linalg.norm(right)
    assert np.hypot(*(eyes - zero).T).min() > 5

"""Compares drawn shapes with a survey that is made from the shapes themselves, so that what is wrong is known."""

import numpy as np
import pytest
from scipy import ndimage

from pipeline.landscape import compare
from pipeline.place import PLACES, Place
from pipeline.scene import Scene

PLACE = Place(PLACES / "clumber-park")
PAVILION = next(b for b in PLACE.buildings if b.id == "cricket-pavilion")


class Survey:
    """Heights that agree with a building, except for what `change` does to them."""

    def __init__(self, building, change=lambda x, y, top: top):
        scene = Scene(PLACE)
        scene.building(building, building.shown)
        self.corners = scene.mesh.arrays()[0] + [*scene.origin, 0]
        self.change = change
        self.ground = building.tags["ele"]

    def around(self, shape):
        west, south, east, north = shape.bounds
        flat = self.corners.reshape(-1, 3)[:, :2]
        low = np.minimum(np.floor(flat.min(0)) - 1, [west, south])  # all of it, wherever the shape is that asks
        high = np.maximum(np.ceil(flat.max(0)) + 1, [east, north])
        (left, first), (right, last) = (
            np.round((np.array(at) - low) / compare.STEP).astype(int) for at in ((west, south), (east, north))
        )
        top = compare.from_above(self.corners, low, high)[first:last, left:right]
        middle = [(west + east) / 2, (south + north) / 2]

        def read(x, y):
            surface = np.where(np.isnan(top), self.ground, self.change(x - middle[0], y - middle[1], top))
            return np.full(x.shape, self.ground), surface

        return read


def test_a_shape_that_agrees_with_the_survey_is_good():
    found = compare.building(PLACE, PAVILION, Survey(PAVILION))
    assert found.good and found.near == 1 and not found.worst
    assert str(found).startswith("✓ Cricket pavilion: 100%")


def test_half_a_metre_to_one_side_is_still_good():
    moved = Survey(PAVILION, lambda x, y, top: ndimage.shift(np.nan_to_num(top, nan=0), (0, 1), order=0, mode="nearest"))
    assert compare.building(PLACE, PAVILION, moved).near > 0.9


@pytest.mark.parametrize("lifted, words", [(2, "2.0 m too low, unless a tree"), (-1.5, "1.5 m too high")])
def test_it_says_which_way_a_shape_is_wrong(lifted, words):
    found = compare.building(PLACE, PAVILION, Survey(PAVILION, lambda x, y, top: top + lifted))
    assert not found.good and str(found).startswith("✗")
    assert words in str(found)


def test_it_says_where_the_biggest_difference_is():
    found = compare.building(PLACE, PAVILION, Survey(PAVILION, lambda x, y, top: top + 3 * (np.hypot(x - 3, y) < 1.6)))
    assert found.worst[3] == pytest.approx(-3, abs=0.6)
    assert np.hypot(*found.worst[:2]) < 12


def test_outside_the_survey_nothing_is_said():
    place = Place(PLACES / "clumber-park")
    place.settings["extent"] = [0, 0, 10, 10]
    assert not compare.building(place, PAVILION, Survey(PAVILION)).told

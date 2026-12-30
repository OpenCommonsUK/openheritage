import numpy as np
from shapely.geometry import box as rectangle

from pipeline.landscape.shelves import sheer

BOX, SIZE = (0, 0, 400, 400), 1


class Coast:
    """An island's north-south coast 100 m from the west edge, with the land to the east, and whatever else is given."""

    def __init__(self, **others):
        # OpenStreetMap draws a coast with the land on its left, so this one runs from north to south
        self.shapes = {"coast": None, **{name: shape for name, (_, shape) in others.items()}}
        self.tags = {"coast": {"natural": "coastline"}, **{name: tags for name, (tags, _) in others.items()}}
        self.ways = self.shapes

    def line(self, _):
        return [(100, 400), (100, 0)]

    def shape(self, name):
        return self.shapes[name]


def slope(steep=0.5):
    """The national map's ground, which rises from the coast eastwards."""
    east = np.arange(400) + 0.5
    return np.tile(np.where(east > 100, (east - 100) * steep, -1.0), (400, 1)).astype("f4")


def test_land_keeps_its_height_to_the_edge_and_falls_there():
    ground = slope()
    after = sheer(ground, np.ones_like(ground, bool), Coast(), BOX, SIZE, 50, 0.5)
    row = after[200]
    assert row[108] == ground[200, 149]  # as high 8 m from the sea as 50 m from it
    assert row[108] - row[100] > 10  # and it falls in the last few metres
    assert np.array_equal(row[160:], ground[200, 160:])  # inland nothing changes


def test_nothing_changes_where_a_survey_measured_or_the_coast_is_low():
    ground = slope()
    assert np.array_equal(sheer(ground, np.zeros_like(ground, bool), Coast(), BOX, SIZE, 50, 0.5), ground)
    flat = slope(0.05)
    assert np.array_equal(sheer(flat, np.ones_like(flat, bool), Coast(), BOX, SIZE, 50, 0.5), flat)


def test_the_land_still_slopes_down_to_a_beach():
    ground = slope()
    coast = Coast(beach=({"natural": "beach"}, rectangle(100, 180, 115, 220)))
    after = sheer(ground, np.ones_like(ground, bool), coast, BOX, SIZE, 50, 0.5)
    assert np.allclose(after[200, 105:140], ground[200, 105:140])
    assert after[20, 108] > ground[20, 108] + 10

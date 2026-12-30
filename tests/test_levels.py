import numpy as np

from pipeline.geo import grid_of
from pipeline.landscape.shelves import levelled

BOX, SIZE = (388400, 828000, 388500, 828100), 1
GRID = grid_of("Scotland")


def terrace(west, south, east, north, height):
    corners = [(west, south), (east, south), (east, north), (west, north)]
    return {"outline": GRID.to_lonlat([(BOX[0] + x, BOX[1] + y) for x, y in corners]), "height": height}


def hill():
    """Ground that falls from 60 m in the west to 50 m in the east."""
    return np.tile(60 - (np.arange(100) + 0.5) / 10, (100, 1)).astype("f4")


def test_each_terrace_is_level_and_the_later_one_counts():
    upper, lower = terrace(20, 20, 60, 80, 58), terrace(50, 20, 80, 80, 54.5)
    ground = hill()
    after = levelled(ground, np.ones_like(ground, bool), [upper, lower], BOX, SIZE, GRID.to_grid)
    assert np.all(after[25:75, 22:49] == 58)
    assert np.all(after[25:75, 52:78] == 54.5)
    assert np.array_equal(after[50, 90:], ground[50, 90:])  # further off, the map's own ground
    assert np.abs(np.diff(after[50, 80:])).max() <= 1  # which it comes back to in a slope


def test_nothing_changes_where_a_survey_measured():
    ground = hill()
    after = levelled(ground, np.zeros_like(ground, bool), [terrace(20, 20, 60, 80, 58)], BOX, SIZE, GRID.to_grid)
    assert np.array_equal(after, ground)

"""Positions have to match Ordnance Survey's, because the laser surveys do."""

import numpy as np
import pytest

from pipeline.geo import to_grid, to_lonlat

# From "A guide to coordinate systems in Great Britain" and the test points published with OSTN15.
CAISTER = [1.716073973, 52.658007833], [651409.804, 313177.450]


def test_matches_ordnance_survey():
    assert to_grid(CAISTER[0]) == pytest.approx(CAISTER[1], abs=0.002)
    assert to_lonlat(CAISTER[1]) == pytest.approx(CAISTER[0], abs=2e-8)


def test_there_and_back():
    points = np.random.default_rng(1).uniform([460600, 372200], [466200, 378200], (500, 2))
    assert to_grid(to_lonlat(points)) == pytest.approx(points, abs=0.003)


def test_shape_is_kept():
    line = [[-1.0619, 53.2648], [-1.0620, 53.2649]]
    assert np.shape(to_grid(line)) == (2, 2)
    assert to_grid(line)[1] == pytest.approx(to_grid(line[1]))


def test_out_at_sea_is_only_rough():
    """The North Sea is beyond the table, but the map of the country still has to be drawn there."""
    assert np.isfinite(to_grid([3.5, 56.0])).all()

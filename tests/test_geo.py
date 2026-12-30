"""Positions have to match the mapping agencies' own, because the laser surveys do."""

import numpy as np
import pytest

from pipeline.geo import BRITISH, IRISH, grid_of
from pipeline.place import place_list

# From "A guide to coordinate systems in Great Britain" and the test points published with OSTN15.
CAISTER = [1.716073973, 52.658007833], [651409.804, 313177.450]
# Ordnance Survey Ireland's own station at Tramore: tailte.ie/en/surveying/services/geodetic-services/passive-gnss-data/tramore.pdf
TRAMORE = [-7.142964217, 52.167895736], [658627.969, 602132.284]


@pytest.mark.parametrize("grid, station", [(BRITISH, CAISTER), (IRISH, TRAMORE)])
def test_matches_the_mapping_agency(grid, station):
    assert grid.to_grid(station[0]) == pytest.approx(station[1], abs=0.002)
    assert grid.to_lonlat(station[1]) == pytest.approx(station[0], abs=2e-8)


@pytest.mark.parametrize("grid, corner", [(BRITISH, [460600, 372200]), (IRISH, [692600, 942000])])
def test_there_and_back(grid, corner):
    points = corner + np.random.default_rng(1).uniform(0, 6000, (500, 2))
    assert grid.to_grid(grid.to_lonlat(points)) == pytest.approx(points, abs=0.003)


def test_shape_is_kept():
    line = [[-1.0619, 53.2648], [-1.0620, 53.2649]]
    assert np.shape(BRITISH.to_grid(line)) == (2, 2)
    assert BRITISH.to_grid(line)[1] == pytest.approx(BRITISH.to_grid(line[1]))


def test_out_at_sea_is_only_rough():
    """The North Sea is beyond the table, but the map of the country still has to be drawn there."""
    assert np.isfinite(BRITISH.to_grid([3.5, 56.0])).all()


def test_every_nation_of_the_uk_has_a_grid():
    countries = {feature["properties"]["country"] for feature in place_list().values()}
    assert {country for country in countries if not grid_of(country)} == {"Alderney", "Guernsey", "Isle of Man", "Jersey", "Sark"}

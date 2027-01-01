"""Our own copy of the satellite pictures: which day each part of a square comes from, and what is kept."""

from pathlib import Path

import numpy as np
import pytest
import rasterio
import shapely

from pipeline.landscape import sentinel
from pipeline.shapes import Problem

GRASS, CLOUD, NOTHING = 4, 9, 0
OLD, NEW, NEWEST = "S2A_30UXC_20240601_0_L2A", "S2B_30UXC_20250601_0_L2A", "S2C_30UXC_20260601_0_L2A"


def look(kind=GRASS, blue=400, red=500, infrared=3000):
    """A picture of 80 by 80 judged cells that is the same all over."""
    return np.stack([np.full((80, 80), each, "u2") for each in (kind, blue, red, infrared)])


@pytest.fixture
def land():
    return np.ones((80, 80), bool)


def test_a_cloud_is_filled_from_another_day(land):
    looks = {NEWEST: look(), NEW: look(), OLD: look()}
    looks[NEWEST][0, 20:40, 20:40] = CLOUD
    judged, _ = sentinel.judge(looks, land)
    order, which = sentinel.choose(judged, land, {})
    assert order[0] == NEW  # nearly as new, and with nothing in the way
    looks[NEW][0, 60:, 60:] = looks[OLD][0, 50:, :30] = CLOUD
    judged, _ = sentinel.judge(looks, land)
    order, which = sentinel.choose(judged, land, {})
    assert (which >= 0).all() and all(judged[name][0][which == at].all() for at, name in enumerate(order))


def test_fog_that_the_satellite_took_for_land_is_found_by_other_days(land):
    looks = {NEWEST: look(), NEW: look(), OLD: look()}
    looks[NEWEST][1, 20:40, 20:40] = 2500
    judged, _ = sentinel.judge(looks, land)
    assert not judged[NEWEST][0][30, 30] and judged[NEWEST][0][5, 5] and judged[NEW][0].all()


def test_a_beach_that_always_looks_like_a_cloud_is_still_shown(land):
    looks = {name: look() for name in (NEWEST, NEW)}
    for each in looks.values():
        each[0, 20:40, 20:40] = CLOUD
    judged, _ = sentinel.judge(looks, land)
    order, which = sentinel.choose(judged, land, {})
    assert order == [NEWEST] and (which == 0).all()


def test_what_is_beyond_the_edge_of_every_picture_comes_from_none(land):
    looks = {NEWEST: look()}
    looks[NEWEST][:, :, 40:] = NOTHING
    _, which = sentinel.choose(sentinel.judge(looks, land)[0], land, {})
    assert (which[:, :40] == 0).all() and (which[:, 40:] == -1).all()


def test_a_green_summer_is_taken_before_a_newer_drought(land):
    looks = {NEWEST: look(red=1500, infrared=2500), NEW: look(), OLD: look()}
    judged, greenness = sentinel.judge(looks, land)
    assert sentinel.choose(judged, land, greenness)[0] == [NEW]
    assert sentinel.choose(judged, land, {})[0] == [NEWEST]


def test_only_blocks_near_land_are_kept():
    crs, corner = rasterio.CRS.from_epsg(32630), (600000, 5800020)
    ours, blocks = sentinel._wanted([shapely.box(-1.2, 51.9, -1.19, 51.91)], crs, corner)
    assert ours.any() and blocks.shape == (20, 20) and 1 <= blocks.sum() <= 9
    kept = np.argwhere(sentinel._each(blocks, sentinel.BLOCK // sentinel.COARSE))
    assert ours.shape == (2560, 2560) and set(map(tuple, np.argwhere(ours))) <= set(map(tuple, kept))


def test_a_square_is_written_with_its_bands_and_smaller_copies(tmp_path):
    pixels = np.zeros((4, 1024, 1024), "u2")
    pixels[:, :512, :512] = np.arange(4)[:, None, None] + 1
    bands = ("red", "green", "blue", "infrared")
    sentinel._write(tmp_path / "a.tif", pixels, rasterio.CRS.from_epsg(32630), (600000, 5800020), 10, bands, "AVERAGE")
    with rasterio.open(tmp_path / "a.tif") as file:
        assert file.descriptions == bands and file.overviews(1) and file.nodata == 0
        assert (file.read() == pixels).all() and file.transform.f == 5800020


def test_squares_have_to_be_ours():
    assert len(sentinel.names()) == len(set(sentinel.names())) == 63
    assert sentinel.names(["30UXC"]) == ["30UXC"]
    with pytest.raises(Problem, match="30UXX"):
        sentinel.names(["30UXX"])


def test_what_is_never_clear_is_taken_from_the_darkest_day(land):
    looks = {NEWEST: look(), NEW: look(), OLD: look()}
    for each, blue in zip(looks.values(), (6000, 5000, 900)):
        each[0, 20:40, 20:40], each[1, 20:40, 20:40] = CLOUD, blue
    looks[NEWEST][0, 60:, 60:] = looks[NEW][0, :10, :10] = CLOUD  # so that more than one is used
    looks[OLD][0, :10, 60:] = CLOUD
    judged, _ = sentinel.judge(looks, land)
    order, which = sentinel.choose(judged, land, {})
    assert len(order) > 1
    assert which[30, 30] == min(range(len(order)), key=lambda at: looks[order[at]][1, 30, 30])


def test_every_part_of_a_square_has_a_few_days_to_choose_from():
    side, whole = shapely.box(0, 0, 0.4, 1), shapely.box(0, 0, 1, 1)
    scenes = [(f"side {at}", side) for at in range(9)] + [(f"whole {at}", whole) for at in range(9)]
    taken = sentinel.enough(scenes)
    assert [name.split()[0] for name in taken] == ["side"] * sentinel.A_YEAR + ["whole"] * sentinel.A_YEAR
    assert sentinel.enough([]) == []


def test_a_places_picture_goes_with_its_other_files():
    assert sentinel._address(Path("place/clumber-park/satellite.jpg")) == "place/clumber-park/satellite.jpg"
    assert sentinel._address(Path("summer-30UXC.tif")) == "sources/sentinel-2/summer-30UXC.tif"

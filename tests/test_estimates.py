"""What stands in for a measurement: estimated tree heights, a rounded height map, and where a satellite scene ends."""

import json

import numpy as np
import rasterio
from rasterio.transform import from_origin

from pipeline.geo import IRISH
from pipeline.landscape import canopy, satellite
from pipeline.landscape.heights import softened

BOX = (736000, 829000, 736040, 829030)


def test_a_tile_is_named_by_its_quadkey():
    assert canopy.quadkey(3, 5, 3) == "213"  # the example in Bing's own description of them
    assert canopy.quadkey(247, 163, 9) == "031310133"  # the tile with the Mournes in it


def test_an_estimate_never_replaces_a_measurement_or_stands_on_a_roof(tmp_path, monkeypatch):
    class Job:
        grid, extent, downloads = IRISH, BOX, tmp_path

    corners = IRISH.to_lonlat([(736020, 829010), (736030, 829010), (736030, 829020), (736020, 829020)])
    nodes = [{"type": "node", "id": number + 1, "lon": lon, "lat": lat} for number, (lon, lat) in enumerate(corners)]
    house = {"type": "way", "id": 9, "nodes": [1, 2, 3, 4, 1], "tags": {"building": "yes"}}
    (tmp_path / "osm.json").write_text(json.dumps({"elements": [*nodes, house]}))
    monkeypatch.setattr(canopy, "read", lambda grid, box: np.full((30, 40), 14.0, "f4"))
    unmeasured = np.ones((30, 40), bool)
    unmeasured[:, :10] = False  # a survey measured the west of it
    canopy.fetch(Job, unmeasured)
    with rasterio.open(tmp_path / "laser" / "canopy" / "estimated.tif") as file:
        found = file.read(1)
    assert (found[:, :10] == 0).all() and found[5, 15] == 14
    assert found[15, 25] == 0 and found[15, 19] == 0  # the house, and the 2 m around it


def test_nothing_is_fetched_where_everything_was_measured(tmp_path):
    class Job:
        grid, extent, downloads = IRISH, BOX, tmp_path

    canopy.fetch(Job, np.zeros((30, 40), bool))
    assert not (tmp_path / "laser").exists()


def test_creases_are_rounded_and_a_summit_keeps_its_height():
    x, y = np.meshgrid(np.arange(200.0), np.arange(200.0))
    hill = 850 * np.exp(-((x - 100) ** 2 + (y - 100) ** 2) / (2 * 40**2))
    facets = np.round(hill / 25) * 25  # steps, as a map filled in from too few heights has
    found = softened(hill, 2)
    assert hill.max() - found.max() < 1.5
    assert np.abs(np.diff(softened(facets, 2), 2, axis=1)).max() < np.abs(np.diff(facets, 2, axis=1)).max() / 3


def test_a_scene_that_ends_inside_the_window_is_not_stretched(tmp_path, monkeypatch):
    # A scene of 100 m cells that covers only the west half of the box. Its values rise by 1 for every cell east.
    path = tmp_path / "B04.tif"
    cells = np.tile(np.arange(1, 51, dtype="uint16"), (100, 1))
    form = {"driver": "GTiff", "width": 50, "height": 100, "count": 1, "dtype": "uint16", "crs": "EPSG:2157"}
    with rasterio.open(path, "w", transform=from_origin(700000, 810000, 100, 100), **form) as file:
        file.write(cells, 1)
    monkeypatch.setattr(satellite, "address", lambda scene, band: str(path))
    found = satellite._band("scene", "B04", "EPSG:2157", (701000, 801000, 709000, 809000), 100)
    assert abs(found[40, 20] - 31) < 1  # 3 km east of the scene's west edge, where it is in the scene
    assert (found[:, 45:] == 0).all()  # nothing beyond its east edge

"""The ground on the map stays off a building that has higher ground against one side."""

from types import SimpleNamespace

import numpy as np
from shapely.geometry import box, mapping

from pipeline.landscape import tiles


def test_the_ground_stays_below_the_door_of_a_wall_with_a_bank_behind(tmp_path, monkeypatch):
    """The bank is 4 m higher than the street, and a gentle slope would bury the door."""
    grid = SimpleNamespace(to_grid=lambda at: at, crs="EPSG:27700")
    extent = [1000, 2000, 1200, 2200]
    ground = np.full((200, 200), 10.0, "f4")
    ground[:100] = 14
    monkeypatch.setattr(tiles, "COUNTRY", tmp_path)
    np.savez(tmp_path / "laser.npz", ground=ground)
    np.savez(tmp_path / "country.npz", heights=np.zeros((64, 64), "f4"))
    (tmp_path / "osm.json").write_text('{"elements": []}')
    monkeypatch.setattr(tiles, "outline", lambda place, building: mapping(box(1080, 2098, 1120, 2112)))

    def heights(holds_ground=False, lies_on_ground=False):
        building = SimpleNamespace(former=False, holds_ground=holds_ground, lies_on_ground=lies_on_ground)
        place = SimpleNamespace(grid=grid, buildings=[building], rocks=[])
        job = SimpleNamespace(place=place, grid=grid, settings={}, extent=extent, work=tmp_path, out=tmp_path, downloads=tmp_path)
        tiles._heights(job, sea=None)
        read = np.asarray(tiles.Image.open(tmp_path / "ground.png")).astype(int)
        return (read[..., 0] * 256 + read[..., 1]) / 10 - 50

    before, after = heights(), heights(holds_ground=True)
    row, column = 49, 50  # just inside the wall, where the bank begins
    assert before[row, column] == 14
    assert after[row, column] < 10
    assert (after[51:] <= 10).all() and (after[52:] == 10).all(), "the street stays as it was"
    assert (after[:40] == 14).all(), "and so does the bank behind"

    paved = heights(lies_on_ground=True)
    assert paved[49, 50] < before[49, 50], "the ground stays out of paving"
    assert (paved[45:50, 40] == before[45:50, 40]).all(), "but meets it at its edge"

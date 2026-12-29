"""A place can have a stone and a brick of its own."""

import json
import shutil
from collections import Counter

from pipeline import houses
from pipeline.check import Report, check_stone
from pipeline.place import PLACES, Place
from pipeline.scene import Scene


def test_a_place_can_have_a_stone_and_a_brick_of_its_own(tmp_path, monkeypatch):
    """Those of its measured buildings, chimneys and walls look different, and their windows stay as they were."""
    for table in (houses.WALLS, houses.ROOFS):
        for ours in table:
            monkeypatch.setitem(table, ours, ((1, None),))  # test_houses.py tests the others

    folder = tmp_path / "clumber-park"
    folder.mkdir()
    for name in ("place.json", "datapackage.json"):
        shutil.copy(PLACES / "clumber-park" / name, folder / name)

    def drawn(stone, walls="stone", **more):
        settings = json.loads((folder / "place.json").read_text())
        settings["materials"] = {"walls": walls} | ({"stone": stone} if stone else {}) | more
        (folder / "place.json").write_text(json.dumps(settings))
        scene = Scene(Place(folder))
        for osm in scene.place.surveyed:
            scene.surveyed(osm)
        scene.barriers()
        return Counter(scene.materials[i] for i in scene.mesh.materials)

    line = {"type": "LineString", "coordinates": [[-1.06, 53.26], [-1.05, 53.26]]}
    wall = {"osm": "w1", "barrier": "wall", "material": "stone", "height": 2, "width": 0.4, "ele": 30}
    ring = [[-1.06, 53.26], [-1.0598, 53.26], [-1.0598, 53.2601], [-1.06, 53.2601], [-1.06, 53.26]]
    block = {"osm": "w2", "building:part": "yes", "ele": 30, "height": 8, "roof:shape": "flat", "windows": "yes"}
    block |= {"building:material": "stone", "roof:material": "lead"}
    chimney = {"osm": "w2", "building:part": "chimney", "ele": 30, "min_height": 8, "height": 10}
    walls = [{"type": "Feature", "geometry": line, "properties": wall}]
    blocks = [
        {"type": "Feature", "geometry": {"type": "Polygon", "coordinates": [ring]}, "properties": block},
        {"type": "Feature", "geometry": {"type": "Point", "coordinates": ring[0]}, "properties": chimney},
    ]
    for name, found in (("barriers", walls), ("buildings", blocks)):
        (folder / f"{name}.geojson").write_text(json.dumps({"type": "FeatureCollection", "format": 1, "features": found}))
    usual, dark = drawn(None), drawn("dark-stone")
    assert usual["stone"] and not usual["dark-stone"] and not dark["stone"]
    assert usual["brick"] and not dark["brick"], "the chimney is built of it too"
    assert dark["dark-stone"] > usual["stone"], "the wall is in it too"
    assert dark["sash-window"] == usual["sash-window"] > 0
    among_brick = drawn("dark-stone", walls="brick")
    assert among_brick["brick"] == usual["brick"], "where most walls are brick, so are the chimneys"
    old = drawn("dark-stone", walls="brick", brick="old-brick")
    assert old["old-brick"] == usual["brick"] and not old["brick"]

    def tiled(**more):
        blocks[0]["properties"]["roof:material"] = "roof_tiles"
        (folder / "buildings.geojson").write_text(json.dumps({"type": "FeatureCollection", "format": 1, "features": blocks}))
        return drawn(None, **more)

    assert tiled()["clay-tile"] == tiled(tiles="dark-clay-tile")["dark-clay-tile"] > 0
    report = Report()
    settings = json.loads((folder / "place.json").read_text())
    settings["materials"]["stone"] = "dark-ston"
    (folder / "place.json").write_text(json.dumps(settings))
    check_stone(Place(folder), report)
    assert "The nearest are: dark-stone" in report.problems[0]
    settings["materials"] |= {"stone": "dark-stone", "brick": "old-brik", "tiles": "clay-tile"}
    (folder / "place.json").write_text(json.dumps(settings))
    check_stone(Place(folder), report)
    assert "old-brick" in report.problems[1]

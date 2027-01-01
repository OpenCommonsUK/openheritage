"""Asks the site's real Worker for addresses, with what the pipeline really publishes behind it."""

import json
import subprocess

from pipeline import downloads as d
from pipeline import contributors, history, list_photos, list_videos, things
from pipeline.place import ROOT, read
from pipeline.schema import SCHEMAS

HERE = "place/clumber-park"
WALK = {"id": "r1", "full": "The run", "km": 2.9, "parts": [[0, 0, 100, 50, 100, 80]]}
CHANGE = {"id": "pull-1", "kind": "change", "date": "2026-12-28", "title": "Add it", "url": "https://github.com/"}
CHANGE["built_using"] = {"agent": "Claude Code", "models": [{"model": "Claude Opus", "version": "5.6"}]}
# What pipeline/landscape/england.py writes beside a place's laser survey
HEIGHTS = {"product": "lidar_composite_dtm", "year": 2022, "metres": 1, "empty": 0.0, "bytes": 1092292}
POINTS = {"product": "national_lidar_programme_point_cloud", "year": 2020, "points": 1273668, "bytes": 4063396}
LASER = {"made": "2027-01-01", "crs": "EPSG:27700", "box": [489830, 510720, 490800, 511680]}
LASER |= {"files": {"ground.tif": HEIGHTS, "points-2020.laz": POINTS}, "license": "OGL-UK-3.0", "credit": "© Environment Agency"}


def address(path):
    """Where a schema is on the site."""
    return read(path)["$id"].removeprefix("https://openheritage.uk")


def _about(files):
    return files[f"{HERE}/model/place.json"]


def publish_into(folder, place):
    """What the pipeline really publishes, with Clumber Park as the only place that has a model."""
    files = {f"{HERE}/model/{path.relative_to(folder).as_posix()}": read(path) for path in d.write_downloads(folder, place)}
    walks = [WALK | {"id": walk["osm"]} for walk in place.settings["walks"]]
    (folder / "walks.json").write_text(json.dumps(walks))
    files |= {f"{HERE}/landscape/walk/{path.name}": read(path) for path in d.write_walks(folder, place)}
    files[f"{HERE}/latest.json"] = {kind: kind for kind in ("model", "landscape", "photo", "history")}
    files[f"{HERE}/history/history.json"] = history.whole(place, "0" * 40, [CHANGE])
    files["places.geojson"] = json.loads(d.every_place({"clumber-park"}))
    files["organisations.json"] = json.loads(d.every_organisation())
    files["plants.json"] = json.loads(d.every_plant())
    files["photos.json"] = list_photos.listed()
    files["videos.json"] = list_videos.listed()
    files |= {f"place/{slug}/laser/index.json": LASER | {"place": slug} for slug in ("clumber-park", "avebury")}
    there = {thing["url"].split(f"{HERE}/")[1] for thing in [*_about(files)["things"], *_about(files)["walks"]]}
    files["things.json"] = {"clumber-park": things.things(place, there)}
    files["contributors.json"] = json.loads(contributors.published([]))
    return files | {address(path).removeprefix("/"): read(path) for path in SCHEMAS.glob("*.schema.json")}


def ask(files, paths):
    """What the real Worker answers at each of these addresses."""
    subprocess.run(["node", str(ROOT / "site" / "worker" / "version.mjs")], check=True)  # the Worker is built with what this writes
    command = ["node", str(ROOT / "tests" / "answers.mjs")]
    asked = json.dumps({"files": files, "paths": [*paths]})
    return json.loads(subprocess.run(command, input=asked, capture_output=True, text=True, check=True, encoding="utf-8").stdout)

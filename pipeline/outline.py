"""Works out the ground outline of a building.

Nobody keeps an outline beside a shape, because the two would drift apart. The outline of a building with a shape is that
shape seen from above.
"""

import json
import os
from concurrent.futures import ThreadPoolExecutor

import numpy as np
from shapely import polygons, set_precision, transform, union_all
from shapely.geometry import mapping, shape

from .scene import Scene

SIX = 1e-6  # of a degree, about 10 cm, which is closer than the laser measures
GRID = 0.01  # metres. Corners closer than this are the same one
SMALLEST_HOLE = 0.5  # square metres
SIMPLER = 0.05  # metres that a line can move to save a corner


def outline(place, building):
    """A building's outline as GeoJSON, or the point where it is if nothing says more."""
    if building.id not in place.outlines:
        place.outlines[building.id] = _outline(place, building)
    return place.outlines[building.id]


def outlines(place):
    """Work out the outline of every building with a shape, on all cores. `outline` then has them ready.

    Joining the triangles of a large building takes longer than drawing it, and Shapely lets other threads run meanwhile.
    """
    shapes = [b for b in place.buildings if b.model and not (b.scan or b.on_top) and b.id not in place.outlines]
    with ThreadPoolExecutor(min(4, os.cpu_count() or 1)) as pool:
        joined = [pool.submit(_joined, _seen_from_above(place, building)) for building in shapes]
        for building, whole in zip(shapes, joined):
            place.outlines[building.id] = _on_the_map(place, whole.result()) or building.feature["geometry"]


def _outline(place, building):
    geometry = building.feature["geometry"]
    if building.scan:  # somebody else's shape, under a licence of its own, so our data only has the outline on the map
        return surveyed([part for osm in building.outlines for part in place.survey_of(osm)]) or geometry
    if building.model and not building.on_top:
        return _on_the_map(place, _joined(_seen_from_above(place, building))) or geometry
    if geometry["type"] == "Point":
        return surveyed([part for osm in building.outlines for part in place.survey_of(osm)]) or geometry
    return geometry


def surveyed(parts):
    """One outline round the blocks of a building that the laser survey measured."""
    blocks = [shape(f["geometry"]) for f in parts if f["geometry"]["type"] == "Polygon"]
    return _as_geojson(union_all(blocks)) if blocks else None


def _seen_from_above(place, building):
    """The triangles of a building without their heights, in metres from the place's origin."""
    scene = Scene(place)
    scene.building(building)
    flat = scene.mesh.arrays()[0][..., :2]
    across, along = flat[:, 1] - flat[:, 0], flat[:, 2] - flat[:, 0]
    return flat[np.abs(across[:, 0] * along[:, 1] - across[:, 1] * along[:, 0]) > 1e-6]  # walls are only lines from above


def _joined(flat):
    """One shape round all the triangles, or None if there are none."""
    if not len(flat):
        return None
    whole = union_all(polygons(flat), grid_size=GRID).simplify(SIMPLER)
    pieces = [type(piece)(piece.exterior, _large(piece.interiors)) for piece in getattr(whole, "geoms", [whole])]
    return union_all([piece for piece in pieces if piece.area > GRID])


def _on_the_map(place, whole):
    """A shape in metres as GeoJSON, or None if there is nothing of it."""
    if whole is None or whole.is_empty:
        return None
    return _as_geojson(transform(whole, lambda points: np.array(place.grid.to_lonlat(points + place.settings["origin"]))))


def _large(holes):
    return [hole for hole in holes if polygons(hole).area > SMALLEST_HOLE]


def _as_geojson(whole):
    return json.loads(json.dumps(mapping(set_precision(whole, SIX).normalize())))

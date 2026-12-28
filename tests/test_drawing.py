import json

import numpy as np
import pytest

from pipeline import schema, shapes, start
from pipeline.gltf import read_glb, write_glb
from pipeline.mesh import Mesh
from pipeline.place import PLACES, Library, Place
from pipeline.scene import Scene

WALL = {"from": [0, 0], "to": [6, 0]}
BLOCK = {"from": [0, 0], "to": [6, 4], "z": [0, 3, 5], "walls": "brick", "roof": "slate"}
ARCH = {"kind": "round", "centre": 3, "width": 1, "sill": 1, "spring": 2}
EXAMPLES = {
    "box": {"from": [0, 0, 0], "to": [6, 4, 3], "material": "brick", "windows": "brick"},
    "prism": {"outline": [[0, 0], [4, 0], [0, 4]], "z": [0, 3], "material": "stone", "top": None},
    "house": {**BLOCK, "hip": 2},
    "shed": {**BLOCK, "slope": "y"},
    "wall": {**WALL, "z": [0, 4], "material": "stone", "openings": [{"arch": ARCH, "back": "door"}]},
    "gable-end": {**WALL, "outline": [[0, 3], [6, 3], [3, 5]], "material": "stone"},
    "cone": {"at": [0, 0], "radius": [1, 0], "z": [0, 3], "sides": 8, "material": "lead"},
    "turned": {"at": [0, 0, 0], "profile": [[0.2, 0], [0.4, 0.5], [0, 1]], "sides": 8, "material": "ashlar"},
    "dome": {"at": [0, 0, 0], "radius": 2, "height": 2, "sides": 12, "material": "lead"},
    "chimney": {"at": [0, 0], "z": [4, 8]},
    "band": {**WALL, "z": [2, 2.2], "proud": 0.1, "material": "ashlar"},
    "buttress": {"at": [0, 0], "facing": 90, "height": 8, "width": 0.8, "depth": 1, "material": "stone"},
    "pinnacle": {"at": [0, 0, 8], "width": 0.5, "height": 3, "material": "stone"},
    "bar": {"from": [0, 0, 1], "to": [2, 0, 1], "width": 0.1, "material": "iron"},
    "moulding": {**WALL, "centre": 3, "spring": 2, "inner": [1, 1], "outer": [1.2, 1.2], "proud": 0.1, "material": "ashlar"},
    "hedge": {"pieces": [[0, 0, 4, 0, 0, 1.5]]},
    "boundary": {"pieces": [[0, 0, 4, 0, 0, 2]], "thickness": 0.3, "material": "brick", "coping": "ashlar"},
    "mesh": {"points": [[0, 0, 0], [1, 0, 0], [0, 1, 0]], "faces": [[0, 1, 2]], "material": "lead"},
    "shared": {"part": "bench", "at": [0, 0, 0]},
}


@pytest.mark.parametrize("name", schema.load("model")["$defs"]["part"]["properties"]["shape"]["enum"])
def test_every_shape_in_the_schema_can_be_drawn(name):
    part = {"shape": name, **EXAMPLES[name], "places": [[0, 0, 0], [20, 0, 0]]}
    model = {"sections": [{"name": "Test", "parts": [part]}]}
    assert schema.problems(model, "model") == []
    library = Library()
    mesh = Mesh([0, 0], list(library.materials))
    mesh.feature("test")
    shapes.draw(mesh, [part], library.parts)
    points = mesh.arrays()[0]
    assert len(points) and len(points) % 2 == 0 and np.isfinite(points).all()


def test_a_wall_faces_right():
    mesh = Mesh([0, 0], ["brick"])
    mesh.feature("test")
    shapes.draw(mesh, [{"shape": "wall", **WALL, "z": [0, 3], "material": "brick"}], {})
    a, b, c = mesh.arrays()[0][0]
    assert np.cross(b - a, c - a)[1] < 0


def test_glb_comes_back_the_same(tmp_path):
    place = Place(PLACES / "clumber-park")
    scene = Scene(place)
    scene.building(next(b for b in place.buildings if b.slug == "w135476274"))  # the palm house, which has glass
    write_glb(tmp_path / "model.glb", scene, scene.mesh.ids)
    before, _, materials, _ = scene.mesh.arrays()
    after = read_glb(tmp_path / "model.glb", place.library.materials)
    assert sorted(name for _, name, _ in after) == sorted(scene.materials[i] for i in materials)
    corners = np.array([points for points, _, _ in after])
    assert np.allclose(np.sort(corners.reshape(-1, 3), 0), np.sort(before.reshape(-1, 3), 0), atol=1e-3)


def test_starting_from_an_outline_matches_the_schema():
    square = [(-1.0, 53.0), (-0.9998, 53.0), (-0.9998, 53.0001), (-1.0, 53.0001)]
    nodes = [{"type": "node", "id": i, "lon": lon, "lat": lat} for i, (lon, lat) in enumerate(square)]
    way = {"type": "way", "id": 9, "nodes": [0, 1, 2, 3, 0], "tags": {"building": "yes", "building:levels": "3"}}
    _, model = start._from_outline("w9", [*nodes, way], way["tags"])
    part = json.loads(json.dumps(model))["sections"][0]["parts"][0]
    assert schema.problems(model, "model") == []
    assert part["shape"] == "house" and part["z"][1] == 9
    assert part["to"][0] - part["from"][0] == pytest.approx(13.4, abs=0.2)

import numpy as np
import pytest

from pipeline import scad, shapes, start
from pipeline.geo import BRITISH
from pipeline.gltf import read_glb, write_glb
from pipeline.mesh import Mesh
from pipeline.place import PLACES, Library, Place
from pipeline.scene import Scene
from pipeline.survey_shapes import FURNITURE

BLOCK = {"from": [0, 0], "to": [6, 4], "z": [0, 3, 5], "walls": "brick", "roof": "slate"}
MEASURED = [
    {"shape": "box", "from": [0, 0, 0], "to": [6, 4, 3], "material": "brick", "top": "lead", "windows": "brick"},
    {"shape": "prism", "outline": [[0, 0], [4, 0], [0, 4]], "z": [0, 3], "material": "stone", "top": "lead"},
    {"shape": "house", **BLOCK, "ridge": "x", "hip": 2},
    {"shape": "house", **BLOCK, "ridge": "y", "windows": "framed"},
    {"shape": "shed", **BLOCK, "slope": "y"},
    {"shape": "chimney", "at": [0, 0], "z": [4, 8]},
    {"shape": "hedge", "pieces": [[0, 0, 4, 0, 0, 1.5]]},
    {"shape": "boundary", "pieces": [[0, 0, 4, 0, 0, 2]], "thickness": 0.3, "material": "brick", "footing": 0, "coping": "ashlar"},
]


@pytest.mark.parametrize("part", MEASURED, ids=lambda part: part["shape"])
def test_every_measured_shape_can_be_drawn(part):
    mesh = Mesh([0, 0], list(Library().materials))
    mesh.feature("test")
    shapes.draw(mesh, part)
    points = mesh.arrays()[0]
    assert len(points) and np.isfinite(points).all()


def test_a_wall_faces_right():
    mesh = Mesh([0, 0], ["brick"])
    mesh.feature("test")
    mesh.wall([0, 0], [6, 0], 0, 3, "brick")
    a, b, c = mesh.arrays()[0][0]
    assert np.cross(b - a, c - a)[1] < 0


@pytest.mark.parametrize("name", sorted(set(FURNITURE.values())))
def test_every_piece_of_furniture_can_be_drawn(name):
    points = scad.draw_part(name, Library()).points
    assert len(points) and -0.3 < points[..., 2].min() < 0  # it stands a little way into the ground


def test_glb_comes_back_the_same(tmp_path):
    place = Place(PLACES / "clumber-park")
    scene = Scene(place)
    scene.building(next(b for b in place.buildings if b.slug == "palm-house"))  # it has glass
    write_glb(tmp_path / "model.glb", scene, scene.mesh.ids)
    before, _, materials, _ = scene.mesh.arrays()
    after = read_glb(tmp_path / "model.glb", place.library.materials)
    assert sorted(name for _, name, _ in after) == sorted(scene.materials[i] for i in materials)
    corners = np.array([points for points, _, _ in after])
    assert np.allclose(np.sort(corners.reshape(-1, 3), 0), np.sort(before.reshape(-1, 3), 0), atol=1e-3)


def test_starting_from_an_outline_fits_it():
    square = [(-1.0, 53.0), (-0.9998, 53.0), (-0.9998, 53.0001), (-1.0, 53.0001)]
    nodes = [{"type": "node", "id": i, "lon": lon, "lat": lat} for i, (lon, lat) in enumerate(square)]
    way = {"type": "way", "id": 9, "nodes": [0, 1, 2, 3, 0], "tags": {"building": "yes", "building:levels": "3"}}
    _, model = start._from_outline([*nodes, way], way["tags"], BRITISH)
    part = model["parts"][0]
    assert part["shape"] == "house" and part["z"][1] == 9
    assert part["to"][0] - part["from"][0] == pytest.approx(13.4, abs=0.2)

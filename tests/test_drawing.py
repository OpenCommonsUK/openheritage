import json

import numpy as np
import pytest

from pipeline import scad, shapes, start
from pipeline import scene as scene_module
from pipeline.build import write_map_model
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


def _drawn(part, plain):
    mesh = Mesh([0, 0], list(Library().materials))
    mesh.feature("test")
    mesh.plain = plain
    shapes.draw(mesh, part)
    return mesh


def test_a_plain_house_has_the_same_size_and_windows_in_far_fewer_triangles():
    house = {"shape": "house", **BLOCK, "ridge": "x", "windows": "brick"}
    (full, *_), (few, _, materials, _) = (_drawn(house, plain).arrays() for plain in (False, True))
    assert len(few) < len(full) / 5
    assert np.allclose(few.min((0, 1)), full.min((0, 1)), atol=0.2) and np.allclose(few.max((0, 1)), full.max((0, 1)), atol=0.2)
    panes = few[materials == list(Library().materials).index("sash-window")]
    assert len(panes) == 2 * 6, "two on each long side and one on each end"
    outside = panes.mean(1)
    assert ((outside[:, :2] < 0) | (outside[:, :2] > [6, 4])).any(1).all(), "in front of the walls"


def test_only_a_town_is_drawn_plainly_and_only_outside_the_core(monkeypatch):
    place = Place(PLACES / "clumber-park")
    counts = {}
    for most in (len(place.surveyed), 1):
        monkeypatch.setattr(scene_module, "TOWN", most)
        scene = Scene(place)
        for osm in place.surveyed:
            scene.surveyed(osm)
        counts[most] = np.bincount(scene.mesh.arrays()[3], minlength=len(scene.mesh.ids))
    many, few = counts.values()
    west, south, east, north = place.settings["core"]
    middles = [place.grid.to_grid(place.surveyed[osm][0]["geometry"]["coordinates"][0])[0] for osm in place.surveyed]
    inside = np.array([west + 30 < x < east - 30 and south + 30 < y < north - 30 for x, y in middles])
    assert inside.any() and (many[inside] == few[inside]).all()
    assert few.sum() < many.sum()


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


def test_a_model_shaded_smooth_stays_smooth(tmp_path):
    place = Place(PLACES / "clumber-park")
    scene = Scene(place)
    scene.mesh.feature("stone")
    scene.mesh.frame(*scene.origin, 0, 90)
    corners = np.array([[0, 0, 0], [1, 0, 0], [0, 0, 1.0]])
    facing = np.array([[-0.6, -0.8, 0], [0.6, -0.8, 0], [0, -1.0, 0]])
    scene.mesh.face(corners, "bare-rock", None, facing)
    scene.mesh.face(corners, "bare-rock")
    write_glb(tmp_path / "stone.glb", scene, ["stone"])
    curved, flat = read_glb(tmp_path / "stone.glb", place.library.materials)
    assert np.allclose(curved[3], [[0.8, -0.6, 0], [0.8, 0.6, 0], [1, 0, 0]], atol=1e-6)  # turned with the stone
    assert len(flat) == 3
    assert np.allclose(scene.mesh.uvs[:3], [[0, 0], [1, 0], [0, 1]])  # the pattern is in metres, along the way it faces


def test_the_map_is_told_which_features_are_rounded(tmp_path):
    scene = Scene(Place(PLACES / "clumber-park"))
    corners = np.array([[0, 0, 0], [1, 0, 0], [0, 0, 1.0]])
    scene.mesh.feature("wall")
    scene.mesh.face(corners, "ashlar")
    assert "rounded" not in json.loads(write_map_model(tmp_path / "built.json", scene).read_text())
    scene.mesh.feature("stone")
    scene.mesh.face(corners, "bare-rock", None, np.array([[-0.6, -0.8, 0], [0.6, -0.8, 0], [0, -1.0, 0]]))
    model = json.loads(write_map_model(tmp_path / "built.json", scene).read_text())
    assert [model["ids"][i] for i in model["rounded"]] == ["stone"]


def test_starting_from_an_outline_fits_it():
    square = [(-1.0, 53.0), (-0.9998, 53.0), (-0.9998, 53.0001), (-1.0, 53.0001)]
    nodes = [{"type": "node", "id": i, "lon": lon, "lat": lat} for i, (lon, lat) in enumerate(square)]
    way = {"type": "way", "id": 9, "nodes": [0, 1, 2, 3, 0], "tags": {"building": "yes", "building:levels": "3"}}
    _, model = start._from_outline([*nodes, way], way["tags"], BRITISH)
    part = model["parts"][0]
    assert part["shape"] == "house" and part["z"][1] == 9
    assert part["to"][0] - part["from"][0] == pytest.approx(13.4, abs=0.2)

import json
import subprocess
from itertools import pairwise

import numpy as np
import pytest

from pipeline import scad, shapes, start
from pipeline import scene as scene_module
from pipeline.build import paint, write_map_model, write_pictures
from pipeline.geo import BRITISH
from pipeline.gltf import read_glb, read_scan, write_glb
from pipeline.mesh import Mesh, flat_uv
from pipeline.place import PLACES, ROOT, Library, Place
from pipeline.scene import Scene
from pipeline.shapes import Problem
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
    {
        "shape": "boundary",
        "pieces": [[0, 0, 4, 0, 0, 2]],
        "thickness": 0.3,
        "material": "brick",
        "footing": 0,
        "coping": "ashlar",
    },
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


def test_the_pattern_goes_on_round_a_round_tower():
    angles = np.radians(np.arange(24) * 15.0)
    at = np.stack([6 * np.cos(angles), 6 * np.sin(angles)], -1)
    faces = [flat_uv(np.array([[*a, 0], [*b, 0], [*b, 5], [*a, 5]])) for a, b in pairwise([*at, at[0]])]
    jumps = [abs(b[0, 0] - a[1, 0]) for a, b in pairwise(faces)]
    assert sum(jump > 0.1 for jump in jumps) == 1  # where the two ends of it meet
    assert all(np.ptp(face[:, 0]) == pytest.approx(12 * np.sin(np.radians(7.5))) for face in faces)


def test_a_wall_that_faces_due_west_has_one_pattern():
    low, high = (flat_uv(np.array([[-9, 4, 0], [-9 + lean, 0, 0], [-9, 0, 5]], float)) for lean in (-1e-9, 1e-9))
    assert low == pytest.approx(high, abs=1e-4)


def test_many_triangles_at_once_are_drawn_as_one_at_a_time_would_be():
    points = np.random.default_rng(1).normal(size=(200, 3, 3)) * 20
    points[:40, :, 2] = 3.0  # level
    points[40:80, :, :2] = points[40:80, :1, :2] + points[40:80, :, 2:] * [0.3, 0.7]  # upright
    points[80:90, 2] = points[80:90, 1]  # nothing but a line, which isn't drawn
    points[90:100, :, 0], points[90:100, 2, 1] = -5.0, 40.0  # due west or due east
    uvs = [point[:, :2] / 7 if i % 9 == 0 else None for i, point in enumerate(points)]
    materials = ["slate" if i % 2 else "ashlar" for i in range(len(points))]
    one, many = (Mesh((100, 200), ["ashlar", "slate"]) for _ in range(2))
    for mesh in (one, many):
        mesh.feature("tower")
        mesh.frame(130, 220, 7, 33)
    for triangle in zip(points, materials, uvs):
        one.face(*triangle)
    many.triangles(points, materials, uvs)
    for a, b in zip(one.arrays(), many.arrays()):
        assert a.shape == b.shape
        np.testing.assert_allclose(a, b, atol=1e-9)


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
    for most in (1_000_000, 1):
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


def test_a_wall_that_is_drawn_by_hand_is_not_drawn_twice():
    place = Place(PLACES / "clumber-park")
    ids = lambda kind: sorted({t["osm"] for f in place.barriers if kind in (t := f["properties"]) and "osm" in t})
    (wall, other), weir = ids("barrier")[:2], ids("waterway")[0]
    place.__dict__["replaced"] = {wall, weir}
    scene = Scene(place)
    scene.barriers()
    drawn = {scene.mesh.ids[i] for i in scene.mesh.arrays()[3]}
    assert wall not in drawn and {weir, other} <= drawn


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
    assert "rounded" not in map_model(tmp_path, scene)[0]
    scene.mesh.feature("stone")
    scene.mesh.face(corners, "bare-rock", None, np.array([[-0.6, -0.8, 0], [0.6, -0.8, 0], [0, -1.0, 0]]))
    model, read = map_model(tmp_path, scene)
    assert [model["ids"][i] for i in model["rounded"]] == ["stone"]
    materials = scene.place.library.materials
    assert model["mats"] == [paint(materials[name]) for name in ("ashlar", "bare-rock")], "and only gets what is drawn"
    assert read["material"] == [0, 1]


def map_model(folder, scene):
    """The map's copy of a scene, as the map reads it: what is in the first file, and each triangle that it draws."""
    write_map_model(folder, scene)
    names, triangles = folder / "map-model.json", folder / "map-model.bin"
    run = subprocess.run(
        ["node", "--input-type=module", "-e", READS, (ROOT / "site/public/js").as_uri(), names, triangles],
        capture_output=True,
        text=True,
        timeout=60,
    )
    assert run.returncode == 0, run.stderr
    return json.loads(names.read_text(encoding="utf-8")), json.loads(run.stdout)


# What mesh.js makes of the files, on a map that is the grid itself, with its corners written out for each triangle
READS = """
import { readFileSync } from 'node:fs';
const [, js, names, triangles] = process.argv;
const { setFrame } = await import(`${js}/flat.js`);
const { mesh } = await import(`${js}/mesh.js`);
setFrame({ fu: [1, 0, 0, 0, 0], fv: [0, 1, 0, 0, 0] });
const J = JSON.parse(readFileSync(names, 'utf8'));
const { index, pos, uv, look, feature, sets } = mesh(J, new Uint8Array(readFileSync(triangles)).buffer, J.mats.map(() => [1, 1]));
const each = (values, wide, from = 0, to = wide) => Array.from(index, (c) => [...values.slice(c * wide + from, c * wide + to)]);
const firsts = (values) => values.filter((_, i) => i % 3 === 0).map(([value]) => value);
console.log(JSON.stringify({
  corners: feature.length, points: each(pos, 3), uvs: each(uv, 2), facing: each(look, 4, 0, 3),
  material: firsts(each(look, 4, 3, 4)), feature: firsts(each(feature, 1)), solid: [...sets.solid], index: [...index],
}));
"""


def test_the_map_gets_every_triangle_as_it_was_drawn(tmp_path):
    scene = Scene(Place(PLACES / "clumber-park"))
    mesh = scene.mesh
    mesh.feature("shed")
    mesh.frame(scene.origin[0] + 200, scene.origin[1] - 100, 30, 25)
    mesh.house(0, 0, 9, 6, 0, 4, 7, "brick", "slate")
    mesh.feature("tower")  # with nothing between, so that its numbers come straight after those of the shed
    mesh.frame(*scene.origin, 0, 0)
    mesh.cone(0, 0, 40, 40, 0, 90, 12, "ashlar", cap="lead")
    model, read = map_model(tmp_path, scene)
    points, uvs, materials, features = mesh.arrays()
    assert model["triangles"] == len(points) and read["feature"] == features.tolist()
    assert np.allclose(np.array(read["points"]).reshape(points.shape), points, atol=0.006), "in the same order"
    moved = np.array(read["uvs"]).reshape(uvs.shape) - uvs
    assert np.ptp(moved, axis=1).max() < 0.011, "a pattern may begin a whole number of repeats further on, but fits as it did"
    assert [model["mats"][i] for i in read["material"]] == [
        paint(scene.place.library.materials[scene.materials[i]]) for i in materials
    ]
    assert read["solid"] == read["index"], "and all of it is drawn"


def test_corners_are_shared_but_not_round_a_sharp_edge(tmp_path):
    scene = Scene(Place(PLACES / "clumber-park"))
    scene.mesh.feature("box")
    scene.mesh.frame(*scene.origin, 0, 0)
    scene.mesh.box(0, 0, 2, 3, 0, 4, "ashlar")
    _, read = map_model(tmp_path, scene)
    points = scene.mesh.arrays()[0]
    assert len(points) == 10 and read["corners"] == 5 * 4, "four corners for each side and the top"
    across = np.cross(points[:, 1] - points[:, 0], points[:, 2] - points[:, 0])
    exact = np.repeat(across / np.linalg.norm(across, axis=1, keepdims=True), 3, 0)
    assert np.allclose(np.array(read["facing"]) / 32767, exact, atol=1e-3), "so each side has light of its own"


def test_starting_from_an_outline_fits_it():
    square = [(-1.0, 53.0), (-0.9998, 53.0), (-0.9998, 53.0001), (-1.0, 53.0001)]
    nodes = [{"type": "node", "id": i, "lon": lon, "lat": lat} for i, (lon, lat) in enumerate(square)]
    way = {"type": "way", "id": 9, "nodes": [0, 1, 2, 3, 0], "tags": {"building": "yes", "building:levels": "3"}}
    _, model = start._from_outline([*nodes, way], way["tags"], BRITISH)
    part = model["parts"][0]
    assert part["shape"] == "house" and part["z"][1] == 9
    assert part["to"][0] - part["from"][0] == pytest.approx(13.4, abs=0.2)


# Stands in for the browser: a drawing that takes every order and does nothing
CANVAS = """
const getImageData = (x, y, w, h) => ({ data: new Uint8ClampedArray(4 * w * h) });
const context = new Proxy({ getImageData }, {
  get: (kept, name) => kept[name] ?? (() => ({ addColorStop() {} })),
  set: (kept, name, value) => ((kept[name] = value), true),
});
globalThis.OffscreenCanvas = class { getContext() { return context; } };
const { surfaces, repeats } = await import(process.argv[1]);
const names = JSON.parse(process.argv[2]);
surfaces(names, 8);
console.log(JSON.stringify(repeats(names)));
"""


def test_the_map_can_draw_every_material():
    """One that it can't would stop the map of every place, because each place's model lists them all."""
    names = [paint(material) for material in Library().materials.values()] + ["not-made-yet"]
    script = (ROOT / "site/public/js/paint.js").as_uri()
    run = subprocess.run(
        ["node", "--input-type=module", "-e", CANVAS, script, json.dumps(names)], capture_output=True, text=True, timeout=60
    )
    assert run.returncode == 0, run.stderr
    assert len(json.loads(run.stdout)) == len(names)


def test_a_material_without_a_pattern_is_its_colour():
    blue = {"pbrMetallicRoughness": {"baseColorFactor": [0, 0, 1, 1]}, "extras": {}}
    assert paint(blue) == "#0000ff"


def test_a_pattern_runs_on_round_a_round_wall():
    from pipeline.mesh import flat_uv

    corners = [(3 * np.cos(a), 3 * np.sin(a)) for a in np.linspace(0, np.pi / 2, 9)]
    faces = [flat_uv(np.array([(*a, 0), (*b, 0), (*b, 5), (*a, 5)])) for a, b in zip(corners, corners[1:])]
    for left, right in zip(faces, faces[1:]):
        assert left[1] == pytest.approx(right[0], abs=0.01)


def test_a_scan_keeps_its_photograph(tmp_path):
    """Its triangles are drawn with the picture that came with it, in a file apart from our own models."""
    place = Place(PLACES / "clumber-park")
    scene = Scene(place)
    corners = np.array([[[0, 0, 0], [1, 0, 0], [0, 0, 1.0]], [[1, 0, 0], [1, 0, 1], [0, 0, 1.0]]])
    uvs = np.array([[[0, 0], [1, 0], [0, 1.0]], [[1, 0], [1, 1], [0, 1.0]]])
    picture = b"\xff\xd8 a photograph"
    scene.mesh.feature("wall")
    scene.mesh.face(corners[0], "ashlar")
    scene.mesh.feature("ruin")
    scene.mesh.scan(corners, uvs, picture)
    write_glb(tmp_path / "ruin.glb", scene, ["ruin"])
    points, where, found = read_scan(tmp_path / "ruin.glb")
    assert found == picture and np.allclose(where, uvs, atol=1e-6)
    assert np.allclose(np.ptp(points.reshape(-1, 3), axis=0), [1, 0, 1])
    write_glb(tmp_path / "wall.glb", scene, ["wall"])
    assert picture not in (tmp_path / "wall.glb").read_bytes()
    with pytest.raises(Problem, match="needs one picture"):
        read_scan(tmp_path / "wall.glb")
    with pytest.raises(Problem, match="has pictures in it"):
        read_glb(tmp_path / "ruin.glb", place.library.materials)
    model, read = map_model(tmp_path, scene)
    assert model["pictures"] == ["scan-0.jpg"] and len(model["mats"]) == 1
    assert read["material"] == [0, 1, 1]  # the number after the materials is the first picture
    assert np.allclose(np.array(read["uvs"]).reshape(-1, 3, 2)[1:], uvs, atol=1e-4)
    assert [path.read_bytes() for path in write_pictures(tmp_path, scene)] == [picture]

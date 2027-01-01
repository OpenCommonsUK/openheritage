"""Draws OpenSCAD files, good and bad. A file is a program that anyone can send, so what it can't do matters most."""

import json
import re
import shutil
import threading
import time
import zipfile
from concurrent.futures import ThreadPoolExecutor
from functools import cache
from io import BytesIO
from pathlib import Path

import numpy as np
import pytest
from shapely import polygons

from pipeline import preview, scad, start
from pipeline.check import Report, check_place
from pipeline.gltf import read_glb, write_glb
from pipeline.outline import outline, outlines
from pipeline.place import PLACES, Library, Place
from pipeline.scene import Scene
from pipeline.shape_guide import OPENSCAD
from pipeline.shapes import Problem

HEAD = "use <openheritage-1.scad>\n"
LIBRARY = Library()
SHAPES = {
    "box": 'material("brick") box([0, 0, 0], [6, 4, 3]);',
    "house": 'house([0, 0], [6, 4], 3, 5, "brick", "slate"); house([9, 0], [15, 4], 3, 5, "brick", "slate", along = "y", hip = 1);',
    "lean_to": 'lean_to([0, 0], [6, 4], 3, 5, "brick", "slate", up = "-x");',
    "chimney": "chimney([0.9, 0.7], 2);",
    "stand": 'material("stone") stand([0, 0], [6, 0]) slab(0.4) square([6, 3]);',
    "slab": 'material("stone") slab(0.4, 0.1) square([6, 3]);',
    "arch": 'material("stone") for (i = [0 : 5]) translate([i * 3, 0, 0]) slab(1) arch(["flat", "round", "pointed", "segmental", "four-centred", "circle"][i], 2, 4);',
    "openings": 'openings() { material("stone") box([0, 0, 0], [6, 1, 4]); translate([3, 0, 1]) opening("round", 1, 2, fill = "door", ring = "ashlar", sill = "ashlar"); }',
    "opening": 'openings() { material("stone") box([0, 0, 0], [6, 1, 4]); translate([3, 0, 0]) opening("pointed", 2, 3, depth = 2, sides = "ashlar"); }',
    "sash_window": 'openings() { material("brick") box([0, 0, 0], [9, 1, 4]); translate([2, 0, 1]) sash_window(1, 2, sill = "ashlar", lintel = "brick", keystone = "ashlar"); translate([5, 0, 1]) sash_window(1.2, 2.2, below = [1, 1], kind = "round", fan = 5, ring = "ashlar"); }',
    "casement_window": 'openings() { material("brick") box([0, 0, 0], [6, 1, 4]); translate([3, 0, 1]) casement_window(1.8, 1.6, lights = 3, transom = 1.1, sides = "brick"); }',
    "mullioned_window": 'openings() { material("stone") box([0, 0, 0], [6, 1, 4]); translate([3, 0, 1]) mullioned_window(2.4, 2.2, lights = 3, transoms = [1.3], head = "four-centred", hood = true); }',
    "tracery_window": 'openings() { material("stone") box([0, 0, 0], [24, 1, 6]); for (i = [0 : 5]) translate([2 + i * 4, 0, 1]) tracery_window(2.4, 4, lights = 2 + i % 3, style = ["plain", "Y", "intersecting", "geometric", "reticulated", "perpendicular"][i], hood = true); }',
    "round_window": 'openings() { material("stone") box([0, 0, 0], [12, 1, 4]); for (i = [0 : 3]) translate([1.5 + i * 3, 0, 1]) round_window(1.4, bars = ["cross", "spokes", "petals", "none"][i], ring = "ashlar"); }',
    "gable": 'for (i = [0 : 2]) translate([i * 7, 0, 0]) gable(5, 3, 5.5, "brick", kind = ["straight", "stepped", "shaped"][i], finial = i == 0);',
    "bargeboards": 'for (i = [0 : 1]) translate([i * 8, 0, 0]) bargeboards(5.6, 2.8, 5.5, kind = ["plain", "scalloped"][i], post = i == 1);',
    "dormer": 'for (i = [0 : 3]) translate([i * 3, 0, 0]) dormer(1.5, 1.3, 1, kind = ["gabled", "hipped", "flat", "sloping"][i]) translate([0, 0, 0.1]) casement_window(1, 1, sides = "white-paint");',
    "bay": 'for (i = [0 : 2]) translate([i * 4, 0, 0]) bay(3, 1, 2.8, "brick", kind = ["canted", "square", "bow"][i]) translate([0, 0, 0.8]) sash_window($wide - 0.3, 1.7, panes = [1, 1], sides = "brick");',
    "porch": 'porch(2.4, 1.8, 2.4, 3.8, trim = "ashlar", coping = "ashlar"); translate([5, 0, 0]) porch(2.4, 1.5, 2.3, 3.5, walls = "timber", kind = "posts");',
    "portico": 'portico(3.4, 1.8, 3); translate([7, 0, 0]) portico(6, 2, 4, columns = 4, order = "ionic", rise = 0);',
    "pediment": 'pediment(4, 1, field = "render"); translate([6, 0, 0]) pediment(3, 0.8, kind = "curved");',
    "cornice": 'cornice([[0, 0], [6, 0], [6, 4]], 3); cornice([[10, 0], [16, 0], [16, 4], [10, 4]], 3, kind = "dentils", closed = true); cornice([[20, 0], [26, 0]], 3, kind = "brackets"); cornice([[30, 0], [36, 0]], 3, kind = "plain");',
    "corner_stones": "corner_stones(4);",
    "column": 'for (i = [0 : 3]) translate([i * 2, 0, 0]) column(3, 0.25, ["plain", "doric", "ionic", "corinthian"][i], flutes = i == 1);',
    "pilaster": 'for (i = [0 : 3]) translate([i * 2, 0, 0]) pilaster(0.5, 4, ["plain", "doric", "ionic", "corinthian"][i]);',
    "railings": 'railings([[0, 0], [3, 0], [3, 2]]); railings([[5, 0, 0], [7, 0, 1]], heads = "none"); railings([[8, 0], [10, 0]], heads = "balls");',
    "balustrade": 'balustrade([[0, 0], [5, 0], [5, 3]]); balustrade([[7, 0, 0], [10, 0, 1]], kind = "square");',
    "chimney_stack": 'chimney_stack([0.9, 0.6], 2, bands = [1], foot = 0.4); translate([3, 0, 0]) chimney_stack([1.3, 0.8], 2, cap = "moulded", trim = "ashlar", pots = [3, 2]); translate([6, 0, 0]) chimney_stack([0.6, 0.9], 2, cap = "slab", pots = 0);',
    "chimney_pot": 'for (i = [0 : 4]) translate([i, 0, 0]) chimney_pot(["round", "square", "crown", "octagonal", "cowl"][i]);',
    "tudor_chimney": 'tudor_chimney(5, 4, patterns = ["twisted", "octagonal", "ribbed", "round", "diamond"], trim = "ashlar");',
    "chimney_breast": "chimney_breast(1.8, 0.6, [2, 3], [0.9, 0.5]);",
    "buttress": 'material("stone") buttress(0.8, [[1, 3], [0.5, 6]]);',
    "ruined_wall": 'material("stone") ruined_wall([0, 0], [6, 2], 1.2, [[0, 3], [2, 4.5], [5, 1]]) translate([2, 0]) arch("pointed", 1, 2);',
    "battlements": 'material("stone") battlements([[0, 0], [6, 0], [6, 5]], 0.5, 2, 3, 3.8);',
    "tower": 'tower([for (a = [0 : 30 : 330]) 4 * [cos(a), sin(a)]], -0.5, 9, 10, 10.8, "stone", batter = [0.5, 2], string = 8);',
    "rough_stone": 'material("bare-rock") rough_stone([1.2, 0.4, 3], 7, slope = 0.5);',
    "hedge": 'hedge([[0, 0], [8, 0], [8, 5, 1]], 1, 2); hedge([[12, 0], [16, 0], [16, 4], [12, 4]], 0.6, 1, closed = true, plant = "yew-hedge");',
    "edging": "edging([[0, 0], [5, 0], [5, 2], [2, 2], [2, 5], [0, 5]]);",
    "hedge_arch": "hedge_arch(3, 1, 2.2);",
    "clipped_cone": "clipped_cone(3, 0.8);",
    "clipped_pyramid": "clipped_pyramid(3, 1);",
    "clipped_ball": "clipped_ball(0.5); translate([2, 0, 0]) clipped_ball(0.4, stem = 1);",
    "clipped_dome": "clipped_dome(1.2, 1.8);",
    "clipped_tiers": "clipped_tiers(4, 1.2);",
    "clipped_spiral": "clipped_spiral(2.5, 0.8);",
    "turned": 'material("ashlar") { turned([[0.2, 0], [0.4, 0.5], [0, 1]]); translate([2, 0, 0]) turned([[0.2, 0], [0, 1]], sides = 5); }',
    "dome": 'material("lead") dome(2, 2);',
    "pinnacle": 'material("stone") pinnacle(0.5, 3);',
    "bar": 'material("iron") bar([0, 0, 1], [2, 1, 3], 0.1);',
    "part": 'part("nave") material("stone") cube(1);',
    "material": 'material("stone") cube(1);',
    "clock_hands": 'material("stone") box([-1, 0, -1], [1, 1, 1]); clock_hands([3, 0]) { material("gold-paint") clock_hand(0.4, 0.08); material("gold-paint") clock_hand(0.7, 0.05, out = 0.05); }',
    "clock_hand": 'material("gold-paint") clock_hand(0.7, 0.05, tip = 0.02);',
}


def drawn(tmp_path, text, parts=(), wanted=None):
    path = tmp_path / "hall.scad"
    path.write_text(HEAD + text)
    return scad.draw(path, LIBRARY, parts, wanted)


def test_every_module_in_the_library_is_tried():
    source = (scad.LIBRARY / "openheritage-1.scad").read_text()
    assert set(re.findall(r"^module ([a-z]\w*)", source, re.MULTILINE)) == set(SHAPES)


@pytest.mark.parametrize("name", SHAPES)
def test_every_module_draws_something_solid(tmp_path, name):
    points = drawn(tmp_path, SHAPES[name], ["nave"] if name == "part" else ()).points
    a, b, c = points[:, 0], points[:, 1], points[:, 2]
    assert np.isfinite(points).all()
    assert np.einsum("ij,ij->i", a, np.cross(b, c)).sum() / 6 > 0  # its faces are the right way out
    edges = {}
    for triangle in points.round(4).tolist():
        for p, q in zip(triangle, triangle[1:] + triangle[:1]):
            edges[tuple(p), tuple(q)] = edges.get((tuple(p), tuple(q)), 0) + 1
    assert all(edges.get((q, p), 0) == count for (p, q), count in edges.items())  # and there are no gaps between them


def test_the_example_in_the_guide_works(tmp_path):
    example = re.search(r"```openscad\n(.*?)```", OPENSCAD, re.DOTALL)[1]
    shapes = drawn(tmp_path, example.removeprefix(HEAD), ["lodge"])
    assert {"brick", "slate", "white-paint", "window-glass", "door", "ashlar", "lead", "shadow", "clay-pot"} == set(
        shapes.materials
    )


def test_a_window_picture_fits_its_window(tmp_path):
    text = 'material("sash-window") for (x = [0, 5]) translate([x, 0, 1]) slab(0.1) arch("round", 1, 2);'
    shapes = drawn(tmp_path, text)
    front = [(p, uv) for p, _, uv in shapes.faces(LIBRARY) if np.allclose(p[:, 1], 0)]
    corners = {tuple(np.round(point, 2)): tuple(np.round(uv, 2)) for p, uvs in front for point, uv in zip(p, uvs)}
    for x in (0, 5):
        assert corners[x - 0.5, 0, 1] == (0, 0)
        assert corners[x + 0.5, 0, 1] == (1, 0)
        assert corners[x, 0, 3] == (0.5, 1)


WALL = 'material("brick") box([-3, 0, -1], [3, 1, 5]);'


@pytest.mark.parametrize(
    "window",
    [
        'sash_window(1.1, 1.8, sides = "brick")',
        'casement_window(1.2, 1.2, sides = "brick")',
        "mullioned_window(1.5, 1.4)",
        "tracery_window(2.4, 4.2)",
        'round_window(1, sides = "brick")',
    ],
)
def test_a_window_is_set_back_in_a_hole_or_sits_on_the_wall(tmp_path, window):
    def glass(text):
        shapes = drawn(tmp_path, text)
        points = shapes.points[[name in ("window-glass", "leaded-panes") for name in shapes.materials]]
        assert len(shapes.points) < 800  # a big house has dozens of them
        return points[..., 1].min()

    assert glass(f"openings() {{ {WALL} {window}; }}") > 0.05
    assert -0.05 < glass(f"{WALL} {window};") < 0


def test_every_pane_of_a_sash_has_the_whole_sky_in_it(tmp_path):
    shapes = drawn(tmp_path, f"{WALL} sash_window(1.1, 1.8);")
    corners = [tuple(uv) for _, name, uvs in shapes.faces(LIBRARY) if name == "window-glass" for uv in np.round(uvs, 3)]
    assert corners.count((0, 0)) >= 12 and corners.count((1, 1)) >= 12


def test_draws_only_the_parts_that_are_wanted(tmp_path):
    text = 'part("nave") material("stone") cube(1); part("crypt") material("shadow") translate([0, 0, -3]) cube(1);'
    assert set(drawn(tmp_path, text, ["nave", "crypt"]).parts) == {"nave", "crypt"}
    only = drawn(tmp_path, text, ["nave", "crypt"], ["nave"])
    assert set(only.parts) == {"nave"} and set(only.materials) == {"stone"}


@pytest.mark.parametrize(
    "text, words",
    [
        ('material("ashler") cube(1);', 'line 2: there is no material called "ashler". The nearest are: ashlar'),
        ('material("stone")\n  cube(wide);', 'line 3: Ignoring unknown variable "wide"'),
        ('material("stone") cub(1);', "line 2: Ignoring unknown module 'cub'"),
        ('material("stone") cube(1', "isn't valid OpenSCAD"),
        ("cube(1);", "has faces with no material"),
        ('difference() { material("stone") cube(2); cube(1); }', "anything taken away with difference() too"),
        ('color("red") cube(1);', "uses color(). Use material() instead"),
        ('material("stone") material("brick") cube(1);', "Put them side by side"),
        ('part("nave") material("stone") cube(1);', "has a part called 'nave', which isn't among the 'parts'"),
        ('material("stone") box([1, 1, 1], [0, 0, 0]);', "the second corner must be larger"),
        ('material("stone") slab(1) arch("ogee", 1, 2);', '"ogee" isn\'t a kind of arch'),
        ('material("stone") arch("round", 2, 0.5);', "has no room for its curve"),
        ("sash_window(1, 2, fan = 3);", 'can only have a `fan` in a "round" head'),
        ('openings() { material("brick") box([-2, 0, 0], [2, 1, 4]); sash_window(1, 2); }', "needs `sides`"),
        ('tracery_window(2, 4, style = "rococo");', '"rococo" isn\'t a style of tracery'),
        ('column(3, 0.2, "tuscan");', '"tuscan" isn\'t an order'),
        ("", "draws nothing"),
    ],
)
def test_mistakes_are_explained(tmp_path, text, words):
    with pytest.raises(Problem, match=re.escape(words)):
        drawn(tmp_path, text)


@pytest.mark.parametrize("text", ['surface("{}");', 'import("{}");', "include <{}>\ncube(1);", "use <{}>\ncube(1);"])
def test_a_file_cannot_read_this_computer(tmp_path, text):
    secret = tmp_path / "secret.scad"
    secret.write_text("cube(1);")
    with pytest.raises(Problem, match="[Cc]an't (open|find)|couldn't be opened|Unsupported file format"):
        drawn(tmp_path, 'material("stone") ' + text.format(secret))


def test_a_file_cannot_run_for_ever(tmp_path, monkeypatch):
    monkeypatch.setattr(scad, "LONGEST", 3)
    with pytest.raises(Problem, match="takes more than 3 seconds"):
        drawn(tmp_path, 'function f(n) = n < 2 ? n : f(n - 1) + f(n - 2); material("stone") cube(f(60));')


def test_a_different_openscad_is_refused(tmp_path, monkeypatch):
    folder = tmp_path / f"openscad-{scad.VERSION}"
    folder.mkdir()
    for name in ("openscad.mjs", "openscad.wasm"):
        (folder / name).write_text("something else")
    monkeypatch.setattr(scad, "TOOLS", tmp_path)
    with pytest.raises(Problem, match="isn't the version that we use"):
        scad._openscad.__wrapped__()


def test_openscad_is_downloaded_once_when_buildings_are_drawn_together(tmp_path, monkeypatch):
    data, asked = BytesIO(), []
    with zipfile.ZipFile(data, "w") as archive:
        for name in scad.FILES:
            archive.writestr(name, name)

    def answer(*_, **__):
        asked.append(1)
        time.sleep(0.05)
        return BytesIO(data.getvalue())

    monkeypatch.setattr(scad, "TOOLS", tmp_path)
    monkeypatch.setattr(scad, "_check_download", lambda *_: None)
    monkeypatch.setattr(scad.urllib.request, "urlopen", answer)
    monkeypatch.setattr(scad, "_openscad", cache(scad._openscad.__wrapped__))
    with ThreadPoolExecutor(4) as pool:
        assert len(set(pool.map(lambda _: scad.openscad(), range(4)))) == 1
    assert len(asked) == 1


def test_two_buildings_can_draw_the_same_neighbour_at_the_same_moment(tmp_path, monkeypatch):
    both, move = threading.Barrier(2, timeout=60), Path.replace

    def together(self, target):
        both.wait()  # until each has written what it drew
        return move(self, target)

    monkeypatch.setattr(scad, "DRAWN", tmp_path / "shapes")
    monkeypatch.setattr(Path, "replace", together)
    path = tmp_path / "hall.scad"
    path.write_text(HEAD + SHAPES["box"])
    with ThreadPoolExecutor(2) as pool:
        first, second = pool.map(lambda _: scad.draw(path, LIBRARY), range(2))
    assert len(first.points) == len(second.points) > 0
    assert [file.suffix for file in (tmp_path / "shapes").iterdir()] == [".json"]


def test_two_places_can_download_openscad_at_the_same_moment(tmp_path, monkeypatch):
    data = BytesIO()
    with zipfile.ZipFile(data, "w") as archive:
        for name in scad.FILES:
            archive.writestr(name, name)
    folder = tmp_path / f"openscad-{scad.VERSION}"

    def answer(*_, **__):  # the other one finishes while this one is still downloading
        folder.mkdir()
        (folder / "scad.txt").write_text("there already")
        return BytesIO(data.getvalue())

    monkeypatch.setattr(scad, "TOOLS", tmp_path)
    monkeypatch.setattr(scad, "_check_download", lambda *_: None)
    monkeypatch.setattr(scad.urllib.request, "urlopen", answer)
    assert scad._openscad.__wrapped__() == folder
    assert [each.name for each in tmp_path.iterdir()] == [folder.name], "and nothing half finished stays"


# In a place


@pytest.fixture
def folder(tmp_path):
    """Clumber Park with only a hall in it, which has a cellar and a wing that has gone."""
    copy = tmp_path / "clumber-park"
    (copy / "buildings").mkdir(parents=True)
    for name in ("place.json", "datapackage.json", "photos.csv"):
        shutil.copy(PLACES / "clumber-park" / name, copy / name)
    settings = json.loads((copy / "place.json").read_text())
    settings.pop("guide")  # it lists everything else too
    (copy / "place.json").write_text(json.dumps(settings))
    boxes = {"hall": "[0, 0, -0.5], [8, 5, 4]", "wing": "[8, 0, -0.5], [12, 5, 4]", "cellar": "[1, 1, -4], [7, 4, -1]"}
    (copy / "buildings/hall.scad").write_text(
        HEAD + "".join(f'part("{name}") material("stone") box({box});\n' for name, box in boxes.items())
    )
    properties = {"name": "Hall", "ele": 30, "how": "Measured."}
    laser = {"basis": "measured", "sources": ["environment-agency-lidar"]}
    properties["evidence"] = {name: laser for name in ("position", "outline", "heights", "details")}
    measured = {"outline": laser}
    parts = [
        {"id": "hall", "name": "Hall", "evidence": measured},
        {"id": "wing", "name": "Wing", "start_date": "1700~", "end_date": "1820", "end": "demolished"},
        {"id": "cellar", "name": "Cellar", "where": "underground", "evidence": {"outline": {"basis": "guess"}}},
    ]
    geometry = {"type": "Point", "coordinates": [-1.06, 53.265]}
    top = {"type": "Feature", "format": 2, "id": "hall", "geometry": geometry, "properties": properties}
    (copy / "buildings/hall.geojson").write_text(json.dumps({**top, "model": {"file": "hall.scad", "parts": parts}}))
    return copy


def problems(folder):
    report = Report()
    check_place(folder, report)
    return "\n".join(report.problems)


def width(place, parts=None):
    scene = Scene(place)
    scene.building(place.buildings[0], parts)
    points = scene.mesh.arrays()[0].reshape(-1, 3)
    return np.ptp(points[:, 0]).round(2), points[:, 2].min().round(2)


def test_only_what_a_visitor_would_see_is_drawn(folder):
    assert problems(folder) == ""
    place = Place(folder)
    assert width(place) == (8, 26)  # with the cellar, which the map keeps apart
    assert width(place, ["hall", "wing"]) == (12, 29.5)
    assert width(place, ["cellar"]) == (6, 26)
    assert place.buildings[0].rooms == ["cellar"]
    assert len(scad.draw(place.buildings[0].shape, LIBRARY, place.buildings[0].parts, []).points) == 0


def test_a_room_faces_whoever_is_in_it(folder):
    scene = Scene(Place(folder))
    scene.building(scene.place.buildings[0])
    points, _, _, features = scene.mesh.arrays()

    def volume(name):
        a, b, c = (points[features == scene.mesh.ids.index(name)] - points.mean((0, 1))).transpose(1, 0, 2)
        return (a * np.cross(b, c)).sum() / 6

    assert volume("hall") == pytest.approx(8 * 5 * 4.5)
    assert volume("inside-hall") == pytest.approx(-6 * 3 * 3)


@pytest.mark.parametrize(
    "edit, words",
    [
        (lambda parts: parts.pop(), "has a part called 'cellar', which isn't among the 'parts' in the building file"),
        (lambda parts: parts.append({"id": "loft", "name": "Loft"}), 'has no part("loft"), which the building file lists'),
        (lambda parts: parts.append(parts[0]), "two parts have the id 'hall'"),
        (lambda parts: parts[0].pop("name"), "part hall: needs 'name'"),
        (lambda parts: parts[0].update(evidence={"heights": {"basis": "measured"}}), "heights: needs 'sources'"),
        (lambda parts: parts[0].update(evidence={"heights": {"basis": "seen"}}), "'seen' isn't one of the choices"),
        (lambda parts: parts[0]["evidence"]["outline"].update(sources=["a-book"]), "source 'a-book' isn't in this place's"),
        (lambda parts: parts[1].update(description="From Google Earth"), "mentions 'Google', which is copyright"),
    ],
)
def test_mistakes_in_parts(folder, edit, words):
    path = folder / "buildings/hall.geojson"
    feature = json.loads(path.read_text())
    edit(feature["model"]["parts"])
    path.write_text(json.dumps(feature))
    assert words in problems(folder)


def test_a_shape_that_nothing_uses_is_noticed(folder):
    (folder / "buildings/hall.scad").rename(folder / "buildings/barn.scad")
    found = problems(folder)
    assert "barn.scad: isn't used" in found
    (folder / "buildings/barn.scad").unlink()
    assert "hall.scad: is named in the building file but isn't there" in problems(folder)


def test_a_glb_can_have_parts_too(folder, tmp_path):
    place = Place(folder)
    scene = Scene(place)
    for part in ("hall", "cellar"):
        scene.building(place.buildings[0], [part])
        scene.mesh.ids[-1] = part
    write_glb(tmp_path / "hall.glb", scene, ["hall", "cellar"])
    materials = place.library.materials
    whole = read_glb(tmp_path / "hall.glb", materials, ["hall", "cellar"])
    assert len(read_glb(tmp_path / "hall.glb", materials, ["hall", "cellar"], ["hall"])) == len(whole) / 2
    with pytest.raises(Problem, match="no object called 'wing'"):
        read_glb(tmp_path / "hall.glb", materials, ["hall", "cellar", "wing"])
    with pytest.raises(Problem, match="aren't in a part"):
        read_glb(tmp_path / "hall.glb", materials, ["hall"])


def test_a_started_building_matches_its_survey(tmp_path):
    place = Place(PLACES / "clumber-park")
    osm = "w135444349"  # it has gables, hips, lean-tos, flat roofs and chimneys
    zero, ground, model = start._from_survey(place.surveyed[osm], place.grid)
    points = drawn(tmp_path, start._as_openscad("Workshops", model["parts"])).points.reshape(-1, 3)
    scene = Scene(place)
    scene.surveyed(osm)
    measured = scene.mesh.arrays()[0][..., 2] - ground
    assert points[:, 2].max() == pytest.approx(measured.max(), abs=0.1)
    assert points[:, 2].min() == pytest.approx(measured.min(), abs=0.1)


def test_previews_find_what_uses_a_material(folder):
    words = preview._words_of(Place(folder).buildings[0])
    assert {"stone", "hall", ".scad", "openheritage-1"} <= words


def test_the_outline_is_the_shape_from_above(folder):
    """A courtyard stays open, and a part that isn't there any more isn't in it."""
    text = 'part("hall") material("brick") difference() { box([0, 0, 0], [20, 10, 3]); box([5, 3, -1], [15, 7, 4]); }'
    (folder / "buildings/hall.scad").write_text(HEAD + text + 'part("shed") material("brick") box([30, 0, 0], [40, 10, 3]);')
    path = folder / "buildings/hall.geojson"
    feature = json.loads(path.read_text())
    gone = {"id": "shed", "name": "Shed", "end_date": "1900", "end": "demolished"}
    feature["model"]["parts"] = [{"id": "hall", "name": "Hall"}, gone]
    path.write_text(json.dumps(feature))
    place = Place(folder)
    found = outline(place, next(b for b in place.buildings if b.id == "hall"))
    assert found["type"] == "Polygon"
    rings = [np.array(place.grid.to_grid(np.array(ring))) for ring in found["coordinates"]]
    assert [polygons(ring).area for ring in rings] == pytest.approx([200, 40], abs=4)


def test_every_outline_at_once_is_the_same_as_one_at_a_time():
    one, all_of_them = Place(PLACES / "merkland-cross"), Place(PLACES / "merkland-cross")
    outlines(all_of_them)
    assert all_of_them.outlines
    assert all_of_them.outlines == {name: outline(one, next(b for b in one.buildings if b.id == name)) for name in all_of_them.outlines}


def test_a_mesh_of_triangles_is_read_as_one_with_other_faces_is():
    """OFF files nearly always have only triangles with a colour, and those are read in a faster way."""
    corners = "0 0 0\n1 0 0\n1 1 0\n0 1 0"
    points, colours = scad._triangles(f"OFF 4 2 0\n{corners}\n3 0 1 2 1 0 77\n3 0 2 3 1 0 77\n")
    others = scad._triangles(f"OFF\n4 1 0\n{corners}\n4 0 1 2 3 1 0 77\n")
    np.testing.assert_array_equal(points, others[0])
    np.testing.assert_array_equal(colours, others[1])
    assert (scad._triangles(f"OFF 4 1 0\n{corners}\n3 0 1 2\n")[1] == scad.UNPAINTED).all()


# OpenSCAD 2025.03.25 painted all of this wall with one of the two.
def test_two_materials_in_one_flat_wall_keep_their_pattern(tmp_path):
    cross = "for (a = [0, 90]) rotate(a) square([4, 1], center = true);"
    wall = f"box([-3, 0, -3], [3, 1, 3]); translate([0, 2, 0]) rotate([90, 0, 0]) linear_extrude(3) {cross}"
    shapes = drawn(tmp_path, f'material("stone") difference() {{ {wall} }} material("brick") intersection() {{ {wall} }}')
    a, b, c = shapes.points[:, 0], shapes.points[:, 1], shapes.points[:, 2]
    size = np.linalg.norm(np.cross(b - a, c - a), axis=1) / 2
    front = np.abs(shapes.points[:, :, 1]).max(1) < 1e-6
    of = np.array(shapes.materials)
    assert size[front & (of == "brick")].sum() == pytest.approx(7)
    assert size[front & (of == "stone")].sum() == pytest.approx(29)


def test_it_never_waits_for_node_to_close(monkeypatch, tmp_path):
    """Node waits for its other thread as it closes, and once in thousands of times the two wait for each other for ever."""
    monkeypatch.setattr(scad, "DRAWN", tmp_path)
    run, ended = scad.subprocess.run, []

    def watched(command, **options):
        done = run(command, **options)
        ended.append(done.returncode)
        return done

    scad.node()
    monkeypatch.setattr(scad.subprocess, "run", watched)
    assert scad._run({"/a.scad": "cube(1);"}, "/a.scad")[0]
    assert ended == [-9]  # stopped, not closed

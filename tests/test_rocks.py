"""Rocks and cliffs: where the stones are, how high they are, what is bare rock, and mistakes in rocks.geojson."""

import base64
import json
import shutil
from types import SimpleNamespace

import numpy as np
import pytest
from PIL import Image
from scipy.spatial import Voronoi, cKDTree
from shapely import transform
from shapely.geometry import box, mapping

from pipeline.check import Report, check_place
from pipeline.landscape import cliffs, faces, rocks
from pipeline.landscape.tiles import UNDER_ROCKS, _under_rocks
from pipeline.place import PLACES, ROOT, Place

HERE = [462500, 374500]  # in the middle of Clumber Park


def test_stones_are_as_wide_as_they_should_be():
    x, y, rock = rocks.middles([(box(100, 200, 130, 220), 0.5)], 0.5)
    each = 30 * 20 / len(x)
    assert each == pytest.approx(0.5**2 * 0.75**0.5, rel=0.03), "the area of a hexagon that is half a metre across"
    assert (x.min(), y.min()) > (100, 200) and (x.max(), y.max()) < (130, 220) and not rock.any()


def test_stones_have_as_many_sides_as_real_ones():
    x, y, _ = rocks.middles([(box(0, 0, 60, 60), 0.45)], 0.45)
    drawn = Voronoi(np.c_[x, y])
    ends = drawn.vertices[np.array(drawn.ridge_vertices)]
    long = np.hypot(*(ends[:, 0] - ends[:, 1]).T) > 0.012  # the map leaves out shorter sides than this
    sides = np.bincount(drawn.ridge_points[long].ravel(), minlength=len(x))
    sides = sides[(x > 2) & (x < 58) & (y > 2) & (y < 58)]
    for number, counted in {4: 3.5, 5: 24.8, 6: 50.5, 7: 19.2, 8: 2.0}.items():  # Sosman 1916, table I
        assert 100 * (sides == number).mean() == pytest.approx(counted, abs=2.5), f"stones with {number} sides"


def test_a_stone_shares_most_of_its_colour(tmp_path):
    x, y, _ = rocks.middles([(box(2, 2, 18, 18), 0.5)], 0.5)
    picture = np.full((3, 40, 40), 100, "u1")
    picture[:, 20, 20] = 250  # somebody in a white coat
    np.save(tmp_path / "core-plain.npy", picture)
    colours = rocks._colours(SimpleNamespace(work=tmp_path, core=[0, 0, 20, 20]), x, y)
    assert colours.shape == (len(x), 3)
    assert 100 < colours.max() < 145 and np.median(colours) == pytest.approx(100, abs=1)


def test_changing_an_outline_leaves_the_other_stones():
    small, large = (set(zip(*rocks.middles([(box(100, 200, right, 220), 0.5)], 0.5)[:2])) for right in (110, 130))
    assert small < large


def test_the_first_rock_has_the_stones_where_two_overlap():
    first, second, other = box(0, 0, 10, 10), box(5, 0, 20, 10), box(0, 0, 9, 9)
    x, _, rock = rocks.middles([(first, 0.5), (second, 0.5), (other, 1)], 0.5)
    assert (rock[x < 10] == 0).all() and (rock[x > 10] == 1).all()


def test_a_stone_is_as_high_as_the_middle_point_on_it():
    stones = np.array([[0, 0], [1, 0], [2, 0], [9, 9]])
    points = np.array([[0, 0], [0.1, 0], [0, 0.1], [2, 0.1], [50, 50]])
    height = rocks.heights(stones, points, [3, 90, 4, 6, 70])
    assert height[0] == 4, "a bird over the stone makes no difference"
    assert height[2] == 6
    assert height[1] == 5, "no point is on it, so it is between the two beside it"
    assert np.isnan(height[3]), "nothing is near it"
    assert np.isnan(rocks.heights(stones, np.empty((0, 2)), [])).all()


def test_the_map_can_put_every_stone_back():
    x, y, rock = rocks.middles([(box(105, 193, 150, 230), 0.5)], 0.5)
    height, colours = x / 10 - 12, np.c_[x, y, x] % 256
    packed = rocks.packed([100, 200], x, y, height, rock, colours)
    read = {name: np.frombuffer(base64.b64decode(packed[name]), kind) for name, kind in (("at", "<u2"), ("height", "<i2"))}
    found = []
    for square, first, count in packed["squares"]:
        corner = [packed["west"] + square % packed["cols"] * rocks.CELL, packed["south"] + square // packed["cols"] * rocks.CELL]
        found.append(read["at"].reshape(-1, 2)[first : first + count] / 1000 + corner)
    found = np.concatenate(found) + [100, 200]
    assert len(found) == packed["n"] == len(x)
    far, which = cKDTree(np.c_[x, y]).query(found)
    assert far.max() < 0.001 and len(set(which)) == len(x)
    assert np.abs(read["height"] / 100 - (found[:, 0] / 10 - 12)).max() < 0.02


def test_the_ground_is_kept_below_the_stones():
    ground = np.full((40, 40), 2.0)
    rock = np.zeros((40, 40), bool)
    rock[10:30, 10:30] = True
    ground[rock] = 9
    ground[15, 15] = 1  # a gap between the columns, down to the sea
    under = _under_rocks(ground, rock)
    assert (under[~rock] <= 2).all() and (under[rock] <= 2).all()
    assert under[15, 15] <= 1 - UNDER_ROCKS
    assert (under[0:8] == 2).all(), "nothing changes away from the rock"


@pytest.fixture
def cliff():
    """A cliff 40 m high along the middle of a place, with an outline round the western half of it."""
    grid = SimpleNamespace(to_grid=lambda at: at)
    outline = mapping(box(1000, 2000, 1100, 2200))
    place = SimpleNamespace(grid=grid, rocks=[{"geometry": outline, "properties": {"kind": "cliff", "rock": "chalk"}}])
    ground = np.repeat(np.interp(np.arange(200), [90, 110], [60, 20])[:, None], 200, 1).astype("f4")
    return SimpleNamespace(place=place, ground=ground, box=[1000, 2000, 1200, 2200])


def test_only_steep_ground_in_the_outline_is_bare_rock(cliff):
    bare = cliffs.bare(cliff.place, cliff.ground, cliff.box, 1)
    assert bare[100, 50] > 0.9, "the face"
    assert bare[80, 50] < 0.01 and bare[120, 50] < 0.01, "the ground above and below"
    assert bare[100, 150] < 0.01, "the same face, outside the outline"
    grass = np.zeros((3, 200, 200), "f4") + np.array([0.2, 0.5, 0.2], "f4")[:, None, None]
    painted = cliffs.paint(cliff.place, grass, cliff.ground, cliff.box, 1)
    assert painted[0, 100, 50] > 0.7 and painted[0, 100, 150] == pytest.approx(0.2)


def test_a_band_of_another_rock_goes_before_the_cliff_that_it_is_in(cliff):
    band = {"geometry": mapping(box(1000, 2000, 1050, 2200)), "properties": {"kind": "cliff", "rock": "basalt"}}
    cliff.place.rocks.insert(0, band)
    whose = cliffs.whose(cliff.place, cliff.box, 1)
    assert (whose[100, 20], whose[100, 80], whose[100, 150]) == (0, 1, -1)
    assert cliffs.columnar(cliff.place, cliff.box, 1)[100, [20, 80, 150]]== pytest.approx([0.5, 0.1, 0]), "chalk has layers"
    cliff.place.rocks[1]["properties"]["rock"] = "residualMaterial"
    assert cliffs.columnar(cliff.place, cliff.box, 1)[100, 80] == 0, "and what is left of weathered rock has neither"
    cliff.place.rocks[1]["properties"]["rock"] = "chalk"
    band["properties"]["width"] = 0.5
    assert cliffs.columnar(cliff.place, cliff.box, 1)[100, 20] == 1, "and here it is nothing else"
    painted = cliffs.paint(cliff.place, np.full((3, 200, 200), 0.5, "f4"), cliff.ground, cliff.box, 1)
    assert painted[0, 100, 20] < 0.4 and painted[0, 100, 80] > 0.7


def test_a_cliff_can_have_a_colour_of_its_own(cliff):
    cliff.place.rocks[0]["properties"] |= {"rock": "mudstone", "colour": "#ff0000"}
    red, green, blue = cliffs.paint(cliff.place, np.full((3, 200, 200), 0.5, "f4"), cliff.ground, cliff.box, 1)[:, 100, 50]
    assert red > 0.8 and green < 0.2 and blue < 0.2


def test_bare_soil_on_a_cliff_takes_its_colour_and_grass_does_not(cliff):
    picture = np.zeros((3, 200, 200), "f4") + np.array([0.9, 0.9, 0.8], "f4")[:, None, None]  # as a satellite sees a sunny cliff
    picture[:, :, :40] = np.array([0.3, 0.5, 0.3])[:, None, None]
    assert (cliffs.soil(cliff.place, picture, cliff.box, 1) == picture).all(), "the usual colour of a rock is only a guess"
    cliff.place.rocks[0]["properties"] |= {"rock": "mudstone", "colour": "#aa4422"}
    after = cliffs.soil(cliff.place, picture, cliff.box, 1)
    assert after[2, 60, 70] < 0.3 and after[0, 60, 70] > 0.6, "bare soil, though it isn't steep"
    assert np.allclose(after[:, 60, 20], picture[:, 60, 20], atol=0.01), "grass"
    assert np.allclose(after[:, 60, 150], picture[:, 60, 150], atol=0.01), "outside the outline"


def test_hard_limestone_is_in_blocks_and_has_no_soil_of_its_colour(cliff):
    cliff.place.rocks[0]["properties"] |= {"rock": "limestone", "colour": "#a3a19b"}
    assert cliffs.columnar(cliff.place, cliff.box, 1)[100, 50] == pytest.approx(0.3)
    picture = np.zeros((3, 200, 200), "f4") + np.array([0.9, 0.9, 0.8], "f4")[:, None, None]
    assert (cliffs.soil(cliff.place, picture, cliff.box, 1) == picture).all(), "thin grass on it isn't painted as rock"


def test_which_way_is_up_from_beds_that_slope():
    assert cliffs.upright(0, 90) == [0, 0, 1]
    assert cliffs.upright(90, 90) == pytest.approx([1, 0, 0], abs=1e-4)
    assert cliffs.upright(20, 180) == pytest.approx([0, -0.342, 0.9397], abs=1e-4), "they rise to the north, so this leans south"


def _survey(heights, box, classes=1, returns=1):
    """Points every 40 cm on ground whose height at an x and y is `heights`."""
    x, y = (each.ravel() for each in np.meshgrid(np.arange(box[0] + 0.2, box[2], 0.4), np.arange(box[1] + 0.2, box[3], 0.4)))
    ones = np.ones_like(x)
    return np.stack([x, y, heights(x, y), ones * classes, ones, ones * returns], -1)


def test_a_pinnacle_that_the_survey_took_off_is_put_back(cliff):
    def rock(x, y):  # the same cliff, with a pillar 10 m across and 25 m high standing at its foot
        slope = np.interp(2199.5 - y, [90, 110], [60, 20])
        return np.where((abs(x - 1050) < 5) & (abs(y - 2086) < 5), 45, slope)

    points = _survey(rock, cliff.box)
    ground, share = faces.read(cliff.ground, cliff.box, [points])
    top = round((2200 - 2087) / faces.SIZE), round(50 / faces.SIZE)
    assert cliff.ground[113, 50] == 20 and ground[top] == pytest.approx(45, abs=0.5) and share[top] == 1
    assert ground[top[0], 300] == pytest.approx(20, abs=0.1) and share[top[0], 300] == 0, "the rest is as it was"
    assert ground[20, 100] == 60, "and so is level ground"


def test_a_tree_or_a_building_by_a_cliff_is_not_rock(cliff):
    def tall(x, y):
        slope = np.interp(2199.5 - y, [90, 110], [60, 20])
        return np.where((abs(x - 1050) < 5) & (abs(y - 2086) < 5), 45, slope)

    building = _survey(tall, cliff.box)
    building[building[:, 2] == 45, 3] = faces.BUILDING
    tree = _survey(tall, cliff.box)
    crown = tree[:, 2] == 45
    tree[crown, 2] += np.random.default_rng(1).uniform(-8, 3, crown.sum())
    tree[crown, 5] = np.random.default_rng(2).integers(1, 4, crown.sum())  # some of a pulse goes on through the leaves
    for points in (building, tree):
        ground, share = faces.read(cliff.ground, cliff.box, [points])
        assert ground[226, 100] == pytest.approx(20, abs=0.5) and share[226, 100] < 0.1


def test_a_row_of_columns_can_stop_below_broken_rock(cliff):
    cliff.place.rocks[0]["properties"] |= {"rock": "basalt", "width": 0.7}
    assert (cliffs.tops(cliff.place, cliff.ground, cliff.box, 1) == cliffs.REACH).all(), "they go all the way up"
    cliff.place.rocks[0]["properties"]["height"] = 12
    below = cliffs.tops(cliff.place, cliff.ground, cliff.box, 1)[:, 50]
    foot = cliff.ground[cliffs.bare(cliff.place, cliff.ground, cliff.box, 1)[:, 50] > 0.5, 50].min()
    assert below == pytest.approx(foot + 12 - cliff.ground[:, 50]) and below[95] < 0 < below[108]


def test_every_rock_has_a_colour():
    schema = json.loads((ROOT / "schemas/rocks.schema.json").read_text())
    rock = schema["properties"]["features"]["items"]["properties"]["properties"]["properties"]["rock"]
    assert set(rock["enum"]) == set(cliffs.COLOURS)


def test_the_map_can_put_a_cliff_back(cliff):
    bare = cliffs.bare(cliff.place, cliff.ground, cliff.box, 1)
    found = cliffs.heights(cliff.box, cliff.ground, bare)
    x, y, height, _, north, _, drawn = found
    stone, earth = np.full((3, 200, 200), 90, "u1"), np.full((3, 200, 200), 30, "u1")
    packed = cliffs.packed(
        cliff.box, [1100, 2100], *found, cliffs.columnar(cliff.place, cliff.box, 1), np.full((200, 200), 9), 0.7, stone, earth
    )
    assert set(base64.b64decode(packed["colour"])) == {90} and set(base64.b64decode(packed["earth"])) == {30}
    at = np.frombuffer(base64.b64decode(packed["at"]), "u1").reshape(-1, 2)
    high = packed["low"] + np.frombuffer(base64.b64decode(packed["height"]), "<u2") / 100
    back = np.full(drawn.shape, np.nan)
    for left, up, first, count in packed["squares"]:
        column, row = at[first : first + count].T.astype(int)
        assert column.max() <= packed["square"] and row.max() <= packed["square"]
        back[row - up, column + left] = high[first : first + count]
    assert (~np.isnan(back) == drawn).all() and np.abs(back - height)[drawn].max() < 0.01
    assert (x[0, 0], y[0, 0]) == (packed["west"] + 1100, packed["north"] + 2100)
    assert north[100, 50] < -1, "it faces south"


def test_a_cliff_runs_on_past_the_edge_of_the_place(cliff, tmp_path):
    cliff.place.rocks[0]["geometry"] = mapping(box(1100, 2000, 1198, 2200))  # drawn by hand, so not quite to the edge
    job = SimpleNamespace(place=cliff.place, extent=cliff.box, origin=[1100, 2100], work=tmp_path, out=tmp_path)
    around = np.full((343, 343), 900, "u2")  # flat, and 40 m high
    Image.fromarray(np.dstack([around >> 8, around & 255, around * 0]).astype("u1")).save(tmp_path / "ground-around.png")
    np.savez(tmp_path / "laser.npz", ground=cliff.ground)
    np.savez(tmp_path / "cliffs.npz", stone=np.full((3, 200, 200), 90, "u1"), earth=np.full((3, 200, 200), 30, "u1"))
    cliffs.write(job)
    packed = json.loads((tmp_path / "cliffs.json").read_text())
    rock, at = (np.frombuffer(base64.b64decode(packed[name]), "u1") for name in ("rock", "at"))
    height = packed["low"] + np.frombuffer(base64.b64decode(packed["height"]), "<u2") / 100
    left = np.concatenate([np.full(count, left) for left, _, _, count in packed["squares"]])
    east = packed["west"] + 1100 + left + at[::2]
    assert (rock[(abs(east - 1190) < 1)].max(), rock[abs(east - 1210) < 1].max()) == (255, 255), "on both sides of the edge"
    assert np.ptp(height[abs(east - 1210) < 1]) > 25 and east.max() < 1350 and rock[east > 1300].max(initial=0) == 0
    assert east.min() > 1090, "nothing outside the other side of the outline"


def test_the_map_joins_the_ground_as_far_out_as_the_cliffs_run_on():
    assert f"const JOIN = {cliffs.JOIN};" in (ROOT / "site/public/js/terrain.js").read_text()


@pytest.fixture
def folder(tmp_path):
    """Clumber Park with a good rock in it, which it doesn't have."""
    folder = tmp_path / "clumber-park"
    folder.mkdir()
    for name in ("place.json", "datapackage.json"):
        shutil.copy(PLACES / "clumber-park" / name, folder / name)
    settings = json.loads((folder / "place.json").read_text())
    del settings["guide"]  # it lists what isn't in this copy
    (folder / "place.json").write_text(json.dumps(settings))
    known = {name: {"basis": "typical"} for name in ("heights", "rock", "width")}
    outline = {"basis": "measured", "sources": ["environment-agency-lidar"]}
    write(folder, {
        "type": "FeatureCollection",
        "format": 1,
        "how": "Made up, to test with.",
        "evidence": {"outline": outline, **known},
        "features": [rock("the-rock", HERE), rock("other-rock", [HERE[0] + 50, HERE[1]])],
    })  # fmt: skip
    return folder


def rock(name, at):
    outline = transform(box(at[0], at[1], at[0] + 20, at[1] + 20), Place(PLACES / "clumber-park").grid.to_lonlat)
    tags = {"kind": "columns", "rock": "basalt", "width": 0.5}
    return {"type": "Feature", "id": name, "geometry": json.loads(json.dumps(mapping(outline))), "properties": tags}


def write(folder, content):
    (folder / "rocks.geojson").write_text(json.dumps(content))


def problems(folder):
    report = Report()
    check_place(folder, report)
    return "\n".join(report.problems)


def test_good_rocks_pass(folder):
    assert problems(folder) == ""


@pytest.mark.parametrize(
    "edit, words",
    [
        (lambda f: f["evidence"].pop("heights"), "needs to say how 'heights' is known"),
        (lambda f: f["evidence"]["outline"].update(sources=["a-book"]), "source 'a-book' isn't in this place's datapackage.json"),
        (lambda f: f.update(how="Traced from Google Earth."), "mentions 'Google', which is copyright"),
        (lambda f: f["features"][1].update(id="the-rock"), "two rocks have the id 'the-rock'"),
        (lambda f: [point.reverse() for point in _ring(f)], "Longitude comes before latitude"),
        (lambda f: _ring(f).__setitem__(slice(1, 3), _ring(f)[2:0:-1]), "crosses or touches itself"),
        (lambda f: _ring(f, whole=True).append(_ring(f)), "has a hole in it"),
        (lambda f: f["features"][0]["properties"].update(rock="lava"), "lava"),
        (lambda f: f["features"][0]["properties"].update(kind="boulders"), "columns"),
        (lambda f: f["features"][0]["properties"].update(width=0.01), "0.2"),
        (lambda f: f["features"][0]["properties"].pop("width"), "needs 'width'"),
        (lambda f: f["features"][0]["properties"].update(kind="cliff", rock="chalk"), "take out its 'width'"),
        (lambda f: f["evidence"].update(size={"basis": "guess"}), "size"),
        (lambda f: f["features"][0]["properties"].update(colour="#a5613f"), "needs to say how 'colour' is known"),
        (lambda f: f["features"][0]["properties"].update(colour="red"), "red"),
        (lambda f: f["features"][0]["properties"].update(height=12), "only for the columns of a cliff with a 'width'"),
    ],
)
def test_mistakes_in_rocks(folder, edit, words):
    content = json.loads((folder / "rocks.geojson").read_text())
    edit(content)
    write(folder, content)
    assert words in problems(folder)


def _ring(content, whole=False):
    rings = content["features"][0]["geometry"]["coordinates"]
    return rings if whole else rings[0]

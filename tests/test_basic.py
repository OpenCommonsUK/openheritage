"""The basic version of a place: choosing its survey and pictures, and measuring its ordinary buildings."""

import json
import shutil
import struct
from datetime import date
from types import SimpleNamespace

import numpy as np
import pytest
from shapely import STRtree
from shapely.geometry import Polygon, box

from pipeline import basic, schema, start
from pipeline.geo import BRITISH
from pipeline.landscape import fetch, measure, openmap, scenes
from pipeline.landscape.heights import write_tif
from pipeline.place import Place
from pipeline.scene import Scene
from pipeline.survey_shapes import BARRIERS
from pipeline.survey_shapes import building as drawn

BOX = (400000, 300000, 400100, 300080)
GROUND = 50


@pytest.fixture
def survey(tmp_path):
    """A function that writes a survey of level ground with something on it, and returns its heights."""

    def made(top):
        x, y = np.meshgrid(np.arange(100) + 0.5, 80 - (np.arange(80) + 0.5))
        for kind, grid in (("ground", np.full(x.shape, GROUND)), ("surface", GROUND + top(x, y))):
            write_tif(tmp_path / "laser" / kind / "a.tif", BRITISH.crs, BOX, 1, grid.astype("f4")[None])
        return measure.Heights(SimpleNamespace(downloads=tmp_path, extent=BOX, core=BOX))

    return made


def house(x, y):
    """10 m by 20 m from (40, 30), with eaves at 5 m and a ridge at 8 m that runs along y."""
    inside = (abs(x - 45) < 5) & (abs(y - 40) < 10)
    return np.where(inside, 8 - 3 * abs(x - 45) / 5, 0)


def outline(west, south, east, north):
    return box(BOX[0] + west, BOX[1] + south, BOX[0] + east, BOX[1] + north)


def blocks(found):
    return [tags for _, tags in found if tags["building:part"] == "yes"]


def test_a_roof_is_measured_even_if_the_outline_is_out_of_place(survey):
    found = measure.building(outline(42, 31, 52, 51), {"building": "house"}, survey(house), {"walls": "stone"})
    (block,) = blocks(found)
    assert (block["roof:shape"], block["building:material"], block["door"]) == ("gabled", "stone", "yes")
    assert block["ele"] == GROUND
    assert block["height"] == pytest.approx(8, abs=0.3)
    assert block["height"] - block["roof:height"] == pytest.approx(5, abs=0.4)
    assert "roof:orientation" not in block and "source:height" not in block
    middle = np.mean(found[0][0][:-1], 0) - BOX[:2]
    assert middle == pytest.approx([45, 40], abs=0.8)


def test_the_ridge_is_drawn_the_way_it_was_measured(survey):
    """The tags go through the code that draws them, because the two have to mean the same."""
    lean_to = lambda x, y: np.where((abs(x - 45) < 5) & (abs(y - 40) < 10), 3 + (x - 40) * 0.3, 0)
    ((ring, tags),) = measure.building(outline(40, 30, 50, 50), {"building": "yes"}, survey(lean_to), {})
    assert tags["roof:shape"] == "skillion"
    assert tags["roof:direction"] == pytest.approx(270, abs=1)  # it falls to the west
    feature = measure._feature(BRITISH, "w1", ring, tags)
    *_, (part,) = drawn([feature], BRITISH)
    assert part["shape"] == "shed"


def test_a_building_that_the_survey_missed_is_assumed(survey):
    heights = survey(house)
    (seen,) = blocks(measure.building(outline(70, 10, 78, 20), {"building": "yes", "building:levels": "3"}, heights, {}))
    assert seen["source:height"] == "assumed"
    assert seen["height"] - seen["roof:height"] == pytest.approx(9)


def test_a_tree_over_a_building_is_not_its_roof(survey):
    """Its heights climb like a lean-to, and would make a wedge taller than the house beside it."""

    def tree(x, y):
        inside = (abs(x - 45) < 5) & (abs(y - 40) < 10)
        return np.where(inside, 2.5 + (x - 40) * 1.2, 0)

    (found,) = blocks(measure.building(outline(40, 30, 50, 50), {"building": "yes"}, survey(tree), {}))
    assert found["source:height"] == "assumed"
    assert found["height"] < 9


def test_a_wing_that_the_survey_missed_is_as_high_as_the_rest(survey):
    shape = outline(40, 30, 50, 50).union(outline(50, 30, 75, 38))
    found = measure.building(shape, {"building": "church"}, survey(house), {})
    missed, seen = sorted(blocks(found), key=lambda tags: tags.get("source:height", "survey"))
    assert "source:height" not in seen and missed["source:height"] == "assumed"
    assert missed["height"] <= seen["height"] + 0.01


def test_a_missed_wing_up_a_hill_still_stands_on_the_ground():
    house = {"ground": 20, "eaves": 25, "rise": 3, "shape": "gabled"}
    wing = {"ground": 32, "eaves": 38, "rise": 2, "shape": "gabled", "assumed": True}
    measure._match([((0, 0, 20, 10), house), ((20, 0, 28, 8), wing)])
    assert wing["eaves"] == 37 and house["eaves"] == 25


def test_nothing_is_measured_from_a_map_of_the_ground_alone(survey):
    heights = survey(lambda x, y: np.zeros(x.shape))
    assert not heights.measured
    (block,) = blocks(measure.building(outline(40, 30, 50, 50), {"building": "yes"}, heights, {}))
    assert block["source:height"] == "assumed"


def test_a_chimney_is_found_and_a_tree_is_not(survey):
    def top(x, y):
        roof = house(x, y)
        roof = np.where((abs(x - 45.5) < 0.6) & (abs(y - 48.5) < 0.6), 9.5, roof)
        return np.where((abs(x - 42) < 2) & (abs(y - 34) < 3), 16, roof)

    found = measure.building(outline(40, 30, 50, 50), {"building": "house"}, survey(top), {})
    (chimney,) = [(at, tags) for at, tags in found if tags["building:part"] == "chimney"]
    assert chimney[0] - BOX[:2] == pytest.approx([45.5, 48.5], abs=1)
    (block,) = blocks(found)
    assert block["height"] == pytest.approx(8, abs=0.6)


def test_a_flat_building_keeps_its_own_outline(survey):
    corners = [(20, 20), (50, 20), (50, 32), (32, 32), (32, 50), (20, 50)]
    shape = Polygon([(BOX[0] + x, BOX[1] + y) for x, y in corners])
    top = lambda x, y: np.where((x > 20) & (y > 20) & (((x < 50) & (y < 32)) | ((x < 32) & (y < 50))), 6, 0)
    ((ring, tags),) = measure.building(shape, {"building": "yes"}, survey(top), {})
    assert len(ring) == 7 and tags["roof:shape"] == "flat"
    assert tags["height"] == pytest.approx(6, abs=0.1)


def test_the_houses_of_a_street_are_measured_one_by_one(survey):
    """Two houses that are 5 m and 9 m high share one outline, with 10 m beside them that nobody has drawn a part for."""
    top = lambda x, y: np.where(abs(y - 40) < 6, np.where((x > 20) & (x < 32), 5, np.where((x > 32) & (x < 54), 9, 0)), 0)
    parts = {
        "w2": (outline(20, 34, 32, 46), {"building:part": "yes", "roof:shape": "flat"}),
        "w3": (outline(32, 34, 44, 46), {"building:part": "yes"}),
    }
    found = measure.in_parts("w1", outline(20, 34, 54, 46), {"building": "yes"}, parts, survey(top), {})
    seen = {name: (tags["height"], tags.get("part_of")) for name, _, tags in found if tags["building:part"] == "yes"}
    assert seen == {
        "w2": (pytest.approx(5, abs=0.3), "w1"),
        "w3": (pytest.approx(9, abs=0.3), "w1"),
        "w1": (pytest.approx(9, abs=0.3), None),
    }


def test_two_storeys_with_the_same_outline_are_one_part():
    whole, tower = outline(20, 34, 54, 46), outline(20, 34, 28, 42)
    areas = {"w2": whole, "w3": whole, "w4": tower}
    osm = SimpleNamespace(parts=lambda: areas, tags=dict.fromkeys(areas, {"building:part": "yes"}))
    assert measure._parts(osm, {"w1": whole}) == {"w1": {"w2": whole, "w4": tower}}


def test_a_courtyard_is_not_filled_in():
    shape = box(0, 0, 40, 40).difference(box(10, 10, 30, 30))
    covered = sum((x1 - x0) * (y1 - y0) for x0, y0, x1, y1 in measure._rectangles(shape))
    assert covered < 1.4 * shape.area
    assert not any(x0 < 15 < x1 and y0 < 20 < y1 for x0, y0, x1, y1 in measure._rectangles(shape))


def test_walls_get_their_height_and_say_when_it_is_assumed(survey):
    heights = survey(lambda x, y: np.where(abs(y - 40) < 1, 2.5, 0))
    line = np.array([(BOX[0] + x, BOX[1] + 40.0) for x in (10, 30, 30, 60)])
    ((kept, wall),) = measure._barrier(line, {"barrier": "wall", "material": "brick"}, heights)
    assert len(kept) == 3 and len(wall["ele"]) == 2
    assert (wall["height"], wall["material"]) == (pytest.approx(2.5, abs=0.2), "brick")
    ((_, hedge),) = measure._barrier(line - (0, 20), {"barrier": "hedge"}, heights)
    assert (hedge["height"], hedge["source:height"]) == (measure.USUAL["hedge"], "assumed")


def test_a_wall_without_a_material_is_built_like_the_houses_there(survey):
    line, heights = np.array([(BOX[0] + 10, BOX[1] + 40.0), (BOX[0] + 60, BOX[1] + 40.0)]), survey(house)

    def made_of(tags, usual):
        ((_, found),) = measure._barrier(line, {"barrier": "wall"} | tags, heights, walls=usual)
        return found["material"]

    assert made_of({}, "brick") == "brick"
    assert made_of({"material": "stone"}, "brick") == "stone"
    assert made_of({}, "stone") == made_of({}, None) == "stone"
    assert (made_of({"wall": "brick"}, "stone"), made_of({"wall": "dry_stone"}, "brick")) == ("brick", "stone")


def test_a_houseboat_is_not_a_brick_house():
    walls, _ = measure._materials(box(0, 0, 20, 4), {"building": "houseboat"}, {"walls": "brick"})
    assert walls == "wood" and "houseboat" in measure.SHEDS, "which have no sash windows, and are low if nothing measured them"


@pytest.mark.parametrize(
    "material, usual, drawn",
    [(None, "granite", "granite"), ("granite", "brick", "granite"), ("dry_stone", "granite", "stone")],
)
def test_walls_are_granite_where_the_place_is(survey, material, usual, drawn):
    line = np.array([(BOX[0] + 10, BOX[1] + 40.0), (BOX[0] + 60, BOX[1] + 40.0)])
    tags = {"barrier": "wall"} | ({"material": material} if material else {})
    ((_, wall),) = measure._barrier(line, tags, survey(lambda x, y: np.where(abs(y - 40) < 1, 2, 0)), walls=usual)
    assert wall["material"] == drawn
    assert BARRIERS[drawn] == ("granite" if drawn == "granite" else "ashlar")


def test_a_tree_or_a_house_beside_a_wall_does_not_make_it_higher(survey):
    line = np.array([(BOX[0] + 10, BOX[1] + 40.0), (BOX[0] + 90, BOX[1] + 40.0)])
    wall = lambda x, y: np.where(abs(y - 40) < 1, 2, 0)
    beside = lambda x, y: np.where((x > 30) & (y > 36) & (y < 52), 12, wall(x, y))  # over three quarters of it
    ((_, found),) = measure._barrier(line, {"barrier": "wall"}, survey(beside))
    assert found["height"] == pytest.approx(2, abs=0.2) and "source:height" not in found
    ((_, hidden),) = measure._barrier(line + (25, 0), {"barrier": "wall"}, survey(beside))
    assert (hidden["height"], hidden["source:height"]) == (measure.USUAL["wall"], "assumed")


def test_a_finer_survey_that_is_empty_here_is_not_used(survey, tmp_path):
    survey(house)
    size = measure.FINE
    x = np.arange(200) * size + size / 2
    for kind, height in (("ground", GROUND), ("surface", GROUND + 3)):
        grid = np.where(x < 20, height, -9999) * np.ones((160, 1))  # only the west has anything in it
        write_tif(tmp_path / "laser" / f"fine-{kind}" / "a.tif", BRITISH.crs, BOX, size, grid.astype("f4")[None])
    fine = measure.Heights(SimpleNamespace(downloads=tmp_path, extent=BOX, core=BOX)).levels[0]
    ground, surface = measure._read(fine[:2], BOX, size, np.array([BOX[0] + 10, BOX[0] + 45]), np.array([BOX[1] + 40] * 2))
    assert ground == pytest.approx([GROUND, GROUND], abs=0.1)
    assert surface == pytest.approx([GROUND + 3, GROUND + 8], abs=0.3)


def test_a_wall_up_a_hillside_is_cut_into_level_steps():
    slope = lambda x, y: (np.asarray(x) * 0.25, None)  # the ground rises 1 m in every 4 m east
    line = np.array([(0.0, 0.0), (40.0, 0.0), (40.0, 30.0)])
    stepped = measure._stepped(line, slope)
    assert len(stepped) == 22 and stepped[1] == pytest.approx([2, 0])  # 20 steps up the hill, and one stretch along it
    assert (stepped[[0, 20, 21]] == line).all()
    steep = measure._stepped(np.array([(0.0, 0.0), (0.0, 0.0), (8.0, 0.0)]), lambda x, y: (np.asarray(x) * 3, None))
    assert len(steep) == 6  # never shorter than 2 m, however steep


def test_the_two_files_follow_their_schemas(survey, tmp_path):
    survey(house)
    corners = [(38, 28), (50, 28), (50, 52), (38, 52)]
    points = BRITISH.to_lonlat([(BOX[0] + x, BOX[1] + y) for x, y in corners])
    nodes = [{"type": "node", "id": n, "lon": lon, "lat": lat} for n, (lon, lat) in enumerate(points, 1)]
    ways = [
        {"type": "way", "id": 1, "nodes": [1, 2, 3, 4, 1], "tags": {"building": "house"}},
        {"type": "way", "id": 2, "nodes": [1, 2, 3, 4, 1], "tags": {"building": "ruins"}},
        {"type": "way", "id": 3, "nodes": [1, 2], "tags": {"barrier": "wall"}},
    ]
    (tmp_path / "osm.json").write_text(json.dumps({"elements": nodes + ways}))
    place = SimpleNamespace(folder=tmp_path)
    job = SimpleNamespace(downloads=tmp_path, extent=BOX, core=BOX, grid=BRITISH, settings={}, place=place)
    assert measure.run(job) == (1, 1, 0)
    for kind in ("buildings", "barriers"):
        found = json.loads((tmp_path / f"{kind}.geojson").read_text())
        assert not list(schema.problems(found, kind))


def test_the_newest_complete_survey_is_chosen(monkeypatch):
    def tile(product, year, fineness, name="a"):
        return {"product": {"id": product}, "year": {"id": str(year)}, "resolution": {"id": fineness}, "tile": {"id": name}}

    tiles = [
        tile(p, y, "1", n)
        for p in ("lidar_composite_dtm", "lidar_composite_first_return_dsm")
        for y in (2020, 2022)
        for n in "ab"
    ]
    tiles.append(tile("lidar_composite_dtm", 2023, "1"))  # half the place, and no surface
    national = ("vom", "intensity", "point_cloud")
    tiles += [tile(f"national_lidar_programme_{p}", y, "1") for p in national for y in (2017, 2021)]
    tiles += [tile(f"lidar_tiles_{p}", y, "0.5") for p in ("dtm", "dsm") for y in (2005,)]
    monkeypatch.setattr(fetch, "_tiles", lambda grid, extent: tiles)
    assert fetch.best_years(BRITISH, BOX, BOX) == {"survey": 2022, "flights": [2021, 2017]}


def test_the_isles_of_scilly_have_a_survey_of_their_own(monkeypatch, tmp_path):
    def tile(product, year, fineness="1", name="a"):
        return {"product": {"id": product}, "year": {"id": str(year)}, "resolution": {"id": fineness}, "tile": {"id": name}}

    tiles = [tile(f"lidar_composite_{p}", 2022, name=n) for p in ("dtm", "last_return_dsm") for n in "ab"]
    tiles += [tile("lidar_point_cloud", y, "NaN", n) for y in (2018, 2020, 2023) for n in "ab"]
    monkeypatch.setattr(fetch, "_tiles", lambda grid, extent: tiles)
    years = fetch.best_years(BRITISH, BOX, BOX)
    assert years == {"survey": 2022, "flights": [2020]}  # the newest flight that the heights could have been made from

    got = []
    monkeypatch.setattr(fetch, "_tile", lambda path, tile: got.append((path.name, tile["year"]["id"], tile["tile"]["id"])))
    job = SimpleNamespace(settings={"laser": years}, downloads=tmp_path, grid=BRITISH, extent=BOX)
    fetch._laser(job)
    assert {name for name, *_ in got} == {"ground", "surface", "points-2020"}
    assert len(got) == 6


def test_the_clearest_picture_of_each_season_is_chosen(monkeypatch):
    asked = []

    def answer(address, data):
        question = json.loads(data)
        asked.append(question["datetime"])
        year = question["datetime"].split("/")[1][:4]
        around, beside = ([[w, 50], [w + 9, 50], [w + 9, 59], [w, 59], [w, 50]] for w in (-6, 5))
        found = [("good", around), ("away", beside)]
        return json.dumps(
            {
                "features": [
                    {"id": f"{name}-{year}", "geometry": {"type": "Polygon", "coordinates": [ring]}} for name, ring in found
                ]
            }
        )

    monkeypatch.setattr(scenes, "ask", answer)
    monkeypatch.setattr(
        scenes, "_score", lambda grid, extent, scene, today: -1 if "2026" in scene["id"] else int(scene["id"][-4:])
    )
    chosen = scenes.choose(BRITISH, BOX, date(2026, 12, 28))
    assert chosen == dict.fromkeys(("spring", "summer", "autumn", "winter"), "good-2025")
    assert "2024-12-01T00:00:00Z/2025-02-20T23:59:59Z" in asked  # winter begins in the year before


def test_what_place_json_says_already_is_kept(monkeypatch):
    monkeypatch.setattr(fetch, "best_years", lambda *_: {"survey": 2022})
    monkeypatch.setattr(scenes, "choose", lambda *_: pytest.fail("the pictures were chosen already"))
    facts = {"geometry": {"coordinates": [-2, 52]}, "properties": {"country": "England"}}
    settings = {"extent": [0, 0, 600, 600], "core": [100, 100, 500, 500], "sentinel": {}, "materials": {"walls": "brick"}}
    basic.choose(settings, BRITISH, facts, {"roof": "thatch"})
    assert settings["laser"] == {"survey": 2022}
    assert settings["materials"] == {"walls": "brick", "roof": "thatch"}
    assert settings["view"]["zoom"] == pytest.approx(17.7)


def test_a_small_place_is_all_core():
    assert start._square(1000, 1000, 400) == [800, 800, 1200, 1200]
    assert start._square(1000, 1000, 150) == [900, 900, 1100, 1100]


def test_the_sources_that_were_used_are_credited(tmp_path):
    (tmp_path / "laser").mkdir()
    used = [
        {"name": "phase-5", "share": 0.6, "credit": "Crown copyright, SEPA"},
        {"name": "phase-1", "share": 0.2, "credit": "Scottish Water"},
    ]
    (tmp_path / "laser/surveys.json").write_text(json.dumps(used))
    (tmp_path / "listed.json").write_text('{"features": [{}]}')
    (tmp_path / "datapackage.json").write_text('{"sources": [{"name": "sentinel-2", "used_for": "Mine"}]}')
    basic.credit(SimpleNamespace(downloads=tmp_path, country="Scotland", settings={}, place=SimpleNamespace(folder=tmp_path)))
    found = {source["name"]: source for source in json.loads((tmp_path / "datapackage.json").read_text())["sources"]}
    assert found["sentinel-2"]["used_for"] == "Mine"
    assert found["scottish-lidar"]["credit"] == "Crown copyright, SEPA. Scottish Water"
    assert "gaps" in found["os-terrain-50"]["used_for"]
    assert "historic-environment-scotland-list" in found and "forestry-england" not in found


def shapefile(*shapes):
    """A shapefile of polygons, each a list of rings."""
    records = b""
    for rings in shapes:
        corners = np.concatenate(rings)
        starts = np.cumsum([0, *map(len, rings[:-1])])
        body = struct.pack("<i4d2i", 5, *corners.min(0), *corners.max(0), len(rings), len(corners))
        body += starts.astype("<i4").tobytes() + corners.astype("<f8").tobytes()
        records += struct.pack(">2i", 1, len(body) // 2) + body
    return bytes(100) + records


def test_an_outline_is_read_from_a_shapefile_with_its_courtyard():
    ring = lambda *sides: np.array(outline(*sides).exterior.coords)
    far = ring(5000, 5000, 5010, 5010)
    (found,) = openmap.outlines(shapefile([far], [ring(10, 10, 30, 30), ring(15, 15, 20, 20)]), BOX)
    assert found.area == 400 - 25
    assert openmap.name_of(found) == "os-400020-300020"


def test_only_buildings_missing_from_openstreetmap_come_from_ordnance_survey(survey, monkeypatch):
    here = {"os-1-1": outline(40, 30, 50, 50), "os-2-2": outline(9, 9, 15, 15)}
    monkeypatch.setattr(openmap, "buildings", lambda job: here)
    assert [*measure._unmapped(None, STRtree([outline(0, 0, 10, 10)]))] == ["os-1-1"]
    seen, unseen = (
        [("os-1-1", *block) for block in measure.building(where, {"building": "yes"}, survey(house), {})]
        for where in (here["os-1-1"], outline(70, 10, 80, 20))
    )
    assert measure._seen(here["os-1-1"], seen) and not measure._seen(here["os-1-1"], unseen)
    assert not measure._seen(outline(40, 30, 43, 33), seen)  # 8 m high and 3 m wide
    assert measure._feature(BRITISH, *seen[0])["properties"]["openmap_local"] == "os-1-1"


def test_a_building_that_is_not_on_openstreetmap_stands_where_it_is_told_to(clumber, tmp_path):
    folder = tmp_path / "clumber-park"
    shutil.copytree(clumber[0].folder, folder)
    start.start_building(Place(folder), "ice-house", at=(53.2650, -1.0600), ground=36)
    made = json.loads((folder / "buildings" / "ice-house.geojson").read_text())
    assert made["geometry"]["coordinates"] == pytest.approx([-1.06, 53.265], abs=1e-6)
    assert made["properties"]["evidence"]["position"] == {"basis": "guess"}


def test_a_hedge_that_a_building_file_draws_is_not_drawn_twice(clumber):
    place = clumber[0]
    ids = {f["properties"].get("osm") for f in place.barriers} - {None}
    one = sorted(ids)[0]
    drawn = Scene(SimpleNamespace(**{**vars(place), "grid": place.grid, "barriers": place.barriers, "replaced": {one}}))
    drawn.barriers()
    assert one not in drawn.mesh.ids and ids - {one} <= set(drawn.mesh.ids)

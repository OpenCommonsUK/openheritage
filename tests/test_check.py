"""Breaks a good place in the ways people do, and sees that the check says something useful."""

import csv
import io
import json
import shutil

import pytest

from pipeline import schema
from pipeline.check import Report, check_aerial, check_place, check_place_links, check_place_names, check_video_tags
from pipeline.downloads import _building
from pipeline.page import make_page
from pipeline.place import DATA, PLACES, Place, full_source, place_list
from pipeline.scene import Scene
from pipeline.tidy import data_files, tidy_text
from pipeline.upgrade import newest

SUNDIAL = "buildings/sundial.geojson"


@pytest.fixture
def folder(tmp_path):
    """A copy of Clumber Park with only the sundial in it."""
    copy = tmp_path / "clumber-park"
    (copy / "buildings").mkdir(parents=True)
    for name in ("place.json", "datapackage.json", "photos.csv", SUNDIAL, SUNDIAL.replace(".geojson", ".scad")):
        shutil.copy(PLACES / "clumber-park" / name, copy / name)
    change(copy / "place.json", lambda settings: settings.pop("guide"))  # it lists everything else too
    return copy


def problems(folder):
    report = Report()
    check_place(folder, report)
    return "\n".join(report.problems)


def change(path, edit):
    value = json.loads(path.read_text())
    edit(value)
    path.write_text(json.dumps(value))


def test_a_good_place_passes(folder):
    assert problems(folder) == ""


@pytest.mark.parametrize(
    "edit, words",
    [
        (lambda f: f["model"].pop("file"), "model: needs 'file': The file in the same folder that holds the shape"),
        (lambda f: f["model"].update(file="dial.scad"), "sundial.scad: isn't used"),
        (lambda f: f["model"].update(sections=[]), "doesn't have a field called 'sections'"),
        (lambda f: f["model"].update(turn="north"), "should be a number, not north"),
        (lambda f: f["properties"].pop("how"), "needs 'how': How the model was worked out"),
        (lambda f: f["properties"].update({"ref:GB:nhle": "1370437"}), 'write it as "listing": ["NHLE 1370437"]'),
        (lambda f: f["properties"].update(listing=["1370437"]), "One entry, such as NHLE 1001079"),
        (lambda f: f["properties"].update(osm="135475998"), "Its OpenStreetMap id, such as w135475998"),
        (
            lambda f: f["properties"]["evidence"]["details"].update(sources=["a-book"]),
            "source 'a-book' isn't in this place's datapackage.json",
        ),
        (lambda f: f["properties"].update(how="Traced from Google Earth."), "mentions 'Google', which is copyright"),
        (lambda f: f["properties"].update(how="From [a photograph](commons-1)."), "how: links to 'commons-1', which isn't"),
        (
            lambda f: f["properties"]["evidence"]["details"].update(note="From [a print](a-print)"),
            "evidence, details, note: links to 'a-print', which isn't",
        ),
        (lambda f: f["properties"].update(photos=["own-1"]), "photo own-1 isn't in this place's photos.csv"),
        (lambda f: f["properties"].update(photos=["13926973"]), "such as commons-13926973 for a page on Wikimedia Commons"),
        (lambda f: f["properties"]["evidence"].pop("heights"), "needs to say how 'heights' is known"),
        (lambda f: f["properties"]["evidence"].pop("start_date"), "needs to say how 'start_date' is known"),
        (lambda f: f["properties"]["evidence"].update(hieghts={"basis": "guess"}), "The nearest are: heights"),
        (lambda f: f["properties"].update(events=[{"date": "1820", "what": "other", "sources": ["wikipedia"]}]), "needs 'note'"),
        (
            lambda f: f["geometry"].update(type="Polygon", coordinates=[[[-1, 53], [-1, 54], [0, 53], [-1, 53]]]),
            "should be 'Point'",
        ),
        (lambda f: f["properties"].update(start_date="about 1765"), "Extended Date/Time Format"),
        (lambda f: f.update(id="dial"), "Make it 'sundial', the same as the file's name"),
        (lambda f: f["geometry"].update(coordinates=[53.26, -1.06]), "Longitude comes first, then latitude"),
        (lambda f: f["geometry"].update(coordinates=[-2.0, 53.26]), "outside this place's area"),
    ],
)
def test_mistakes_in_a_building(folder, edit, words):
    change(folder / SUNDIAL, edit)
    assert words in problems(folder)


def test_broken_json_says_where(folder):
    path = folder / SUNDIAL
    path.write_text(path.read_text().replace('"group"', "group", 1))
    assert "isn't valid JSON at line" in problems(folder)


def test_closed_licences_are_refused(folder):
    change(folder / "datapackage.json", lambda p: p["sources"][0].update(license="CC-BY-NC-4.0"))
    assert "licence 'CC-BY-NC-4.0' can't be used" in problems(folder)


@pytest.mark.parametrize("name", ["w135475998", "nhle1370437", "Sundial", "sun_dial"])
def test_buildings_have_plain_names(folder, name):
    (folder / SUNDIAL).rename(folder / f"buildings/{name}.geojson")
    assert "give it a plain name" in problems(folder)


@pytest.mark.parametrize("ids", [{"osm": "w1;w2"}, {"wikidata": "Q1"}])
def test_two_files_cannot_claim_the_same_id(folder, ids):
    change(folder / SUNDIAL, lambda f: f["properties"].update(ids))
    shutil.copy(folder / SUNDIAL, folder / "buildings/another.geojson")
    change(folder / "buildings/another.geojson", lambda f: f.update(id="another"))
    assert "is in another.geojson already. If they are the same building, keep one file" in problems(folder)


def test_a_building_is_not_furniture_too(folder):
    change(folder / SUNDIAL, lambda f: f["properties"].update(osm="n1"))
    tags = {"osm": "n1", "barrier": "gate", "ele": 37, "direction": 0}
    gate = {"type": "Feature", "geometry": {"type": "Point", "coordinates": [-1.06, 53.26]}, "properties": tags}
    (folder / "furniture.geojson").write_text(json.dumps({"type": "FeatureCollection", "format": 1, "features": [gate]}))
    assert "n1 is in sundial.geojson already, so it would be drawn twice" in problems(folder)


def test_one_list_entry_can_cover_two_buildings(folder):
    shutil.copy(folder / SUNDIAL, folder / "buildings/another.geojson")
    change(folder / "buildings/another.geojson", lambda f: f.update(id="another"))
    assert problems(folder) == ""


def test_a_building_needs_no_shape(folder):
    outline = [[[-1.06, 53.265], [-1.0598, 53.265], [-1.0598, 53.2651], [-1.06, 53.265]]]
    change(folder / SUNDIAL, lambda f: f.pop("model"))
    change(folder / SUNDIAL, lambda f: f["geometry"].update(type="Polygon", coordinates=outline))
    (folder / SUNDIAL).with_suffix(".scad").unlink()
    change(folder / SUNDIAL, lambda f: [f["properties"].pop(name) for name in ("ele", "how")])
    assert problems(folder) == ""
    place = Place(folder)
    page = make_page(place, Scene(place).everything())
    assert "model" not in page["guide"][0] and page["guide"][0]["view"]
    assert _building(place, place.buildings[0])["geometry"]["type"] == "Polygon"


@pytest.mark.parametrize("name", ["landscape", "model", "photo", "sources", "walk"])
def test_nothing_can_have_an_address_the_site_uses(folder, name):
    (folder / SUNDIAL).rename(folder / f"buildings/{name}.geojson")
    change(folder / f"buildings/{name}.geojson", lambda f: f.update(id=name))
    assert f"nothing can have the id {name!r}" in problems(folder)


def test_two_walks_cannot_have_the_same_address(folder):
    change(folder / "place.json", lambda s: s["walks"][0].update(id=s["walks"][1]["id"]))
    assert "two walks have the id 'walk-for-all-seasons'" in problems(folder)


def test_places_have_to_be_in_the_list(folder):
    assert "isn't in data/places.geojson" in problems(folder.rename(folder.parent / "atlantis"))


def test_photo_table_columns(folder):
    path = folder / "photos.csv"
    path.write_text(path.read_text().replace("CC-BY-SA-2.0", "All rights reserved", 1))
    assert "licence 'All rights reserved' can't be used" in problems(folder)


def test_photo_sizes_are_those_of_the_copy(folder):
    path = folder / "photos.csv"
    table = path.read_text().splitlines()
    cells = next(csv.reader([table[1]]))
    cells[6:8] = ["7828", "5176"]
    out = io.StringIO()
    csv.writer(out, lineterminator="\n").writerow(cells)
    path.write_text("\n".join([table[0], out.getvalue().rstrip("\n"), *table[2:]]) + "\n")
    assert "row 2: 7828 by 5176 is too large" in problems(folder)


def test_tidy_leaves_tidy_files_alone():
    path = next(p for p in data_files() if p.name == "clumber-house.geojson")
    assert tidy_text(path) == path.read_text()


def place(name, **facts):
    return {"id": name, "properties": facts}


@pytest.mark.parametrize(
    "features, words",
    [
        ([place("lighthouse", part_of="lundi"), place("lundy")], "is part of 'lundi', which isn't in the list"),
        ([place("a", part_of="a")], "is part of itself"),
        ([place("a", part_of="b"), place("b", part_of="a")], "is part of itself"),
        ([place("a", old_ids=["b"]), place("b")], "a place has that id now"),
        ([place("a", old_ids=["c"]), place("b", old_ids=["c"])], "so did a"),
    ],
)
def test_links_between_places_are_checked(features, words):
    report = Report()
    check_place_links(features, {feature["id"] for feature in features}, report)
    assert words in "\n".join(report.problems)


def test_good_links_between_places_pass():
    report = Report()
    features = [place("lighthouse", part_of="lundy"), place("lundy", old_ids=["lundy-island"])]
    check_place_links(features, {"lighthouse", "lundy"}, report)
    assert report.problems == []


def test_a_place_with_a_name_in_another_language_has_the_tag():
    names = {"cy": ["Castell y Waun"]}
    report = Report()
    check_place_names([place("a", other_names=names, tags=["castle", "non-english name"]), place("b")], report)
    assert report.problems == []
    check_place_names([place("c", other_names=names, tags=["castle"]), place("d", other_names=names)], report)
    assert [problem.count("needs the tag 'non-english name'") for problem in report.problems] == [1, 1]


def test_a_place_has_the_video_tag_if_it_has_a_video_and_only_then():
    report = Report()
    check_video_tags([place("a", tags=["castle", "video"]), place("b", tags=["castle"]), place("c")], {"a"}, report)
    assert report.problems == []
    check_video_tags([place("a", tags=["castle"]), place("b", tags=["video"])], {"a"}, report)
    assert ["needs the tag 'video'" in problem for problem in report.problems] == [True, False]
    assert "no video in data/videos.csv" in report.problems[1]


@pytest.mark.parametrize(
    "entry, good",
    [
        ("DfC HB26/50/001", True),
        ("DfC HB01/09/006 B", True),
        ("DfC HB13/17/001AA", True),
        ("NISMR ANT001:002", True),
        ("Cadw PGW(Gm)78(CAE)", True),
        ("Cadw PGW(C)15(WRE)", True),
        ("HB26/50/001", False),
        ("DfC HB26/50/1", False),
    ],
)
def test_list_numbers_from_every_nation(folder, entry, good):
    change(folder / SUNDIAL, lambda value: value["properties"].update(listing=[entry]))
    assert ("listing" in problems(folder)) != good


def test_a_source_that_isnt_shared_has_to_say_what_it_is(folder):
    source = {"name": "historic-england", "used_for": "Dates", "accessed": "2026-12-28"}
    change(folder / "datapackage.json", lambda p: p["sources"].append(source))
    found = problems(folder)
    assert "needs 'title' and 'license', because it isn't in data/sources.json" in found
    assert "historic-england-list" in found


def test_a_source_has_to_say_when_it_was_read(folder):
    change(folder / "datapackage.json", lambda p: p["sources"][0].pop("accessed"))
    assert "accessed" in problems(folder)


def test_a_shared_source_is_filled_in():
    whole = full_source({"name": "historic-england-list", "used_for": "Dates", "accessed": "2027-03-09"})
    assert whole["license"] == "OGL-UK-3.0"
    assert whole["credit"].startswith("© Historic England 2027.")
    assert "was obtained in March 2027." in whole["credit"]
    assert full_source({**whole, "credit": "Mine"})["credit"] == "Mine"


@pytest.mark.parametrize(
    "names, good",
    [
        ({"ga": ["Clochán an Aifir", "Clochán na bhFomhórach"]}, True),
        ({"ga": "Clochán an Aifir"}, False),
        ({"irish": ["Clochán an Aifir"]}, False),
        ({"ga": []}, False),
        ({}, False),
    ],
)
def test_a_place_can_have_names_in_other_languages(names, good):
    causeway = place_list()["giants-causeway"]
    facts = {**causeway["properties"], "other_names": names}
    value = {"type": "FeatureCollection", "format": newest("places"), "features": [{**causeway, "properties": facts}]}
    assert (schema.problems(value, "places") == []) == good


@pytest.mark.parametrize(
    "edit, words",
    [
        (lambda tags: tags["evidence"].pop("start_date"), "feature walled-garden, evidence: needs to say how 'start_date'"),
        (lambda tags: tags["evidence"]["position"].update(sources=["a-book"]), "source 'a-book' isn't in this place's"),
        (lambda tags: tags["evidence"].update(lawns={"basis": "guess"}), "is for 'lawns', which this file doesn't have"),
        (lambda tags: tags.pop("how"), "needs 'how': How the model was worked out"),
        (lambda tags: tags.update(how="Traced from Google Earth."), "mentions 'Google', which is copyright"),
    ],
)
def test_the_guide_says_how_it_knows(folder, edit, words):
    guide = json.loads((PLACES / "clumber-park/guide.geojson").read_text())
    garden = next(f for f in guide["features"] if f["id"] == "walled-garden")
    (folder / "guide.geojson").write_text(json.dumps({**guide, "features": [garden]}))
    assert problems(folder) == ""
    change(folder / "guide.geojson", lambda value: edit(value["features"][0]["properties"]))
    assert words in problems(folder)


def test_the_guide_has_an_order(folder):
    change(folder / "place.json", lambda s: s.update(guide=["chapel"]))
    found = problems(folder)
    assert "guide is missing 'sundial'" in found and "'chapel' isn't in the guide" in found
    change(folder / "place.json", lambda s: s.update(guide=["sundial"]))
    assert problems(folder) == ""


def test_a_place_with_a_model_links_to_its_official_website(folder, monkeypatch):
    assert problems(folder) == ""
    monkeypatch.delitem(place_list()["clumber-park"]["properties"], "websites")
    assert "clumber-park: needs 'websites'" in problems(folder)


def test_a_place_with_a_model_has_a_picture_for_the_front_page(folder, monkeypatch, tmp_path):
    monkeypatch.setattr("pipeline.check.PICTURES", tmp_path)
    assert "clumber-park.webp: is missing" in problems(folder)


def test_a_height_that_is_not_a_number_is_refused(folder):
    block = {"osm": "w1", "building:part": "yes", "ele": float("nan"), "height": 5}
    ring = [[-1.06, 53.26], [-1.05, 53.26], [-1.05, 53.27], [-1.06, 53.26]]
    feature = {"type": "Feature", "geometry": {"type": "Polygon", "coordinates": [ring]}, "properties": block}
    (folder / "buildings.geojson").write_text(json.dumps({"type": "FeatureCollection", "format": 1, "features": [feature]}))
    assert "buildings.geojson: has NaN where a number belongs" in problems(folder)


def test_an_ordinary_building_inside_a_drawn_one_is_noticed(folder):
    """The sundial with a house round it, then the same house beside it, and then the sundial in the house's place."""
    east, north = Place(folder).buildings[0].anchor

    def notes(moved=0):
        west, south = east - 0.00003 + moved, north - 0.00002
        ring = [[west, south], [west + 0.00006, south], [west + 0.00006, south + 0.00004], [west, south + 0.00004], [west, south]]
        block = {"openmap_local": "os-462500-374500", "building:part": "yes", "ele": 37, "height": 5}
        feature = {"type": "Feature", "geometry": {"type": "Polygon", "coordinates": [ring]}, "properties": block}
        (folder / "buildings.geojson").write_text(json.dumps({"type": "FeatureCollection", "format": 1, "features": [feature]}))
        report = Report()
        check_place(folder, report)
        assert not report.problems
        return "\n".join(report.notes)

    assert "add it to 'openmap_local' here" in notes()
    assert "only touch" not in notes(moved=0.0002)
    change(folder / SUNDIAL, lambda f: f["properties"].update(openmap_local="os-462500-374500"))
    assert "only touch" not in notes()


def test_a_drawn_building_replaces_its_surveyed_parts(folder):
    """Whole w1 has a part w2, and w3 is another building. A drawing of the part leaves the rest of the whole."""

    def left(drawn):
        place = Place(folder)
        blocks = {"w1": {}, "w2": {"part_of": "w1"}, "w3": {}}
        place.__dict__["measured"] = {name: [{"properties": {"osm": name, **more}}] for name, more in blocks.items()}
        place.__dict__["replaced"] = {drawn}
        return [*place.surveyed], len(place.survey_of("w1"))

    assert left("w1") == (["w3"], 2)
    assert left("w2") == (["w1", "w3"], 2)


def test_a_photograph_from_straight_above_is_of_a_place_that_we_have(tmp_path, monkeypatch):
    line = "2012-09-03,,0.1,490000,511000,400,,OGL-UK-3.0,© Environment Agency"
    monkeypatch.setattr("pipeline.check.AERIAL", tmp_path / "aerial.csv")
    package = json.loads((DATA / "datapackage.json").read_text(encoding="utf-8"))
    names = [field["name"] for resource in package["resources"] if resource["name"] == "aerial" for field in resource["schema"]["fields"]]
    (tmp_path / "aerial.csv").write_text(f"{','.join(names)}\nclumber-park,{line}\nnowhere-at-all,{line}\n", encoding="utf-8")
    report = Report()
    check_aerial(package, report)
    assert len(report.problems) == 1 and "'nowhere-at-all' isn't in the list of places" in report.problems[0]

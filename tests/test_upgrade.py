"""Old files are noticed, and brought up to date one format at a time."""

import json

import pytest

from pipeline import schema, upgrade
from pipeline.identifiers import as_tags
from pipeline.place import DATA, SHARED, read, shared_sources
from pipeline.upgrade import every_file, format_of, newest, out_of_date, upgraded


def test_every_data_file_is_covered():
    """A file nobody upgrades would be left behind."""
    found = {path for kind in ("*.json", "*.geojson", "*.gltf") for path in DATA.rglob(kind)}
    assert found == {path for path, _ in every_file()}


def test_every_file_is_in_the_newest_format():
    assert [path for path, kind in every_file() if format_of(read(path), kind) != newest(kind)] == []


def test_every_older_format_can_be_upgraded():
    for kind in {kind for _, kind in every_file()}:
        assert sorted(upgrade.UPGRADES.get(kind, {})) == list(range(1, newest(kind)))


@pytest.mark.parametrize("kind, file", [("plant", "plants/oak/plant.json"), ("material", "materials/brick/material.gltf")])
def test_goes_through_each_format_in_turn(kind, file):
    steps = {kind: {1: lambda value: {**value, "seen": [1]}, 2: lambda value: {**value, "seen": [*value["seen"], 2]}}}
    new = upgraded(read(SHARED / file), kind, steps)
    assert new["seen"] == [1, 2]
    assert format_of(new, kind) == 3


def test_says_what_to_do_about_another_format(monkeypatch):
    oak = read(SHARED / "plants/oak/plant.json")
    assert out_of_date(oak, "plant") is None
    assert "Get the latest version" in out_of_date({**oak, "format": 2}, "plant")
    rules = json.loads(json.dumps(schema.load("plant")))
    rules["properties"]["format"]["const"] = 2
    monkeypatch.setattr(schema, "load", lambda name: rules)
    assert out_of_date(oak, "plant") == "is in format 1, and the newest is 2. Run: python3 -m pipeline upgrade"


def test_a_file_without_a_format_is_refused():
    oak = read(SHARED / "plants/oak/plant.json")
    del oak["format"]
    assert out_of_date(oak, "plant") is None
    assert "needs 'format'" in schema.problems(oak, "plant")[0][1]


def test_a_building_from_the_first_format_says_how_each_thing_is_known():
    old = {
        "format": 1,
        "geometry": {
            "type": "GeometryCollection",
            "geometries": [{"type": "Point", "coordinates": [-1, 53]}, {"type": "Polygon"}],
        },
        "properties": {
            "start_date": "1889",
            "sources": ["environment-agency-lidar", "wikipedia"],
            "guessed": ["Height of the porch"],
            "photos": [7],
        },
    }
    new = upgraded(old, "former-building")
    known = new["properties"]["evidence"]
    assert new["geometry"]["type"] == "Point"
    assert known["heights"] == {"basis": "measured", "sources": ["environment-agency-lidar"]}
    assert known["details"] == {"basis": "guess", "note": "Height of the porch"}
    assert known["start_date"] == {"basis": "recorded", "sources": ["wikipedia"]}
    assert new["properties"]["photos"] == ["commons-7"]
    assert not {"sources", "guessed"} & set(new["properties"])


def test_photos_in_an_old_guide_say_where_they_are_from():
    old = {"format": 1, "features": [{"properties": {"photos": [7]}}, {"properties": {}}]}
    assert [f["properties"].get("photos") for f in upgraded(old, "guide")["features"]] == [["commons-7"], None]


def test_a_datapackage_keeps_only_what_the_shared_sources_dont_say():
    shared = shared_sources()["openstreetmap"]
    old = {"format": 1, "sources": [{**shared, "used_for": "Names"}, {**shared, "title": "A part of it", "used_for": "Paths"}]}
    new = upgraded(old, "datapackage")
    assert new["format"] == 2
    assert new["sources"] == [
        {"name": "openstreetmap", "used_for": "Names"},
        {"name": "openstreetmap", "title": "A part of it", "used_for": "Paths"},
    ]


def test_ids_are_gathered_into_one_list():
    facts = {"name": "A", "listing": ["NHLE 1000686", "Cadw PGW(Gm)78(CAE)"], "wikidata": "Q1", "osm": "r2", "wikipedia": "en:A"}
    new = upgraded({"format": 2, "features": [{"id": "a", "properties": facts}, {"id": "b", "properties": {"name": "B"}}]}, "places")
    a, b = (feature["properties"] for feature in new["features"])
    assert a == {
        "name": "A",
        "identifiers": [
            {"scheme": "nhle", "id": "1000686"},
            {"scheme": "cadw", "id": "PGW(Gm)78(CAE)", "type": "park and garden"},
            {"scheme": "wikidata", "id": "Q1"},
            {"scheme": "osm", "id": "relation/2"},
        ],
        "wikipedia": "en:A",
    }
    assert b == {"name": "B"}
    assert as_tags(a) == {key: facts[key] for key in ("listing", "wikidata", "osm")}


def test_an_organisations_ids_are_gathered_into_one_list():
    trust = {"id": "a", "wikidata": "Q1", "org_ids": ["GB-SC-SC039205", "GB-COH-07447221"]}
    new = upgraded({"format": 1, "organisations": [trust, {"id": "b"}]}, "organisations")
    assert new["organisations"] == [
        {
            "id": "a",
            "identifiers": [
                {"scheme": "GB-SC", "id": "SC039205"},
                {"scheme": "GB-COH", "id": "07447221"},
                {"scheme": "wikidata", "id": "Q1"},
            ],
        },
        {"id": "b"},
    ]


def test_names_in_other_languages_are_gathered_next_to_the_name():
    facts = {"name": "Chirk Castle", "country": "Wales", "name:cy": "Castell y Waun"}
    old = {"format": 1, "features": [{"id": "chirk-castle", "properties": facts}, {"id": "iona", "properties": {"name": "Iona"}}]}
    new = upgraded(old, "places")
    assert new["format"] == newest("places")
    chirk, iona = (feature["properties"] for feature in new["features"])
    assert list(chirk.items()) == [("name", "Chirk Castle"), ("other_names", {"cy": ["Castell y Waun"]}), ("country", "Wales")]
    assert iona == {"name": "Iona"}


def test_an_old_guide_is_asked_how_it_knows():
    facts = {"start_date": "1772", "sources": ["wikipedia"], "guessed": ["What grows in each bed"], "photos": [7]}
    new = upgraded({"format": 1, "features": [{"properties": facts}]}, "guide")
    assert new["format"] == newest("guide")
    assert new["features"][0]["properties"] == {
        "start_date": "1772",
        "photos": ["commons-7"],
        "evidence": {
            "position": {"basis": "guess"},
            "start_date": {"basis": "recorded", "sources": ["wikipedia"]},
            "details": {"basis": "guess", "note": "What grows in each bed"},
        },
    }

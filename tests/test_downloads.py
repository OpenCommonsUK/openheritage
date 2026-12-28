"""The plain data files, which other people's programs rely on staying the way docs/data.md says."""

import base64
import json

import numpy as np
import pytest

from pipeline import downloads as d
from pipeline.geo import to_lonlat
from pipeline.place import PLACES, Place, places, read
from pipeline.schema import problems


@pytest.fixture(scope="module")
def place():
    return Place(PLACES / "clumber-park")


@pytest.fixture(scope="module")
def files(place, tmp_path_factory):
    folder = tmp_path_factory.mktemp("built")
    return {path.name: read(path) for path in d.write_downloads(folder, place)}


def test_every_file_follows_its_schema(files):
    for name, value in files.items():
        kind = {"place.json": "place", "credits.json": "credits"}.get(name, "features")
        assert problems(value, f"published-{kind}") == [], name


def test_a_place_links_to_files_that_exist(files):
    named = set(files["place.json"]["files"])
    assert set(files) - {"place.json"} <= named
    assert named - set(files) == {"plants.geojson", "buildings.glb", "former-buildings.glb"}  # made elsewhere


def test_no_building_is_listed_twice_or_left_out(place, files):
    listed = files["buildings.geojson"]["features"]
    ids = [osm for f in listed for osm in f["properties"].get("osm", "").split(";") if osm]
    assert len({f["id"] for f in listed}) == len(listed)
    assert set(place.measured) <= set(ids)
    surveyed = [f["id"] for f in listed if f["id"] in place.measured]
    assert not set(surveyed) & {osm for b in place.buildings for osm in b.osm}


def test_buildings_that_have_gone_are_kept_apart(files):
    assert not any("end_date" in f["properties"] for f in files["buildings.geojson"]["features"])
    for feature in files["former-buildings.geojson"]["features"]:
        assert {"end", "end_date", "today"} <= set(feature["properties"])


def test_photographs_that_buildings_name_are_credited(files):
    credited = {photo["id"] for photo in files["credits.json"]["photos"]}
    for name in ("buildings.geojson", "former-buildings.geojson"):
        for feature in files[name]["features"]:
            assert set(feature["properties"].get("photos", [])) <= credited


def test_plants_come_out_where_they_were_packed(place, tmp_path):
    def pack(kind, *values):
        return base64.b64encode(np.array(values, kind).tobytes()).decode()

    plants = {"kinds": ["oak", "yew"], "west": -100, "south": -50, "kind": pack("u1", 1, 0), "basis": pack("u1", 0, 4)}
    plants |= {"x": pack("<u2", 1000, 1255), "y": pack("<u2", 500, 0), "h": pack("<u2", 200, 50), "r": pack("<u2", 80, 40)}
    (tmp_path / "plants.json").write_text(json.dumps(plants))
    made = read(d.write_plants(tmp_path, place))
    assert problems(made, "published-features") == []
    yew, oak = made["features"]
    assert yew["geometry"]["coordinates"] == pytest.approx(to_lonlat(place.settings["origin"]), abs=1e-6)
    assert yew["properties"]["kind"] == "yew" and yew["properties"]["scientificName"] == "Taxus baccata"
    assert (yew["properties"]["height"], yew["properties"]["spread"]) == (10, 4)
    assert [yew["properties"]["known"], oak["properties"]["known"]] == ["recorded", "guessed"]
    assert {"recorded", "guessed"} <= set(made["known"])


def test_organisations_say_where_they_work():
    made = json.loads(d.every_organisation())
    assert problems(made, "published-organisations") == []
    found = {o["id"]: o for o in made["organisations"]}
    assert found["cadw"]["countries"] == ["Wales"] and found["cadw"]["records"] == []
    assert found["english-heritage"]["records"] == [
        "https://opencharities.uk/ew/1140351",
        "https://opencompanies.uk/company/07447221",
    ]
    assert sum(o["places"] for o in found.values()) >= len(json.loads(d.every_place(set()))["features"])


def test_a_place_names_who_looks_after_it(files):
    assert files["place.json"]["organisations"] == ["national-trust"]
    assert files["place.json"]["operator"] == ["National Trust"]


def test_the_list_links_only_to_places_on_the_map():
    made = json.loads(d.every_place({"clumber-park"}))
    assert problems(made, "published-features") == []
    linked = {f["id"]: f["properties"]["json_url"] for f in made["features"] if "json_url" in f["properties"]}
    assert linked == {"clumber-park": "https://openheritage.uk/places/clumber-park.json"}
    assert len(made["features"]) > len(places())

"""The plain data files, which other people's programs rely on staying the way openheritage.uk/data says."""

import base64
import json

import numpy as np
import pytest
from pipeline.identifiers import FIELDS

from pipeline import downloads as d
from pipeline import schema
from pipeline.place import places, read
from pipeline.schema import problems


@pytest.fixture(scope="module")
def place(clumber_park):
    return clumber_park


@pytest.fixture(scope="module")
def files(place, tmp_path_factory):
    folder = tmp_path_factory.mktemp("built")
    return {path.relative_to(folder).as_posix(): read(path) for path in d.write_downloads(folder, place)}


def test_every_file_follows_its_schema(files):
    for name, value in files.items():
        kind = {"place.json": "place", "credits.json": "credits"}.get(
            name, "feature" if name.startswith("thing/") else "features"
        )
        assert problems(value, f"published-{kind}") == [], name
        assert next(iter(value)) == "$schema" and value["$schema"] == schema.load(f"published-{kind}")["$id"]


def test_a_place_links_to_files_that_exist(files):
    named = set(files["place.json"]["files"])
    assert {name for name in files if "/" not in name} - {"place.json"} <= named
    assert named - set(files) == {"plants.geojson", "history.json", "buildings.glb", "former-buildings.glb"}  # made elsewhere


def test_each_page_has_its_own_data(place, files):
    listed = {thing["json_url"].rpartition("/")[2]: thing for kind in ("things", "viewpoints") for thing in files["place.json"][kind]}
    assert {f"thing/{name}" for name in listed} == {name for name in files if name.startswith("thing/")}
    assert {"chapel.json", "former-clumber-house.json", "lake.json"} <= set(listed)
    whole = {}
    for name in ("buildings.geojson", "former-buildings.geojson", "guide.geojson"):
        whole |= {f["properties"]["url"]: f for f in files[name]["features"] if "url" in f["properties"]}
    for name, thing in listed.items():
        alone, among = files[f"thing/{name}"], whole[thing["url"]]
        links = {key: alone[key] for key in ("url", "json_url")}
        assert links == {key: thing[key] for key in links}
        links |= {"model_url": alone["model_url"]} if "model_url" in alone else {}
        assert (alone["id"], alone["geometry"]) == (among["id"], among["geometry"])
        assert alone["properties"] | links == among["properties"]
        named = {s["name"] for s in alone["sources"]}
        assert named == set(among["properties"]["sources"])
        assert named or alone["properties"].get("group") == "Viewpoints"  # a spot can be chosen on the map
        assert [photo["id"] for photo in alone["photos"]] == among["properties"].get("photos", [])


def test_models_are_easy_to_find(files):
    here = "https://openheritage.uk/place/clumber-park"
    standing, gone = f"{here}/buildings.glb", f"{here}/former-buildings.glb"
    top = files["place.json"]
    assert (top["model_url"], top["former_model_url"]) == (standing, gone)
    assert {standing, gone} <= {file["url"] for file in top["files"].values()}
    assert files["thing/chapel.json"]["model_url"] == standing
    assert files["thing/former-clumber-house.json"]["model_url"] == gone
    for name, thing in files.items():
        if name.startswith("thing/"):
            assert ("model_url" in thing) == ("model" in thing["properties"]), name


def test_a_place_links_to_no_model_of_what_has_gone_if_none_is_drawn(place, monkeypatch):
    drawn = [b for b in place.buildings if b.former]
    assert "former_model_url" in d.about(place)
    for building in drawn:
        monkeypatch.delitem(building.feature, "model", raising=False)
    top = d.about(place)
    assert "former_model_url" not in top and "former-buildings.glb" not in top["files"]
    assert "former-buildings.geojson" in top["files"]


def test_something_added_to_what_was_not_measured_has_the_name_of_its_own_node(files):
    assert files["thing/walled-garden-gate-piers.json"]["properties"]["model"] == "walled-garden-gate-piers/details"


def test_walks_come_out_where_they_were_drawn(place, tmp_path):
    parkrun = next(walk for walk in place.settings["walks"] if walk["id"] == "parkrun")
    line = [0, 0, 100, 50, 100, 80]
    (tmp_path / "walks.json").write_text(json.dumps([{"id": parkrun["osm"], "full": "The run", "km": 2.9, "parts": [line]}]))
    (path,) = d.write_walks(tmp_path, place)
    made = read(path)
    assert path.relative_to(tmp_path).as_posix() == "walk/parkrun.json"
    assert problems(made, "published-feature") == []
    assert made["url"] == "https://openheritage.uk/place/clumber-park/walk/parkrun"
    assert made["geometry"]["coordinates"][0][0] == pytest.approx(place.grid.to_lonlat(place.settings["origin"]), abs=1e-6)
    assert (made["properties"]["distance"], made["properties"]["mapped_distance"], made["properties"]["laps"]) == (5, 2.9, 2)


def test_no_building_is_listed_twice_or_left_out(place, files):
    listed = files["buildings.geojson"]["features"]
    entries = [entry for f in listed for entry in f["properties"].get("identifiers", [])]
    ids = [each["id"][0] + each["id"].partition("/")[2] for each in entries if each["scheme"] == "osm"]
    assert len({f["id"] for f in listed}) == len(listed)
    assert set(place.measured) <= set(ids)
    surveyed = [f["id"] for f in listed if f["id"] in place.measured]
    assert not set(surveyed) & {osm for b in place.buildings for osm in b.osm}


def test_everything_has_its_ids_in_one_list(files):
    for name, file in files.items():
        for feature in file.get("features", [file] if name.startswith("thing/") else []):
            facts = feature["properties"]
            for each in (facts, *facts.get("parts", [])):
                assert not {*FIELDS} & {*each, *each.get("evidence", {})}, (name, feature["id"])
    chapel = files["thing/chapel.json"]["properties"]["identifiers"]
    assert {"scheme": "osm", "id": "way/135475998", "url": "https://www.openstreetmap.org/way/135475998"} in chapel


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
    assert yew["geometry"]["coordinates"] == pytest.approx(place.grid.to_lonlat(place.settings["origin"]), abs=1e-6)
    assert yew["properties"]["kind"] == "yew" and yew["properties"]["scientificName"] == "Taxus baccata"
    assert (yew["properties"]["height"], yew["properties"]["spread"]) == (10, 4)
    assert [yew["properties"]["known"], oak["properties"]["known"]] == ["recorded", "guessed"]
    assert {"recorded", "guessed"} <= set(made["known"])
    # A place as wide as Canna is counted in longer steps
    twice = {"step": 0.2, "west": -200, "south": -100}
    (tmp_path / "plants.json").write_text(json.dumps(plants | twice))
    assert read(d.write_plants(tmp_path, place))["features"][0]["geometry"] == yew["geometry"]


def test_the_far_side_of_a_wide_place_can_be_counted_to():
    pytest.importorskip("scipy")
    from pipeline.landscape.features import step_for

    assert step_for(6000) == 0.1
    for length in (7000, 10200, 40000):
        assert length / step_for(length) <= 65535


def test_organisations_say_where_they_work():
    made = json.loads(d.every_organisation())
    assert problems(made, "published-organisations") == []
    found = {o["id"]: o for o in made["organisations"]}
    assert found["cadw"]["countries"] == ["Wales"] and found["cadw"]["identifiers"][0]["scheme"] == "wikidata"
    assert found["english-heritage"]["identifiers"] == [
        {"scheme": "GB-CHC", "id": "1140351", "url": "https://opencharities.uk/ew/1140351"},
        {"scheme": "GB-COH", "id": "07447221", "url": "https://opencompanies.uk/company/07447221"},
        {"scheme": "wikidata", "id": "Q936287", "url": "https://www.wikidata.org/wiki/Q936287"},
    ]
    assert sum(o["places"] for o in found.values()) >= len(json.loads(d.every_place(set()))["features"])


def test_kinds_of_plant_have_ids_in_other_lists():
    made = json.loads(d.every_plant())
    assert problems(made, "published-plants") == []
    found = {plant["id"]: plant for plant in made["plants"]}
    assert found["yew"] == {
        "id": "yew",
        "vernacularName": "Yew",
        "scientificName": "Taxus baccata",
        "group": "tree",
        "identifiers": [
            {"scheme": "col", "id": "5527N", "url": "https://www.catalogueoflife.org/data/taxon/5527N"},
            {"scheme": "wikidata", "id": "Q179729", "url": "https://www.wikidata.org/wiki/Q179729"},
        ],
    }
    assert [entry["name"] for entry in found["oak"]["identifiers"]] == ["Quercus robur"] * 2 + ["Quercus petraea"] * 2
    assert "identifiers" not in found["broadleaf"]  # it stands for a kind that nobody recorded


def test_a_place_names_who_looks_after_it(files):
    assert files["place.json"]["organisations"] == ["national-trust"]
    assert files["place.json"]["operator"] == ["National Trust"]


def test_the_list_links_only_to_places_on_the_map():
    made = json.loads(d.every_place({"clumber-park"}))
    assert problems(made, "published-places") == []
    linked = {f["id"]: f["properties"]["json_url"] for f in made["features"] if "json_url" in f["properties"]}
    assert linked == {"clumber-park": "https://openheritage.uk/place/clumber-park.json"}
    assert len(made["features"]) > len(places())


def test_the_area_of_a_model_is_in_square_metres(files):
    size = 5600 * 6000  # Clumber Park's `extent`, from side to side and top to bottom
    assert files["place.json"]["area"]["model"] == size
    listed = json.loads(d.every_place({"clumber-park"}))["features"]
    areas = {f["id"]: f["properties"].get("area", {}) for f in listed}
    assert {slug: area["model"] for slug, area in areas.items() if "model" in area} == {"clumber-park": size}


def test_the_area_of_a_model_goes_beside_that_of_the_building():
    settings = {"extent": [0, 0, 100, 200]}
    assert d.area({"area": {"building": 50}}, settings) == {"area": {"building": 50, "model": 20000}}
    assert d.area({}, settings) == {"area": {"model": 20000}}


def test_a_place_can_be_found_by_an_id_it_used_to_have(monkeypatch):
    barn = {"properties": {"old_ids": ["the-old-barn", "barn"]}}
    monkeypatch.setattr(d, "place_list", lambda: {"the-barn": barn, "a-house": {"properties": {}}})
    assert json.loads(d.renamed()) == {"the-old-barn": "the-barn", "barn": "the-barn"}

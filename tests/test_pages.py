"""What search engines are told, which has to be true of each thing and lead to addresses that work."""

import json
import re

import pytest

from pipeline.downloads import about
from pipeline.page import make_page
from pipeline.pages import _credit, _model_of, pages
from pipeline.place import PLACES, ROOT, Place, organisations


@pytest.fixture(scope="module")
def made(clumber):
    return pages(clumber[0], make_page(*clumber))


def test_everything_with_a_name_has_an_address(made):
    place = Place(PLACES / "clumber-park")
    assert set(made["things"]) == {b.id for b in place.buildings} | {f["id"] for f in place.guide}
    assert set(made["walks"]) == {w["id"] for w in place.settings["walks"]}
    for name, thing in [*made["things"].items(), *((f"walk/{name}", walk) for name, walk in made["walks"].items())]:
        page, about = thing["schema_org"]["@graph"][:2]
        assert page["url"] == about["url"] == f"https://openheritage.uk/place/clumber-park/{name}"
        assert page["mainEntity"]["@id"] == about["@id"]
        assert thing["name"] and thing["description"]


def test_what_has_gone_is_not_said_to_stand(made):
    house = made["things"]["former-clumber-house"]
    about = house["schema_org"]["@graph"][1]
    assert about["name"] == "Site of Clumber House" and about["@type"] == ["Place"]
    assert house["description"].startswith("Demolished in 1938. ")


def test_a_place_holds_its_things_and_its_data(made):
    page, place, data, model = made["place"]["schema_org"]["@graph"]
    assert place["@id"] == "https://openheritage.uk/place/clumber-park#place"  # by which site/worker/schema-org.js finds it
    assert place["subjectOf"]["@id"] == model["@id"] and model["about"]["@id"] == place["@id"]
    held = {thing["name"] for thing in place["containsPlace"]}
    assert {"Carburton Lodges", "Clumber Lake", "Site of Clumber House"} <= held
    assert "History Walk" not in held  # a walk isn't a place
    assert len(data["distribution"]) == 9 and len(model["encoding"]) == 2


def test_a_building_says_where_its_own_model_is(made):
    for name, file in (("chapel", "buildings.glb"), ("former-clumber-house", "former-buildings.glb")):
        _, about, model = made["things"][name]["schema_org"]["@graph"]
        assert model["@type"] == "3DModel" and model["@id"] == about["subjectOf"]["@id"]
        assert model["isPartOf"]["@id"] == "https://openheritage.uk/place/clumber-park#model"
        assert [one["contentUrl"].rsplit("/", 1)[1] for one in model["encoding"]] == [file]
    assert len(made["things"]["cedar-avenue"]["schema_org"]["@graph"]) == 2  # trees, which aren't in those files


def test_a_scan_keeps_its_own_licence_and_credit():
    place = Place(PLACES / "devenish-monastic-site")
    cross = next(b for b in place.buildings if b.id == "high-cross")
    model = _model_of(place, about(place), cross, {"@id": "x#place", "url": "x"})
    assert model["license"] == "https://creativecommons.org/licenses/by/4.0/" and "creator" not in model
    assert model["creditText"].startswith("Devenish Island by Pete the Geek")
    assert model["encoding"][0]["contentUrl"].endswith("/scans.glb") and model["encoding"][0]["license"].endswith("/sources")


def test_the_sources_page_is_about_the_data(made):
    page, data = made["sources"]["schema_org"]["@graph"]
    assert page["url"] == "https://openheritage.uk/place/clumber-park/sources"
    where = data["spatialCoverage"]  # Google wants a whole Place here, not only its @id
    assert where["@type"] == "Place" and where["name"] == "Clumber Park" and where["geo"]["latitude"]
    assert data["@type"] == "Dataset" and data["@id"] == made["place"]["schema_org"]["@graph"][2]["@id"]


def test_photographs_say_their_licence_and_who_took_them(made):
    chapel = made["things"]["chapel"]["schema_org"]["@graph"][1]
    assert chapel["@type"] == ["LandmarksOrHistoricalBuildings", "Church"]
    for image in chapel["image"]:
        assert image["contentUrl"].startswith("https://openheritage.uk/place/clumber-park/photo/")
        assert image["acquireLicensePage"].startswith("https://")
        assert image["creator"] == {"@type": "Person", "name": image["creditText"]}
        assert image["copyrightNotice"] == f"© {image['creditText']}"
    assert "https://creativecommons.org/licenses/by-sa/2.0/" in {image.get("license") for image in chapel["image"]}
    assert "null" not in json.dumps(made)


def test_a_photograph_claims_only_the_copyright_we_know_of():
    assert _credit({"by": "Unknown", "license": "LicenseRef-public-domain"}) == {
        "creditText": None,
        "creator": None,
        "copyrightNotice": "Public domain",
    }
    assert _credit({"by": "Unknown", "license": "CC-BY-4.0"})["copyrightNotice"] is None
    assert _credit({"by": "Andy Li", "license": "CC0-1.0"})["copyrightNotice"] == "No rights reserved (CC0)"
    assert _credit({"by": "Scottish Government", "license": "CC-BY-2.0"})["creator"]["@type"] == "Organization"


def test_the_organisations_icons_are_square():
    icons = {path.stem: path.read_text(encoding="utf-8") for path in (ROOT / "site" / "public" / "img" / "logos").glob("*.svg")}
    assert set(icons) <= set(organisations())
    named = re.findall(r"^  '([^']+)',$", (ROOT / "site" / "worker" / "logos.js").read_text(encoding="utf-8"), re.M)
    assert named == sorted(icons)
    for name, icon in icons.items():
        _, _, width, height = re.search(r'viewBox="([^"]+)"', icon)[1].split()
        assert width == height, name
        assert "<script" not in icon and "<image" not in icon, name


def test_the_agents_icons_are_square_and_there():
    icons = {path.stem: path.read_text(encoding="utf-8") for path in (ROOT / "site" / "public" / "img" / "agents").glob("*.svg")}
    worker = (ROOT / "site" / "worker" / "contributors.js").read_text(encoding="utf-8")
    assert {*re.findall(r"^  \[/.*, '([^']+)'\],$", worker, re.M), "by-hand", "other"} == set(icons)
    for name, icon in icons.items():
        assert 'viewBox="0 0 24 24"' in icon and "<script" not in icon and "<image" not in icon, name


def test_the_map_is_told_who_looks_after_a_place(clumber):
    trust = {"id": "national-trust", "name": "National Trust", "website": "https://www.nationaltrust.org.uk/"}
    assert make_page(*clumber)["organisations"] == [trust]


def test_names_in_other_languages_say_which_language_they_are_in(clumber, monkeypatch):
    place, scene = clumber
    names = {"cy": ["Castell y Waun"], "ga": ["Clochán an Aifir", "Clochán na bhFomhórach"]}
    monkeypatch.setitem(place.facts["properties"], "other_names", names)
    page = make_page(place, scene)
    found = pages(place, page)["place"]
    assert page["other_names"] == found["other_names"] == place.facts["properties"]["other_names"]

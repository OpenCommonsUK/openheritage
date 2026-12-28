"""What search engines are told, which has to be true of each thing and lead to addresses that work."""

import json

import pytest

from pipeline.page import make_page
from pipeline.pages import pages
from pipeline.place import PLACES, Place
from pipeline.scene import Scene


@pytest.fixture(scope="module")
def made():
    place = Place(PLACES / "clumber-park")
    return pages(place, make_page(place, Scene(place).everything()))


def test_everything_with_a_name_has_an_address(made):
    place = Place(PLACES / "clumber-park")
    assert set(made["things"]) == {b.id for b in place.buildings} | {f["id"] for f in place.guide}
    assert set(made["walks"]) == {w["id"] for w in place.settings["walks"]}
    for name, thing in [*made["things"].items(), *((f"walk/{name}", walk) for name, walk in made["walks"].items())]:
        page, about = thing["schema_org"]["@graph"]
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
    assert place["@type"] == ["LandmarksOrHistoricalBuildings", "Park"]
    assert "https://www.wikidata.org/entity/Q5136607" in place["sameAs"]
    assert place["sameAs"][0] == "https://www.nationaltrust.org.uk/visit/nottinghamshire-lincolnshire/clumber-park"
    held = {thing["name"] for thing in place["containsPlace"]}
    assert {"Carburton Lodges", "Clumber Lake", "Site of Clumber House"} <= held
    assert "History Walk" not in held  # a walk isn't a place
    assert len(data["distribution"]) == 8 and len(model["encoding"]) == 2


def test_the_sources_page_is_about_the_data(made):
    page, data = made["sources"]["schema_org"]["@graph"]
    assert page["url"] == "https://openheritage.uk/place/clumber-park/sources"
    assert data["@type"] == "Dataset" and data["@id"] == made["place"]["schema_org"]["@graph"][2]["@id"]


def test_photographs_say_their_licence_and_who_took_them(made):
    chapel = made["things"]["chapel"]["schema_org"]["@graph"][1]
    assert chapel["@type"] == ["LandmarksOrHistoricalBuildings", "Church"]
    for image in chapel["image"]:
        assert image["contentUrl"].startswith("https://openheritage.uk/place/clumber-park/photos/")
        assert image["acquireLicensePage"].startswith("https://")
    assert "https://creativecommons.org/licenses/by-sa/2.0/" in {image.get("license") for image in chapel["image"]}
    assert "null" not in json.dumps(made)

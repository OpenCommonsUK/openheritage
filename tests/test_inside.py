"""Places that are drawn in the model of another, which nobody has to say anywhere."""

import json

import pytest

from pipeline import downloads, inside
from pipeline.place import place_list
from pipeline.schema import problems


@pytest.fixture(scope="module")
def found():
    return inside.drawn_in()


def test_places_are_found_in_the_models_of_others(found):
    assert found["tower-bridge"] == ("tower-of-london", "tower-bridge")
    assert found["glenfinnan-viaduct"] == ("glenfinnan-monument", "viaduct")  # it has another id there
    assert found["conwy-town-wall"] == ("conwy-castle", "town-walls")  # and not one of the pieces it is drawn in


def test_what_is_only_on_the_skyline_is_not_in_a_model(found):
    assert "york-minster" not in found


def test_a_place_with_a_model_of_its_own_is_shown_there(found):
    assert "tower-of-london" not in found
    assert "tower-bridge" not in inside.drawn_in(["tower-of-london", "tower-bridge"])
    assert inside.drawn_in(["clumber-park"]).get("tower-bridge") is None  # the Tower isn't on the map yet


def fake(monkeypatch, places, guide):
    monkeypatch.setattr(inside, "place_list", lambda: {k: {"properties": {"identifiers": v}} for k, v in places.items()})
    monkeypatch.setattr(inside, "_guide", lambda slug: guide)


BRIDGE = [{"scheme": "wikidata", "id": "Q1"}, {"scheme": "nhle", "id": "7"}]


def test_a_list_number_alone_is_not_enough(monkeypatch):
    fake(monkeypatch, {"bridge": BRIDGE}, [("gate", {"listing": ["NHLE 7"]})])
    assert inside.matches(["castle"]) == {}


def test_an_id_that_two_places_have_says_nothing(monkeypatch):
    fake(monkeypatch, {"bridge": BRIDGE, "other": BRIDGE}, [("span", {"wikidata": "Q1"})])
    assert inside.matches(["castle"]) == {}


def test_two_matches_that_are_as_good_are_left_out(monkeypatch):
    fake(monkeypatch, {"bridge": BRIDGE}, [("east", {"wikidata": "Q1"}), ("west", {"wikidata": "Q1"})])
    assert len(inside.matches(["castle"])["bridge"]) == 2
    assert inside.drawn_in(["castle"]) == {}


def test_the_list_says_whose_model_it_is_in():
    shown = ["tower-of-london"]
    published = json.loads(downloads.every_place(shown))
    listed = {f["id"]: f["properties"] for f in published["features"]}
    bridge = listed["tower-bridge"]
    assert bridge["url"] == "https://openheritage.uk/place/tower-bridge"
    assert bridge["model_in"] == {
        "place": "tower-of-london",
        "name": place_list()["tower-of-london"]["properties"]["name"],
        "thing": "tower-bridge",
        "json_url": "https://openheritage.uk/place/tower-of-london/tower-bridge.json",
    }
    assert "model_in" not in listed["tower-of-london"] and "url" not in listed["york-minster"]
    assert problems(published, "published-places") == []

"""The official boundary of a place, from the lists of scheduled monuments and registered parks."""

import pytest
from pipeline import areas, boundaries as b
from pipeline.place import place_list
from shapely.geometry import box

HERE = box(-0.001, -0.001, 0.001, 0.001)


def place(slug, *numbers, at=(0, 0)):
    ids = [{"scheme": "nhle", "id": number, "type": "scheduled monument"} for number in numbers]
    return {"id": slug, "geometry": {"type": "Point", "coordinates": at}, "properties": {"name": slug, "identifiers": ids}}


@pytest.fixture
def found(monkeypatch):
    pieces = {"1": [HERE], "2": [HERE], "3": [HERE, box(1, 1, 2, 2)], "4": [HERE]}
    known = {("nhle", "scheduled monument", number): some for number, some in pieces.items()}
    monkeypatch.setattr(b, "_ask", lambda entries: {entry: known[entry] for entry in entries if entry in known})


def test_a_place_with_one_boundary_has_it(found):
    assert b.boundaries([place("fort", "1")]) == {"fort": (HERE, "National Heritage List for England")}


def test_doubtful_boundaries_are_left_out(found):
    two_numbers, in_pieces, far = place("a", "1", "4"), place("b", "3"), place("c", "2", at=(0.1, 0.1))
    assert b.boundaries([two_numbers, in_pieces, far, place("d", "9"), place("glastonbury-tor", "1")]) == {}
    assert b.boundaries([place("a", "1"), place("b", "1")]) == {}  # one boundary round two places


def test_the_list_agrees():
    places = place_list()
    assert set(b.NOT_IT) <= set(places)
    assert not [slug for slug in b.NOT_IT if "site" in places[slug]["properties"].get("area", {})]
    for slug, feature in places.items():
        area = feature["properties"].get("area", {})
        assert area.get("site", 1e9) > area.get("building", 0), slug
        assert set(area) == set(feature["properties"].get("area_source", {})), slug


def test_a_boundary_smaller_than_the_building_is_left_out(monkeypatch, tmp_path):
    house, fort = place("house", "1"), place("fort", "2")
    house["properties"]["identifiers"].append({"scheme": "osm", "id": "way/1"})
    path = tmp_path / "places.geojson"
    monkeypatch.setattr(areas, "PLACE_LIST", path)
    monkeypatch.setattr(areas, "read", lambda _: {"features": [house, fort]})
    monkeypatch.setattr(areas, "text_of", lambda path, value: "")
    monkeypatch.setattr(areas, "_ask", lambda ids: {"way/1": {}})
    monkeypatch.setattr(areas, "footprint", lambda thing: 10**9 if thing is not None else None)
    monkeypatch.setattr(areas, "boundaries", lambda features: {"house": (HERE, "Cadw"), "fort": (HERE, "Cadw")})
    assert areas.measure() == {"building": 1, "site": 1}
    assert house["properties"]["area"] == {"building": 10**9}
    assert fort["properties"]["area_source"] == {"site": "Cadw"}

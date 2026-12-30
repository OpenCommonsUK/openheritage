"""The area of a place's main building, from its outline on OpenStreetMap."""

import pytest
from pipeline.areas import NOT_IT, footprint
from pipeline.place import place_list


def ring(size, middle=(0.0, 0.0)):
    """A square that many metres across, beside the equator, where a degree is about the same both ways."""
    x, y, half = *middle, size / 2 / 111_320
    return [{"lon": x + a * half, "lat": y + b * half} for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1), (-1, -1))]


def way(size=20, **tags):
    return {"type": "way", "geometry": ring(size), "tags": {"building": "yes"} | tags}


def test_a_building_is_measured():
    assert footprint(way()) == pytest.approx(400, rel=0.01)


def test_a_courtyard_is_left_out():
    members = [{"type": "way", "role": role, "geometry": ring(size)} for role, size in (("outer", 20), ("inner", 10))]
    whole = {"type": "relation", "members": members, "tags": {"type": "multipolygon", "building": "yes"}}
    assert footprint(whole) == pytest.approx(300, rel=0.01)


def test_grounds_ruins_and_lines_are_left_out():
    assert footprint(None) is None
    assert footprint(way(building="no", leisure="park")) is None
    assert footprint(way(building="ruins")) is None
    assert footprint(way(building="ship")) is None
    assert footprint(way(ruins="yes")) is None
    assert footprint(way(historic="archaeological_site")) is None
    assert footprint({**way(), "geometry": ring(20)[:-1]}) is None


def test_ruins_and_places_whose_id_is_something_else_have_no_area():
    places = place_list()
    assert set(NOT_IT) <= set(places)
    measured = {slug: f["properties"] for slug, f in places.items() if "building" in f["properties"].get("area", {})}
    assert not set(NOT_IT) & set(measured)
    assert not [slug for slug, facts in measured.items() if "ruin" in facts.get("tags", [])]

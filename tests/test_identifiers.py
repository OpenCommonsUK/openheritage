"""The ids that places have in other lists."""

import json

import pytest

from pipeline import schema
from pipeline.identifiers import as_tags, from_tags, published, with_urls
from pipeline.place import place_list


def wrong(**entry):
    facts = {"name": "A", "organisations": ["cadw"], "country": "Wales", "identifiers": [entry]}
    feature = {"type": "Feature", "id": "a", "geometry": {"type": "Point", "coordinates": [-3, 52]}, "properties": facts}
    whole = {"type": "FeatureCollection", "format": schema.load("places")["properties"]["format"]["const"], "features": [feature]}
    return json.dumps(schema.problems(whole, "places"))


@pytest.mark.parametrize(
    "scheme, good, bad",
    [
        ("nhle", "1000686", "NHLE 1000686"),
        ("hes", "LB4715", "4715"),
        ("cadw", "PGW(Gm)78(CAE)", "PGW78"),
        ("cadw", "AN001", "A1"),
        ("nismr", "ANT001:002", "ANT1:2"),
        ("dfc", "HB13/17/001AA", "HB26/50/1"),
        ("wikidata", "Q1", "1"),
        ("osm", "way/135475998", "w135475998"),
    ],
)
def test_each_scheme_writes_its_ids_one_way(scheme, good, bad):
    assert wrong(scheme=scheme, id=good) == "[]"
    assert "uch as" in wrong(scheme=scheme, id=bad)


@pytest.mark.parametrize(
    "scheme, good, bad",
    [
        ("GB-CHC", "205846", "GB-CHC-205846"),
        ("GB-SC", "SC007410", "007410"),
        ("GB-NIC", "100001", "NIC100001"),
        ("GB-COH", "07447221", "7447221"),
        ("wikidata", "Q1", "1"),
    ],
)
def test_each_register_of_organisations_writes_its_ids_one_way(scheme, good, bad):
    def wrong(number):
        body = {"id": "a", "name": "A", "type": "charity", "website": "https://a.example/"}
        body["identifiers"] = [{"scheme": scheme, "id": number}]
        wanted = schema.load("organisations")["properties"]["format"]["const"]
        return json.dumps(schema.problems({"format": wanted, "organisations": [body]}, "organisations"))

    assert wrong(good) == "[]"
    assert "uch as" in wrong(bad)


def test_an_entry_says_only_what_we_know():
    assert "isn't one of the choices" in wrong(scheme="nhle", id="1000686", type="castle")
    assert "url" in wrong(scheme="nhle", id="1000686", url="https://example.com")  # it is added when the list is published


def test_every_place_has_the_same_ids_as_tags():
    found = [facts["properties"] for facts in place_list().values() if "identifiers" in facts["properties"]]
    assert found
    for facts in found:
        plain = [{key: entry[key] for key in ("scheme", "id")} for entry in facts["identifiers"]]
        again = [{key: entry[key] for key in ("scheme", "id")} for entry in from_tags(as_tags(facts))]
        assert again == plain  # which also says that they are in our order, and that nothing is lost


def test_what_is_published_about_a_building_has_one_list():
    known = {"basis": "recorded", "sources": ["historic-england-list"]}
    tags = {"name": "A", "osm": "w1;r2", "openmap_local": "os-1-2", "listing": ["HES LB1"], "evidence": {"listing": known}}
    assert published(tags) == {
        "name": "A",
        "identifiers": [
            {"scheme": "hes", "id": "LB1", "type": "listed building"},
            {"scheme": "osm", "id": "way/1", "url": "https://www.openstreetmap.org/way/1"},
            {"scheme": "osm", "id": "relation/2", "url": "https://www.openstreetmap.org/relation/2"},
            {"scheme": "openmap_local", "id": "os-1-2"},
        ],
        "evidence": {"identifiers": known},
    }
    assert published({"name": "B"}) == {"name": "B"}


def test_addresses_are_only_given_where_they_last():
    ids = from_tags({"listing": ["NHLE 1000686", "HES LB4715"], "wikidata": "Q1", "osm": "n2"})
    assert [entry.get("url") for entry in with_urls({"identifiers": ids})["identifiers"]] == [
        "https://historicengland.org.uk/listing/the-list/list-entry/1000686",
        None,
        "https://www.wikidata.org/wiki/Q1",
        "https://www.openstreetmap.org/node/2",
    ]

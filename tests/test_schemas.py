"""What openheritage.uk answers has to follow the schema that it links to."""

import re
from urllib.parse import urljoin

import pytest
from site_answers import HERE, address, ask

from pipeline.schema import SCHEMAS, load, problems

FOLLOWS = {
    "/places.geojson": "places",
    "/organisations.json": "organisations",
    "/plants.json": "plants",
    "/contributors.json": "contributors",
    "/sources.json": "sources",
    "/nation/wales.json": "nation",
    "/nation/northern-ireland.json": "nation",
    "/nation/england/nottinghamshire.json": "county",
    "/nation/northern-ireland/newry-mourne-and-down.json": "county",
    "/organisation/cadw.json": "organisation",
    "/organisation/national-trust.json": "organisation",
    "/tags.json": "tags",
    "/tag/castle.json": "tag",
    "/search.json?q=castle": "search",
    "/search.json?q=castle&page=2": "search",
    "/search.json?q=former+clumber": "search",
    "/search.json?q=walk+near+clumber+park": "search",
    "/search.json": "search",
    "/place/chirk-castle.json": "place",  # it has no model, so the Worker makes this one
    "/place/avebury.json": "place",  # and this one has photographs
    "/place/kenilworth-castle.json": "place",  # and this one a video
    f"/{HERE}.json": "place",
    f"/{HERE}/chapel.json": "feature",
    f"/{HERE}/former-clumber-house.json": "feature",
    f"/{HERE}/walled-garden.json": "feature",
    f"/{HERE}/walk/parkrun.json": "feature",
    f"/{HERE}/buildings.geojson": "features",
    f"/{HERE}/former-buildings.geojson": "features",
    f"/{HERE}/guide.geojson": "features",
    f"/{HERE}/credits.json": "credits",
    f"/{HERE}/sources.json": "credits",
    f"/{HERE}/history.json": "history",
}


@pytest.fixture(scope="module")
def answers(published):
    return ask(published, [*FOLLOWS, *(address(path) for path in SCHEMAS.glob("*.schema.json"))])


@pytest.mark.parametrize("path", FOLLOWS)
def test_every_answer_follows_the_schema_it_links_to(answers, path):
    answer, name = answers[path], f"published-{FOLLOWS[path]}"
    schema = f"https://openheritage.uk/schema/{FOLLOWS[path]}.json"
    assert answer["status"] == 200
    assert next(iter(answer["body"])) == "$schema" and answer["body"]["$schema"] == schema
    assert answer["link"] == f'<{schema}>; rel="describedby"; type="application/schema+json"'
    assert problems(answer["body"], name) == []


def test_the_answers_are_not_empty(answers):
    assert len(answers["/search.json?q=castle"]["body"]["results"]) == 100
    assert answers["/search.json?q=castle&page=2"]["body"]["results"]
    assert answers["/search.json?q=former+clumber"]["body"]["things"]
    assert answers["/search.json?q=walk+near+clumber+park"]["body"]["near"]["name"] == "Clumber Park"
    assert answers["/place/avebury.json"]["body"]["photos"]
    assert answers["/place/kenilworth-castle.json"]["body"]["videos"]
    assert answers["/organisation/cadw.json"]["body"]["places"] and answers["/sources.json"]["body"]["sources"]


def test_a_place_says_where_its_laser_survey_is_whether_or_not_it_has_a_model(answers):
    for slug in ("clumber-park", "avebury"):
        body = answers[f"/place/{slug}.json"]["body"]
        files = body["laser_survey"]["files"]
        assert files["ground.tif"]["url"] == f"https://files.openheritage.uk/place/{slug}/laser/ground.tif"
        assert files["points-2020.laz"]["title"] == "The points that the laser measured in 2020"
        assert list(body).index("laser_survey") == list(body).index("things") - 1
    assert "laser_survey" not in answers["/place/chirk-castle.json"]["body"]


def test_every_schema_is_at_the_address_it_gives_as_its_own(answers):
    served = {f"https://openheritage.uk{path}" for path in answers if path.startswith("/schema/")}
    assert len(served) == len(list(SCHEMAS.glob("*.schema.json")))  # no two have the same address
    for path in SCHEMAS.glob("*.schema.json"):
        answer, name = answers[address(path)], path.name.removesuffix(".schema.json")
        place = name.removeprefix("published-") if name.startswith("published-") else f"repository/{name}"
        assert answer["status"] == 200 and answer["body"]["$id"] == f"https://openheritage.uk/schema/{place}.json"
        for ref in re.findall(r'"\$ref": "([^#"]+)', path.read_text(encoding="utf-8")):
            whole = urljoin(answer["body"]["$id"], ref)
            assert whole in served or whole.startswith(("https://geojson.org/", "https://datapackage.org/")), ref


def test_every_fact_about_a_place_is_in_the_published_schema():
    facts = load("places")["properties"]["features"]["items"]["properties"]["properties"]["properties"]
    assert set(facts) | {"operator", "model_in"} == set(load("published-common")["$defs"]["place_facts"]["properties"])


def test_a_search_finds_everything_in_a_place_that_has_an_address(published, answers):
    """What the search is told comes straight from git, so it has to be the same as what is built."""
    body = answers[f"/{HERE}.json"]["body"]
    ids = [thing["url"].split(f"{HERE}/")[1] for thing in body["things"] + body["walks"]]
    listed = published["things.json"]["clumber-park"]
    assert sorted(thing["id"] for thing in listed) == sorted(ids)
    assert next(t for t in listed if t["id"] == "former-clumber-house")["former"] == "Demolished in 1938"
    assert next(t for t in listed if t["id"] == "chapel")["architect"] == "George Frederick Bodley"

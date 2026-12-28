"""What openheritage.uk answers has to follow the schema that it links to."""

import json
import re
import subprocess
from urllib.parse import urljoin

import pytest

from pipeline import downloads as d
from pipeline.place import PLACES, ROOT, Place, read
from pipeline.schema import SCHEMAS, load, problems

HERE = "place/clumber-park"
WALK = {"id": "r1", "full": "The run", "km": 2.9, "parts": [[0, 0, 100, 50, 100, 80]]}
FOLLOWS = {
    "/places.geojson": "places",
    "/organisations.json": "organisations",
    "/sources.json": "sources",
    "/nation/wales.json": "nation",
    "/nation/northern-ireland.json": "nation",
    "/organisation/cadw.json": "organisation",
    "/organisation/national-trust.json": "organisation",
    "/search.json?q=castle": "search",
    "/search.json?q=castle&page=2": "search",
    "/search.json": "search",
    "/place/chirk-castle.json": "place",  # it has no model, so the Worker makes this one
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
}


def address(path):
    """Where a schema is on the site."""
    return read(path)["$id"].removeprefix("https://openheritage.uk")


@pytest.fixture(scope="module")
def answers(tmp_path_factory):
    """Every address above, answered by the real Worker from what the pipeline really publishes."""
    folder, place = tmp_path_factory.mktemp("built"), Place(PLACES / "clumber-park")
    files = {f"{HERE}/model/{path.relative_to(folder).as_posix()}": read(path) for path in d.write_downloads(folder, place)}
    parkrun = next(walk for walk in place.settings["walks"] if walk["id"] == "parkrun")
    (folder / "walks.json").write_text(json.dumps([WALK | {"id": parkrun["osm"]}]))
    files |= {f"{HERE}/landscape/walk/{path.name}": read(path) for path in d.write_walks(folder, place)}
    files[f"{HERE}/latest.json"] = {kind: kind for kind in ("model", "landscape", "photo")}
    files["places.geojson"] = json.loads(d.every_place({"clumber-park"}))
    files["organisations.json"] = json.loads(d.every_organisation())
    schemas = {address(path): read(path) for path in SCHEMAS.glob("*.schema.json")}
    files |= {name.removeprefix("/"): value for name, value in schemas.items()}
    asked = json.dumps({"files": files, "paths": [*FOLLOWS, *schemas]})
    # The Worker is built with build/site-version.js, which wrangler and `npm test` write first. So do we.
    subprocess.run(["node", str(ROOT / "worker" / "version.mjs")], check=True)
    command = ["node", str(ROOT / "tests" / "answers.mjs")]
    return json.loads(subprocess.run(command, input=asked, capture_output=True, text=True, check=True, encoding="utf-8").stdout)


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
    assert answers["/organisation/cadw.json"]["body"]["places"] and answers["/sources.json"]["body"]["sources"]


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
    assert set(facts) | {"operator"} == set(load("published-common")["$defs"]["place_facts"]["properties"])

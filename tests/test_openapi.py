"""openheritage.uk/openapi.json has to have every address with data, and say what each one really answers."""

import re

import pytest
from jsonschema import Draft202012Validator
from site_answers import HERE, ask
from test_schemas import FOLLOWS

from pipeline.downloads import FILES

# Made from the shapes and the landscape, which take longer. All that matters here is that they are there.
MADE_LATER = ("model/buildings.glb", "model/former-buildings.glb", "model/scans.glb", "landscape/plants.geojson")


@pytest.fixture(scope="module")
def files(published):
    return published | {f"{HERE}/{name}": {} for name in MADE_LATER}


@pytest.fixture(scope="module")
def definition(files):
    return ask(files, ["/openapi.json"])["/openapi.json"]["body"]


@pytest.fixture(scope="module")
def examples(definition):
    """An address that should work for each one in the definition."""
    values = {name: parameter["example"] for name, parameter in definition["components"]["parameters"].items()}
    found = {path: path.format(**values) for path in definition["paths"]}
    return found | {"/search.json": "/search.json?q=castle&page=2"}


def follows(definition, path):
    """The type of what an address answers, and the name of its schema if it has one."""
    [(kind, content)] = definition["paths"][path]["get"]["responses"]["200"]["content"].items()
    return kind, content.get("schema", {}).get("$ref", "").rsplit("/", 1)[-1]


def described(definition, address):
    """The path in the definition that an address belongs to. One with no curly brackets wins, as OpenAPI says."""
    address = address.split("?")[0]
    paths = sorted(definition["paths"], key=lambda path: path.count("{"))
    return next((p for p in paths if re.fullmatch(re.sub(r"\\{\w+\\}", "[a-z0-9-]+", re.escape(p)), address)), None)


def test_every_address_answers_what_the_definition_says(files, definition, examples):
    answers = ask(files, examples.values())
    for path, address in examples.items():
        kind, name = follows(definition, path)
        assert answers[address]["status"] == 200, address
        assert bool(name) == ("json" in kind), path
        if name and address != f"/{HERE}/plants.geojson":
            schema = {"$ref": f"#/components/schemas/{name}", "components": definition["components"]}
            errors = Draft202012Validator(schema).iter_errors(answers[address]["body"])
            assert [error.message[:200] for error in errors] == [], address


def test_every_kind_of_answer_is_in_the_definition(definition):
    for address, name in FOLLOWS.items():
        if address == f"/{HERE}/sources.json":
            continue  # the same as credits.json, so that every page has its data at its own address
        path = described(definition, address)
        assert path, f"{address} needs a line in site/worker/openapi.js"
        assert follows(definition, path)[1] == name.capitalize()


def test_every_file_of_a_place_and_every_address_on_the_data_page_is_in_the_definition(files, definition):
    for name, title in FILES.items():
        assert definition["paths"][f"/place/{{place}}/{name}"]["get"]["summary"] == title
    page = ask(files, ["/data"])["/data"]["body"]
    links = set(re.findall(r'href="(/[^"#]*\.(?:json|geojson|csv|glb)(?:\?[^"]*)?)"', page))
    data = {link for link in links if not link.startswith("/schema/")} - {"/openapi.json"}
    assert len(data) > 20
    assert [link for link in data if not described(definition, link)] == []


def test_what_is_not_there_is_answered_as_it_says(files, definition):
    addresses = ["/place/nowhere.json", "/place/chirk-castle/buildings.geojson", "/tag/nothing.json", f"/{HERE}/nothing.json"]
    schema = definition["components"]["responses"]["NotFound"]["content"]["application/json"]["schema"]
    for address, answer in ask(files, addresses).items():
        assert answer["status"] == 404, address
        Draft202012Validator(schema).validate(answer["body"])


def test_the_definition_is_whole(definition):
    def refs(value):
        if isinstance(value, dict):
            yield from ([value["$ref"]] if isinstance(value.get("$ref"), str) else [])
            value = list(value.values())
        if isinstance(value, list):
            for inside in value:
                yield from refs(inside)

    parts = definition["components"]
    assert {f"#/components/{kind}/{name}" for kind in parts for name in parts[kind]} == set(refs(definition))
    names = [path["get"]["operationId"] for path in definition["paths"].values()]
    assert len(names) == len(set(names))
    for schema in parts["schemas"].values():
        Draft202012Validator.check_schema(schema)

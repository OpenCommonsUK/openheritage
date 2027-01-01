"""What a change makes out of date. Each change is made to a copy of this repository, by the real commands."""

import json
import re
import shutil
import subprocess
import sys
from pathlib import Path

import pytest

from pipeline import changed, schema
from pipeline.check import check
from pipeline.place import PLACES, ROOT

PRINT = """
import json
from pipeline import changed
from pipeline.place import places
kinds = ("model", "landscape", "photo", "checked")
found = {f"{slug} {kind}": getattr(changed, kind)(slug) for slug in places() for kind in kinds}
print(json.dumps(found | {f"tools {kind}": changed.tools(kind) for kind in ("landscape", "photo")}))
"""
CLUMBER, CAUSEWAY = ("data/models/places/clumber-park", "data/models/places/giants-causeway")
SHARED = "data/models/shared"
KEPT = [  # in the copy. More places wouldn't show anything else, and every one makes each of these tests slower
    "boarstall-tower",
    "clumber-park",
    "giants-causeway",
    "glenfinnan-monument",
    "holy-trinity-goodramgate-york",
    "kew-palace",
    "merkland-cross",
]


@pytest.fixture(scope="module")
def copy(tmp_path_factory):
    folder = tmp_path_factory.mktemp("copy")
    for name in ("data", "pipeline", "schemas"):
        shutil.copytree(ROOT / name, folder / name, ignore=_left_out)
    for name in (
        "requirements.txt",
        "requirements-publish.txt",
        "requirements-landscape.txt",
        "site/public/index.html",
        "site/worker/pages.js",
    ):
        (folder / name).parent.mkdir(parents=True, exist_ok=True)
        shutil.copy(ROOT / name, folder / name)
    for name in ("site/public/js", "site/public/css"):
        shutil.copytree(ROOT / name, folder / name)
    (folder / ".gitignore").write_text("__pycache__\n")
    git(folder, "init", "-q")
    git(folder, "add", "-A")
    git(folder, "commit", "-qm", "before")
    return folder


def _left_out(folder, names):
    return {name for name in names if name == "__pycache__" or (Path(folder) == PLACES and name not in KEPT)}


def git(folder, *words):
    who = ["-c", "user.name=A", "-c", "user.email=a@example.org", "-c", "commit.gpgsign=false"]
    subprocess.run(["git", *who, *words], cwd=folder, check=True, capture_output=True)


def run(folder, *words):
    return subprocess.run([sys.executable, *words], cwd=folder, check=True, capture_output=True, text=True).stdout


@pytest.fixture(scope="module")
def before(copy):
    return json.loads(run(copy, "-c", PRINT))


@pytest.fixture
def different(copy, before):
    """A function that changes a file, or adds one, and says which fingerprints come out different. Then it is put back."""

    def change(name, old, new):
        path = copy / name
        text = path.read_text() if path.exists() else ""
        assert old in text
        path.parent.mkdir(exist_ok=True)
        path.write_text(text.replace(old, new, 1) if old else text + new)
        after = json.loads(run(copy, "-c", PRINT))
        return {name for name in after if after[name] != before[name]}

    yield change
    git(copy, "checkout", "-q", ".")
    git(copy, "clean", "-fdq")


def every(*kinds):
    return {f"{slug} {kind}" for slug in KEPT for kind in kinds}


def that_name(thing, *kinds):
    """The places that have this name in one of their files. There are more as places are added."""
    word = re.compile(rf"(?<![a-z0-9-]){thing}(?![a-z0-9-])")
    files = [path for slug in KEPT for path in (PLACES / slug).rglob("*") if path.is_file()]
    named = {path.relative_to(PLACES).parts[0] for path in files if word.search(path.read_text(errors="ignore"))}
    return set().union(*(only(slug, *kinds) for slug in named))


def only(slug, *kinds):
    return {f"{slug} {kind}" for kind in (*kinds, "checked")}


@pytest.mark.parametrize(
    "name, old, new, expected",
    [
        # Words are only with the models, and a shape is in the ground too, because no tree can stand in it
        (f"{CLUMBER}/buildings/chapel.geojson", '"name": "', '"name": "New ', only("clumber-park", "model")),
        (f"{CLUMBER}/buildings/chapel.scad", "", "\n// taller", only("clumber-park", "model", "landscape")),
        (f"{CLUMBER}/former/clumber-house.scad", "", "\n// taller", only("clumber-park", "model")),
        (f"{CLUMBER}/gardens/walled-garden.geojson", "", " ", only("clumber-park", "model", "landscape")),
        (f"{CAUSEWAY}/rocks.geojson", "", " ", only("giants-causeway", "model", "landscape")),
        (f"{CAUSEWAY}/place.json", '"sea": ', '"sea": 5, "was": ', only("giants-causeway", "model", "landscape")),
        (f"{CAUSEWAY}/place.json", '"zoom": ', '"zoom": 1', only("giants-causeway", "model")),
        (f"{CAUSEWAY}/photos.csv", ",960,", ",961,", only("giants-causeway", "model", "photo")),
        (f"{CLUMBER}/trees.csv", "", "id,species\n", only("clumber-park", "model", "landscape")),
        (f"{CAUSEWAY}/README.md", "", "words", only("giants-causeway")),
        # A place's line in the list
        ("data/places.geojson", '"name": "Clumber Park"', '"name": "Clumber"', only("clumber-park", "model", "landscape")),
        ("data/places.geojson", '"name": "Chirk Castle"', '"name": "Chirk"', set()),
        # Shared things reach the places that use them, and a new one reaches none
        (f"{SHARED}/materials/new-stone/material.gltf", "", "{}", set()),
        (f"{SHARED}/materials/steetley-stone/material.gltf", "", " ", that_name("steetley-stone", "model")),
        (f"{SHARED}/parts/stone-urn/part.scad", "", " ", that_name("stone-urn", "model")),
        (f"{SHARED}/materials/brick/material.gltf", "", " ", every("model", "checked")),
        (f"{SHARED}/shapes/openheritage-1.scad", "", " ", every("model", "checked")),
        (f"{SHARED}/plants/new-tree/plant.json", "", "{}", set()),
        (f"{SHARED}/plants/lavender/plant.json", "", " ", that_name("lavender", "model")),
        (f"{SHARED}/plants/corsican-pine/plant.json", "", " ", that_name("corsican-pine", "model") | {"tools landscape"}),
        # Code
        ("pipeline/gltf.py", "", "\n", every("model", "checked")),
        ("pipeline/scad.mjs", "", "\n", every("model", "checked")),
        ("pipeline/check.py", "", "\n", every("checked")),
        ("pipeline/changed.py", "", "\n", set()),
        ("schemas/building.schema.json", "", " ", every("checked")),
        ("schemas/history.schema.json", "", " ", set()),
        ("schemas/places.schema.json", "", " ", set()),
        ("schemas/published-place.schema.json", "", " ", set()),
        ("requirements.txt", "numpy==", "numpy==1", every("model", "checked")),
        ("requirements.txt", "pytest==", "pytest==1", set()),
        ("pipeline/landscape/ground.py", "", "\n", {"tools landscape"}),
        ("pipeline/landscape/photos.py", "", "\n", {"tools photo"}),
        ("pipeline/preview.py", "", "\n", set()),
    ],
)
def test_a_change_reaches_what_it_should_and_nothing_else(different, name, old, new, expected):
    assert different(name, old, new) == expected


def test_a_build_reads_nothing_that_its_fingerprint_leaves_out():
    """Python tells us about every file that is opened during a real build."""
    watch = """
import sys
names = set()
sys.addaudithook(lambda event, about: event == "open" and isinstance(about[0], str) and names.add(about[0]))
from pipeline.build import build
build("giants-causeway")
print("\\n".join(names))
"""
    opened = set()
    for name in run(ROOT, "-c", watch).splitlines():
        name = re.sub(r"__pycache__/(\w+)\.cpython.*", r"\1.py", str(ROOT / name))
        if name.startswith(f"{ROOT}/") and not name.startswith((f"{ROOT}/build/", f"{ROOT}/.git/", f"{ROOT}/.venv/")):
            opened.add(ROOT / name)
    counted = {*changed.code("build.py"), *changed.shared("giants-causeway"), *(PLACES / "giants-causeway").rglob("*")}
    lists = {ROOT / "data" / name for name in ("places.geojson", "organisations.json", "sources.json")}  # only its own lines
    unused = {
        path for path in opened if path.parent.parent.name in ("materials", "parts", "plants")
    }  # the whole library is read first
    assert (PLACES / "giants-causeway/place.json") in opened and ROOT / "pipeline/mesh.py" in opened
    assert opened - counted - lists - unused - {ROOT / "data/models/shared/shapes/materials.scad"} == set()


def test_a_place_is_checked_with_no_schema_that_its_fingerprint_leaves_out(monkeypatch):
    used, validator, load = set(), schema._validator, schema.load
    monkeypatch.setattr(schema, "_validator", lambda name: (used.add(name), validator(name))[1])
    monkeypatch.setattr(schema, "load", lambda name: (used.add(name), load(name))[1])
    check(["clumber-park", "giants-causeway"], shared=False)
    counted = {path.name: path.read_text() for path in changed.schemas()}
    assert "building" in used and {f"{name}.schema.json" for name in used} <= set(counted)
    links = {link for text in counted.values() for link in re.findall(r'"\$ref": "([^#"]+)', text)}
    addresses = {json.loads(text).get("$id", "").rpartition("/")[2] for text in counted.values()}
    assert {link for link in links if "/" not in link} <= addresses  # and none that those link to


def test_a_pull_request_is_told_what_to_check(copy, tmp_path):
    (copy / CAUSEWAY / "README.md").write_text("words")
    (copy / SHARED / "materials/steetley-stone/material.gltf").write_text("{}")
    git(copy, "commit", "-qam", "after")
    try:
        run(copy, "-m", "pipeline", "changed", "HEAD^1", "--outputs", str(tmp_path / "out"))
    finally:
        git(copy, "reset", "-q", "--hard", "HEAD^1")
    said = dict(line.split("=", 1) for line in (tmp_path / "out").read_text().splitlines())
    assert json.loads(said["shares"]) == [
        {"places": "giants-causeway", "online": True, "build": ""},  # its map is opened, and that builds it
        {"places": "clumber-park", "online": False, "build": ""},
    ]
    assert said["landscape"] == said["steps"] == said["site"] == ""
    opened = {place for group in json.loads(said["maps"]) for place in group.split()}
    assert opened == {"giants-causeway", "clumber-park"}  # the only two that are different


def test_a_place_is_built_only_if_it_comes_out_different_and_no_map_is_opened_with_it(copy, tmp_path):
    def shares(name):
        path = copy / name
        path.write_text(path.read_text() + "\n")
        git(copy, "commit", "-qam", "after")
        try:
            run(copy, "-m", "pipeline", "changed", "HEAD^1", "--outputs", str(tmp_path / "out"))
        finally:
            git(copy, "reset", "-q", "--hard", "HEAD^1")
        said = dict(line.split("=", 1) for line in (tmp_path / "out").read_text().splitlines())
        found = json.loads(said["shares"])
        return [{place for share in found for place in share[key].split()} for key in ("places", "build")]

    assert shares("pipeline/check.py") == [set(KEPT), set()]
    assert shares("pipeline/mesh.py") == [set(KEPT), set(KEPT) - set(VARIED)]
    assert len(VARIED) < len(KEPT)


VARIED = changed.varied(KEPT)


@pytest.mark.parametrize(
    "name, maps, site, tools",
    [
        (f"{CLUMBER}/README.md", ["clumber-park"], False, []),
        (f"{SHARED}/plants/new-tree/plant.json", [], False, []),  # nothing draws it yet
        (f"{SHARED}/plants/lavender/plant.json", VARIED, False, []),
        (f"{SHARED}/materials/new-stone/material.gltf", [], False, []),  # a model names only what it is made of
        ("site/public/js/paint.js", VARIED, True, []),
        ("site/public/css/style.css", VARIED, True, []),
        ("site/public/css/page.css", [], False, []),  # only the other pages of the site use it
        ("site/worker/pages.js", [], False, []),
        ("schemas/building.schema.json", [], False, []),
        ("pipeline/mesh.py", VARIED, False, []),
        ("pipeline/preview.py", [], False, []),
        ("pipeline/landscape/ground.py", [], False, ["landscape"]),
        ("pipeline/landscape/photos.py", [], False, ["photo"]),
    ],
)
def test_only_something_that_places_share_opens_the_maps_of_others(copy, name, maps, site, tools):
    path = copy / name
    path.parent.mkdir(exist_ok=True)
    path.write_text((path.read_text() if path.exists() else "") + "\n")
    git(copy, "add", "-A")
    git(copy, "commit", "-qm", "after")
    try:
        said = run(copy, "-c", "import json; from pipeline.changed import since; print(json.dumps(since('HEAD^1')))")
    finally:
        git(copy, "reset", "-q", "--hard", "HEAD^1")
    found = json.loads(said)
    assert (found["maps"], found["site"], found["tools"]) == (maps, site, tools)


def test_the_code_that_draws_the_map_is_found():
    found = changed.map_code()
    for name in ("js/main.js", "js/built.js", "js/numbers.js", "js/tile-worker.js", "css/style.css"):
        assert f"site/public/{name}" in found


def test_a_plant_that_only_the_landscape_has_counts_too():
    silver_maple = ROOT / SHARED / "plants/silver-maple/plant.json"  # OpenStreetMap says that Clumber Park has one
    assert silver_maple not in changed.shared("clumber-park")
    assert silver_maple in changed.shared("clumber-park", ["silver-maple"])
    assert changed.model("clumber-park", ["silver-maple"]) != changed.model("clumber-park")


def test_the_places_to_open_have_everything_between_them(monkeypatch):
    kinds = {"plain": {"walls"}, "coast": {"walls", "sea"}, "park": {"walls", "lake", "woods"}, "same": {"walls", "sea"}}
    monkeypatch.setattr(changed, "_kinds", lambda slug: set(kinds[slug]))
    monkeypatch.setattr(changed, "seconds", {"plain": 1, "coast": 5, "park": 9, "same": 6}.get)
    assert changed.varied([]) == []
    assert changed.varied(kinds) == ["coast", "park"]  # the quicker of two that are the same, and nothing twice
    kinds |= {f"place-{number}": {f"thing {number}"} for number in range(9)}
    monkeypatch.setattr(changed, "seconds", lambda slug: 100 if slug == "plain" else 1)
    assert len(changed.varied(kinds)) == changed.SAMPLE and "plain" in changed.varied(kinds)  # it has the most to draw


def test_places_are_opened_side_by_side():
    assert changed.in_turn([]) == []
    assert changed.in_turn(["a", "b"]) == [["a"], ["b"]]
    assert changed.in_turn(["a", "b", "c", "d", "e"], most=2) == [["a", "c", "e"], ["b", "d"]]


def test_work_is_shared_out_evenly(monkeypatch):
    monkeypatch.setattr(changed, "seconds", {"a": 500, "b": 450, "c": 150, "d": 100}.get)
    assert changed.shares([]) == []
    assert changed.shares(["c", "d"]) == [["c", "d"]]
    assert changed.shares(["a", "b", "c", "d"]) == [["a"], ["b"], ["c", "d"]]
    assert len(changed.shares(["a", "b", "c", "d"], most=1)) == 1

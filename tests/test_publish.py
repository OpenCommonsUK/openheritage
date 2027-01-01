"""Publishing, with a dictionary in place of R2."""

import hashlib
import json
import subprocess
import time
import urllib.error
from types import SimpleNamespace

import pytest

from pipeline import __main__ as command_line
from pipeline import changed
from pipeline import publish as p
from pipeline.shapes import Problem

SCHEMAS = [json.loads(path.read_text())["$id"].split("/", 3)[3] for path in sorted(p.SCHEMAS.glob("*.schema.json"))]
LISTS = [
    "places.geojson",
    "organisations.json",
    "plants.json",
    "renamed.json",
    "things.json",
    "photo-count.json",
    "contributor/a.webp",
    "contributors.json",
]


class Pretend:
    """Keeps what it is sent, and the order it came in."""

    def __init__(self):
        self.files, self.order = {}, []

    def names(self, start):
        return {
            name: hashlib.md5(p.squeezed(name, body)).hexdigest() for name, body in self.files.items() if name.startswith(start)
        }

    def read(self, name):
        return (json.loads(self.files[name]), str(hash(self.files[name]))) if name in self.files else (None, None)

    def write(self, name, body, cache, tag=None):
        if tag is not None:  # the others aren't all JSON
            now = self.read(name)[1]
            assert now is None if tag == p.NEW else tag == now, "somebody else changed it"
        self.files[name] = body
        self.order.append(name)

    def delete(self, name):
        del self.files[name]


KINDS = ("model", "landscape", "photo")


@pytest.fixture
def bucket(tmp_path, monkeypatch):
    """Two made-up places. `bucket.now` says what the files of a place say now, and a build says the same as its model."""
    bucket = Pretend()
    bucket.now = {(slug, kind): "one" for slug in PLACES for kind in KINDS}
    bucket.wrong = {}
    monkeypatch.setattr(p, "BUILD", tmp_path)
    monkeypatch.delenv("GITHUB_RUN_ID", raising=False)  # or the tests would ask about the real queue when they run on GitHub

    def build(slug):
        (tmp_path / slug).mkdir(exist_ok=True)
        (tmp_path / slug / "page.json").write_text(json.dumps(bucket.now[slug, "model"]))
        (tmp_path / slug / "latest.json").write_text("{}")

    def remember(folder, place, before, remade):
        bucket.told = before, remade
        folder.mkdir(exist_ok=True)
        (folder / "history.json").write_text('"every change"')

    def check(slugs, shared=True):
        return SimpleNamespace(problems=[bucket.wrong[slug] for slug in slugs if slug in bucket.wrong])

    monkeypatch.setattr(p, "build", build)
    monkeypatch.setattr(p, "check", check)
    monkeypatch.setattr("pipeline.side_by_side.CORES", 1)  # another process would have the real ones
    monkeypatch.setattr(p, "places", lambda: PLACES)
    monkeypatch.setattr(p, "Place", lambda folder: None)
    monkeypatch.setattr(p, "served", lambda current: {})
    monkeypatch.setattr(p, "overtaken", lambda slug: False)
    monkeypatch.setattr(p.history, "write", remember)
    monkeypatch.setattr(p.contributors, "contributors", lambda: (b"[]", {"contributor/a.webp": b"a face"}))
    monkeypatch.setattr(p, "write_plants", lambda folder, place: (folder / "plants.geojson").write_text("{}"))
    monkeypatch.setattr(p, "write_walks", lambda folder, place: [])
    monkeypatch.setattr(p.things, "things", lambda place, there: sorted(there))
    monkeypatch.setattr(p.list_photos, "listed", lambda: {})
    monkeypatch.setattr(p.list_videos, "listed", lambda: {})
    monkeypatch.setattr(p.share, "send", lambda *_: None)
    monkeypatch.setattr(p.place_files, "made", lambda lists: {})
    monkeypatch.setattr(p, "every_place", lambda shown: json.dumps(sorted(shown)).encode())
    monkeypatch.setattr(
        changed, "model", lambda slug, grown=(): [bucket.now[slug, "model"], *(bucket.now.get(name, "one") for name in grown)]
    )
    monkeypatch.setattr(changed, "tools", lambda kind, slug=None: bucket.now.get(("tools", kind), "one"))
    written = {kind: lambda slug, kind=kind: bucket.now[slug, kind] for kind in ("landscape", "photo")}
    monkeypatch.setattr(changed, "WRITTEN", written)

    def make(slug, *kinds):
        """What the landscape workflow leaves in build/."""
        made = {kind: {"from": bucket.now[slug, kind], "tools": changed.tools(kind)} for kind in kinds}
        for kind in kinds:
            path = tmp_path / slug / {"landscape": "landscape/plants.json", "photo": "photos/thumbs.json"}[kind]
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(json.dumps({"says": bucket.now[slug, kind], "kinds": ["oak"]}))
        (tmp_path / slug / "made.json").write_text(json.dumps(made))

    bucket.make = make
    return bucket


PLACES = ["a-place", "b-place"]
SLOW = ["landscape", "photo"]


def current(bucket, slug="a-place"):
    return json.loads(bucket.files[f"place/{slug}/latest.json"])


def everything(bucket):
    for slug in PLACES:
        bucket.make(slug, *SLOW)
        p.publish_slow(bucket, slug)


def test_the_map_is_pointed_at_a_place_only_once_it_is_all_there(bucket):
    bucket.make("a-place", *SLOW)
    p.publish_slow(bucket, "a-place")
    assert bucket.order[-1] == "place/a-place/latest.json"
    assert bucket.order.count("place/a-place/latest.json") == 1
    assert set(current(bucket)["versions"]) == {*KINDS, "history"} and set(current(bucket)["made"]) == set(KINDS)
    p.send_list(bucket)
    assert bucket.files["places.geojson"] == b'["a-place"]'
    assert bucket.order[-len(LISTS) :] == LISTS


def test_the_lists_are_sent_even_if_github_does_not_answer(bucket, monkeypatch):
    def fail():
        raise Problem("GitHub didn't say")

    monkeypatch.setattr(p.contributors, "contributors", fail)
    p.send_list(bucket)
    assert bucket.order == LISTS[:6]


def test_only_what_changed_is_sent_and_then_there_is_a_new_version(bucket):
    p.publish(bucket, ["a-place"])
    first, sent = current(bucket), len(bucket.order)
    p.publish(bucket, ["a-place"])
    assert bucket.order[sent:] == SCHEMAS  # small, and they always have one name
    bucket.now["a-place", "model"] = "two"
    p.publish(bucket, ["a-place"])
    assert bucket.order[-2:] == ["place/a-place/model/page.json", "place/a-place/latest.json"]
    assert bucket.files["place/a-place/model/page.json"] == b'"two"'
    assert current(bucket)["model"] == first["model"] == "model"
    assert current(bucket)["versions"] != first["versions"]
    bucket.now["a-place", "model"] = "one"  # the change was undone in git
    p.publish(bucket, ["a-place"])
    assert current(bucket) == first


def test_what_is_said_about_walks_is_sent_with_the_models(bucket, monkeypatch):
    def write_walks(folder, place):
        (folder / "lake.json").write_bytes((folder / "walks.json").read_bytes())
        return [folder / "lake.json"]

    p.publish(bucket, ["a-place"])
    assert not [name for name in bucket.files if "/walk/" in name]  # it has no landscape yet
    monkeypatch.setattr(p, "write_walks", write_walks)
    bucket.files["place/a-place/landscape/walks.json"] = b'["a line"]'
    p.publish(bucket, ["a-place"])
    assert json.loads(bucket.files["place/a-place/landscape/walk/lake.json"]) == ["a line"]
    assert "landscape" not in current(bucket)["made"]


def test_models_leave_the_landscape_alone(bucket):
    everything(bucket)
    before = current(bucket)
    bucket.now["a-place", "model"] = "two"
    p.publish(bucket, ["a-place"])
    after = current(bucket)
    for kind in SLOW:
        assert after["versions"][kind] == before["versions"][kind] and after["made"][kind] == before["made"][kind]
    assert after["versions"]["model"] != before["versions"]["model"]
    assert set(p.models("a-place")) == {"page.json"}


def test_only_what_is_out_of_date_is_waiting(bucket):
    nothing = {"landscapes": {}, "models": [], "old": []}
    assert p.waiting(bucket) == {**nothing, "landscapes": {"a-place": SLOW, "b-place": SLOW}}
    everything(bucket)
    assert p.waiting(bucket) == nothing
    bucket.now["a-place", "model"] = "two"
    assert p.waiting(bucket) == {**nothing, "models": ["a-place"]}
    bucket.now["a-place", "photo"] = "two"  # its models wait for them, and go with them
    assert p.waiting(bucket) == {**nothing, "landscapes": {"a-place": ["photo"]}}
    bucket.make("a-place", "photo")
    (p.BUILD / "a-place/landscape/plants.json").unlink()
    (p.BUILD / "a-place/landscape/plants.geojson").unlink()
    p.publish_slow(bucket, "a-place")
    assert p.waiting(bucket) == nothing
    assert "landscape" in current(bucket)["versions"]


def test_a_plant_that_is_different_reaches_the_places_where_it_grows(bucket):
    everything(bucket)
    bucket.now["elm"] = "two"
    assert p.waiting(bucket)["models"] == []
    bucket.now["oak"] = "two"
    assert p.waiting(bucket)["models"] == PLACES
    p.publish(bucket, ["a-place"])  # only the models, so what grows there is read from the public map
    assert p.waiting(bucket)["models"] == ["b-place"]


def test_models_that_are_public_already_are_the_same_until_something_is_different(bucket, monkeypatch):
    monkeypatch.setattr(p, "Public", lambda: bucket)
    assert not p.same_models("a-place")  # it isn't there yet
    everything(bucket)
    assert p.same_models("a-place")
    bucket.now["oak"] = "two"
    assert not p.same_models("a-place")


def test_newer_code_only_says_which_landscapes_are_old(bucket):
    everything(bucket)
    bucket.now["tools", "landscape"] = "two"
    assert p.waiting(bucket) == {"landscapes": {}, "models": [], "old": PLACES}


def test_one_place_that_fails_does_not_stop_the_others_and_is_made_up_for(bucket):
    everything(bucket)
    before = current(bucket)
    for slug in PLACES:
        bucket.now[slug, "model"] = "two"
    bucket.wrong["a-place"] = "the roof is upside down"
    with pytest.raises(Problem, match="a-place wasn't published. the roof is upside down"):
        p.publish(bucket, PLACES)
    assert current(bucket) == before
    assert p.waiting(bucket)["models"] == ["a-place"]
    bucket.wrong.clear()
    p.publish(bucket, p.waiting(bucket)["models"])
    assert p.waiting(bucket)["models"] == []


def test_a_run_that_is_cut_off_leaves_the_place_waiting(bucket, monkeypatch):
    everything(bucket)
    before = current(bucket)
    bucket.now["a-place", "landscape"] = "two"
    bucket.make("a-place", *SLOW)
    write = bucket.write

    def cut_off(name, *rest):
        if name.startswith("place/a-place/model"):
            raise ConnectionError("cut off")
        write(name, *rest)

    bucket.now["a-place", "model"] = "two"
    monkeypatch.setattr(bucket, "write", cut_off)
    with pytest.raises(Problem, match="cut off"):
        p.publish_slow(bucket, "a-place")
    assert current(bucket) == before
    assert p.waiting(bucket)["landscapes"] == {"a-place": ["landscape"]}


def test_a_landscape_that_something_newer_has_overtaken_is_not_sent(bucket):
    everything(bucket)
    bucket.now["a-place", "landscape"] = "two"
    bucket.make("a-place", *SLOW)
    bucket.now["a-place", "landscape"] = "one"  # it was undone while the landscape was being made
    sent = len(bucket.order)
    assert p.publish_slow(bucket, "a-place") is None
    assert len(bucket.order) == sent


def test_models_that_something_newer_has_overtaken_are_not_sent(bucket, monkeypatch):
    everything(bucket)
    for slug in PLACES:
        bucket.now[slug, "model"] = "two"
    monkeypatch.setattr(p, "overtaken", lambda slug: slug == "a-place")
    assert p.publish(bucket, PLACES)["a-place"] is None
    assert p.waiting(bucket)["models"] == ["a-place"]


def test_the_last_job_sends_only_what_is_late_and_then_the_lists(bucket, monkeypatch):
    everything(bucket)
    monkeypatch.setattr(p, "Bucket", lambda: bucket)
    monkeypatch.setattr(command_line, "places", lambda: PLACES)
    for slug in PLACES:
        bucket.now[slug, "model"] = "two"
    bucket.order.clear()
    monkeypatch.setattr("sys.argv", ["pipeline", "publish", "a-place", "--late"])
    assert not command_line.main()
    assert p.waiting(bucket)["models"] == ["b-place"] and bucket.order[-1] in LISTS
    bucket.order.clear()
    assert not command_line.main()
    assert not [name for name in bucket.order if name.startswith("place/")] and "places.geojson" in bucket.order

    bucket.make("b-place", *SLOW)
    bucket.order.clear()
    monkeypatch.setattr("sys.argv", ["pipeline", "publish", "b-place", "--landscape", "--part"])
    assert not command_line.main()
    assert p.waiting(bucket)["models"] == [] and not set(LISTS) & set(bucket.order)


def test_only_the_last_of_those_waiting_sends(bucket, monkeypatch):
    everything(bucket)
    monkeypatch.setattr(p, "Bucket", lambda: bucket)
    monkeypatch.setattr(command_line, "places", lambda: PLACES)
    monkeypatch.setenv("GITHUB_RUN_ID", "1")
    jobs = {2: [], 3: []}

    def ask(path):
        if path.startswith("actions/runs/"):
            return {"jobs": jobs[int(path.split("/")[2])]}
        states = {1: "in_progress", 2: "pending", 3: "pending", 4: "completed"}
        return {"workflow_runs": [{"id": run, "status": state, "html_url": f"run {run}"} for run, state in states.items()]}

    def sends(*words):
        bucket.order.clear()
        monkeypatch.setattr("sys.argv", ["pipeline", "publish", *words])
        assert not command_line.main()
        return "places.geojson" in bucket.order

    monkeypatch.setattr(p.history, "_ask", ask)
    send, late = ["--share", "out"], ["a-place", "--late"]
    jobs[2] = [{"name": "models / send", "status": "completed"}, {"name": "a-place / make", "status": "pending"}]
    assert sends(*send) and sends(*late)
    jobs[3] = [{"name": "lists", "status": "pending"}]
    assert sends(*send) and not sends(*late)
    bucket.now["a-place", "model"] = "two"
    assert sends(*late)  # the other has different places, so it wouldn't send this one's models
    jobs[3] = [{"name": "models / send", "status": "queued"}]
    bucket.now["a-place", "model"] = "three"
    assert not sends(*send) and not sends(*late) and p.waiting(bucket)["models"] == ["a-place"]
    assert sends("a-place")  # somebody asked for it by name

    def fail(path):
        raise Problem("GitHub didn't say")

    monkeypatch.setattr(p.history, "_ask", fail)
    assert sends(*send) and sends(*late)


def test_what_was_merged_since_overtakes_only_the_places_it_changed(tmp_path, monkeypatch):
    def git(*words, where="ours"):
        who = ["-c", "user.name=a", "-c", "user.email=a@b.c"]
        subprocess.run(["git", *who, *words], cwd=tmp_path / where, check=True, capture_output=True)

    def merge(slug, where="main"):
        (tmp_path / where / "places" / slug).mkdir(parents=True, exist_ok=True)
        (tmp_path / where / "places" / slug / "place.json").write_text(str(time.time_ns()))
        git("add", ".", where=where)
        git("commit", "-m", slug, where=where)

    (tmp_path / "main").mkdir()
    git("init", "-b", "main", where="main")
    merge("a-place")
    merge("b-place")
    git("clone", "main", "ours", where=".")
    monkeypatch.setattr(p, "ROOT", tmp_path / "ours")
    monkeypatch.setattr(p, "PLACES", tmp_path / "ours/places")
    merge("b-place", "ours")  # not merged yet, which isn't newer
    assert not p.overtaken("a-place") and not p.overtaken("b-place")
    merge("a-place")
    assert p.overtaken("a-place") and not p.overtaken("b-place")
    git("remote", "set-url", "origin", "nowhere")
    assert not p.overtaken("a-place")


def test_a_landscape_writes_over_no_schema(bucket):
    everything(bucket)
    first, second = SCHEMAS[:2]
    bucket.files[first] = b'"newer"'
    del bucket.files[second]
    bucket.make("a-place", *SLOW)
    p.publish_slow(bucket, "a-place")
    assert bucket.files[first] == b'"newer"' and second in bucket.files
    p.publish(bucket, ["a-place"])
    assert bucket.files[first] != b'"newer"'


def test_nothing_to_send_is_a_failure(bucket):
    with pytest.raises(Problem, match="nothing to send"):
        p.publish_slow(bucket, "a-place")


def test_a_landscape_that_does_not_say_what_it_is_from_is_made_again(bucket):
    bucket.make("a-place", *SLOW)
    (p.BUILD / "a-place/made.json").unlink()
    p.publish_slow(bucket, "a-place")
    assert p.waiting(bucket, ["a-place"])["landscapes"] == {"a-place": SLOW}


def test_the_history_is_told_what_a_visitor_can_see_a_difference_in(bucket, monkeypatch):
    everything(bucket)
    assert bucket.told == (None, [])  # there is nothing to compare a new place with
    p.publish(bucket, ["a-place"])
    assert bucket.told == ("every change", [])
    bucket.now["a-place", "model"] = "two"  # only a data file, page.json, is different
    p.publish(bucket, ["a-place"])
    assert bucket.told == ("every change", [])
    build = p.build
    monkeypatch.setattr(p, "build", lambda slug: (build(slug), (p.BUILD / slug / "buildings.glb").write_bytes(b"shapes")))
    p.publish(bucket, ["a-place"])
    assert bucket.told == ("every change", ["model"])
    bucket.now["a-place", "landscape"] = "two"
    bucket.make("a-place", *SLOW)
    p.publish_slow(bucket, "a-place")
    assert bucket.told == ("every change", ["landscape"])


@pytest.fixture
def visited(monkeypatch):
    """What visitors get, by address without its version. Time goes by without waiting."""
    pages, clock = {}, [0.0]

    def get(address):
        name = address.split("?")[0]
        if name not in pages:
            raise urllib.error.HTTPError(address, 404, "Not Found", None, None)
        return pages[name]

    monkeypatch.setattr(p, "_get", get)
    monkeypatch.setattr(p.time, "monotonic", lambda: clock[0])

    def sleep(seconds):
        clock[0] += seconds
        if clock[0] >= 60 and "later" in pages:
            pages.update(pages.pop("later"))

    monkeypatch.setattr(p.time, "sleep", sleep)
    return pages


def test_what_visitors_get_is_looked_at(visited):
    latest = {**{kind: kind for kind in KINDS}, "versions": {"model": "m2", "landscape": "l1", "photo": "p1"}}
    here = f"{p.FILES}/place/a-place"
    for name in ("model/page.json", "landscape/features.json", "photo/thumbs.json"):
        visited[f"{here}/{name}"] = b"{}"
    visited[f"{here}/latest.json"] = b'{"versions": {"model": "m1"}}'
    visited[f"{p.SITE}/place/a-place"] = b"m1 l1 p1"
    assert "latest.json is an older one" in p.served({"a-place": latest})["a-place"]
    visited[f"{here}/latest.json"] = json.dumps(latest).encode()
    assert "its page has an older model" in p.served({"a-place": latest})["a-place"]
    visited[f"{p.SITE}/place/a-place"] = b"m2 l1 p1"
    assert p.served({"a-place": latest}) == {}
    del visited[f"{here}/photo/thumbs.json"]
    assert "404" in p.served({"a-place": latest})["a-place"]


def test_an_old_copy_is_given_time_to_go(visited):
    latest = {"model": "model", "versions": {"model": "m2"}}
    here = f"{p.FILES}/place/a-place"
    visited |= {f"{here}/latest.json": b"{}", f"{here}/model/page.json": b"{}"}
    visited["later"] = {f"{here}/latest.json": json.dumps(latest).encode()}
    assert p.served({"a-place": latest}) == {}


def test_a_place_that_was_never_published_is_waiting(visited):
    assert p.Public().read("place/a-place/latest.json") == (None, None)

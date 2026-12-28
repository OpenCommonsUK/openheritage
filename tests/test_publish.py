"""Publishing, with a dictionary in place of R2."""

import json
import subprocess

import pytest

from pipeline import publish as p

LISTS = ["places.geojson", "organisations.json"]


class Pretend:
    """Keeps what it is sent, and the order it came in."""

    def __init__(self):
        self.files, self.order = {}, []

    def names(self, start):
        return {name for name in self.files if name.startswith(start)}

    def read(self, name):
        return (json.loads(self.files[name]), str(hash(self.files[name]))) if name in self.files else (None, None)

    def write(self, name, body, cache, tag=None):
        now = self.read(name)[1]
        assert tag is None or (now is None if tag == p.NEW else tag == now), "somebody else changed it"
        self.files[name] = body
        self.order.append(name)


@pytest.fixture
def bucket(tmp_path, monkeypatch):
    """A made-up place, whose build says whatever `bucket.says` is."""
    bucket = Pretend()
    bucket.says = "one"
    monkeypatch.setattr(p, "BUILD", tmp_path)

    def build(slug):
        (tmp_path / slug).mkdir(exist_ok=True)
        (tmp_path / slug / "page.json").write_text(json.dumps(bucket.says))
        (tmp_path / slug / "latest.json").write_text("{}")

    monkeypatch.setattr(p, "build", build)
    monkeypatch.setattr(p, "places", lambda: ["a-place"])
    monkeypatch.setattr(p, "write_plants", lambda folder, place: (folder / "plants.geojson").write_text("{}"))
    monkeypatch.setattr(p, "every_place", lambda shown: json.dumps(sorted(shown)).encode())
    return bucket


def current(bucket):
    return json.loads(bucket.files["places/a-place/latest.json"])


def test_the_map_is_pointed_at_a_build_only_once_it_is_all_there(bucket):
    p.publish(bucket, ["a-place"])
    folder = current(bucket)["models"]
    assert bucket.order == [f"places/a-place/{folder}/page.json", "places/a-place/latest.json", *LISTS]


def test_nothing_is_sent_twice_and_old_builds_stay(bucket):
    p.publish(bucket, ["a-place"])
    first, sent = current(bucket), len(bucket.order)
    p.publish(bucket, ["a-place"])
    assert bucket.order[sent:] == LISTS  # small, and they always have one name
    bucket.says = "two"
    p.publish(bucket, ["a-place"])
    assert current(bucket) != first
    assert f"places/a-place/{first['models']}/page.json" in bucket.files
    bucket.says = "one"  # the change was undone in git
    p.publish(bucket, ["a-place"])
    assert current(bucket) == first


def test_models_and_landscape_leave_each_other_alone(bucket, tmp_path):
    p.publish(bucket, ["a-place"])
    for name, text in {"landscape/plants.json": "[]", "photos/thumbs.json": '{"7": "data:image/webp;base64,QUJD"}'}.items():
        path = tmp_path / "a-place" / name
        path.parent.mkdir()
        path.write_text(text)
    assert bucket.files["places.geojson"] == b"[]"
    p.publish_by_hand(bucket, "a-place")
    assert bucket.files["places.geojson"] == b'["a-place"]'  # only now is there enough to show
    before = current(bucket)
    assert f"places/a-place/{before['landscape']}/plants.geojson" in bucket.files
    assert bucket.files[f"places/a-place/{before['photos']}/small/7.webp"] == b"ABC"
    assert set(before) == {"models", "landscape", "photos"}
    bucket.says = "two"
    p.publish(bucket, ["a-place"])
    after = current(bucket)
    assert (after["landscape"], after["photos"]) == (before["landscape"], before["photos"])
    assert not any("landscape" in name for name in p.models("a-place"))


def test_a_run_that_fails_is_made_up_for_by_the_next(bucket, monkeypatch):
    monkeypatch.setattr(p, "changed_places", lambda since: ["a-place"])
    monkeypatch.setattr(bucket, "names", lambda start: 1 / 0)
    with pytest.raises(ZeroDivisionError):
        p.publish(bucket)
    assert p.LAST not in bucket.files
    monkeypatch.undo()


@pytest.fixture
def repository(tmp_path, monkeypatch):
    """A repository with two places, and a way to change it."""
    folder = tmp_path / "data/models/places"
    for slug in ("a-place", "b-place"):
        (folder / slug).mkdir(parents=True)

    def git(*words):
        who = ["-c", "user.name=A", "-c", "user.email=a@example.org", "-c", "commit.gpgsign=false"]
        return subprocess.run(["git", *who, *words], cwd=tmp_path, check=True, capture_output=True, text=True).stdout.strip()

    def change(name, text):
        (tmp_path / name).parent.mkdir(parents=True, exist_ok=True)
        (tmp_path / name).write_text(text)
        git("add", "-A")
        git("commit", "-qm", "change")
        return git("rev-parse", "HEAD")

    git("init", "-q")
    monkeypatch.setattr(p, "ROOT", tmp_path)
    monkeypatch.setattr(p, "DATA", tmp_path / "data")
    monkeypatch.setattr(p, "PLACES", folder)
    monkeypatch.setattr(p, "places", lambda: ["a-place", "b-place"])
    return change


def places_list(**names):
    return json.dumps(
        {"features": [{"id": slug.replace("_", "-"), "properties": {"name": name}} for slug, name in names.items()]}
    )


def test_only_places_that_changed_are_built(repository):
    start = repository("data/places.geojson", places_list(a_place="A", b_place="B"))
    assert p.changed_places(start) == []
    repository("data/models/places/a-place/tour.json", "{}")
    assert p.changed_places(start) == ["a-place"]
    middle = repository("README.md", "words")
    assert p.changed_places(middle) == []
    repository("data/places.geojson", places_list(a_place="A", b_place="New name", c_place="No models yet"))
    assert p.changed_places(middle) == ["b-place"]


def test_a_shared_change_or_a_lost_commit_builds_everything(repository):
    start = repository("README.md", "words")
    assert p.changed_places(None) == p.changed_places("0" * 40) == ["a-place", "b-place"]
    repository("data/models/shared/materials/brick/material.gltf", "{}")
    assert p.changed_places(start) == ["a-place", "b-place"]

"""The small file that each place's page is made from, and how those are sent."""

import json
import subprocess

import pytest

from pipeline import downloads, list_photos, list_videos, place_files
from pipeline.place import ROOT, place_list
from pipeline.shapes import Problem

from test_publish import Pretend

LISTS = {"places.geojson": b"{}"}


def test_a_page_says_the_same_from_its_own_file_as_from_the_lists(tmp_path):
    shared = {slug: {"version": "1"} for slug in ("clumber-park", "clumber-park/chapel", "castle-ward")}
    lists = {
        "places.geojson": downloads.every_place({"clumber-park", "tower-of-london"}),  # the second has others in its model
        "organisations.json": downloads.every_organisation(),
        "photos.json": json.dumps(list_photos.listed()).encode(),
        "videos.json": json.dumps(list_videos.listed()).encode(),
        "share.json": json.dumps(shared).encode(),
        "things.json": b"{}",
        "photo-count.json": b"{}",
    }
    for name, body in lists.items():
        (tmp_path / name).write_bytes(body)
    files = place_files.made(lists)
    assert files.keys() == place_list().keys()
    assert json.loads(files["clumber-park"])["share"].keys() == {"clumber-park", "clumber-park/chapel"}
    (tmp_path / "made").write_bytes(b"\n".join(files.values()))
    subprocess.run(["node", str(ROOT / "site" / "worker" / "version.mjs")], check=True)
    command = ["node", str(ROOT / "tests" / "place_files.mjs"), str(tmp_path), str(tmp_path / "made")]
    answer = json.loads(subprocess.run(command, capture_output=True, text=True, check=True, encoding="utf-8").stdout)
    assert answer == {"places": len(files), "different": []}


@pytest.fixture
def bucket(monkeypatch):
    bucket = Pretend()
    bucket.made = {"a-place": b'"a"', "b-place": b'"b"'}
    monkeypatch.setattr(place_files, "made", lambda lists: bucket.made)
    return bucket


def send(bucket):
    bucket.order.clear()
    return place_files.send(bucket, LISTS, "public")


def test_only_files_that_are_different_are_sent(bucket):
    assert send(bucket) == 2
    assert bucket.files["place/a-place/page.json"] == b'"a"'
    assert send(bucket) == 0 and not bucket.order
    bucket.made = bucket.made | {"b-place": b'"new"'}
    assert send(bucket) == 1
    assert bucket.order == ["place-files.json", "place/b-place/page.json", "place-files.json"]


def test_a_file_is_sent_again_if_the_run_before_was_cut_off(bucket, monkeypatch):
    send(bucket)
    write = bucket.write

    def cut_off(name, body, cache):
        write(name, body, cache)
        if name.startswith("place/"):
            raise ConnectionError

    monkeypatch.setattr(bucket, "write", cut_off)
    before = bucket.made
    bucket.made = before | {"a-place": b'"new"'}
    with pytest.raises(ConnectionError):
        send(bucket)
    monkeypatch.setattr(bucket, "write", write)
    bucket.made = before  # somebody took the change back
    assert send(bucket) == 1
    assert bucket.files["place/a-place/page.json"] == b'"a"'


def test_a_place_that_is_gone_leaves_no_file(bucket):
    send(bucket)
    place_files.forget(bucket, ["b-place"])
    assert "place/a-place/page.json" not in bucket.files and "place/b-place/page.json" in bucket.files
    bucket.made = {"b-place": b'"b"'}
    send(bucket)
    assert json.loads(bucket.files["place-files.json"]).keys() == {"b-place"}


def test_lists_that_cannot_be_read_are_a_problem():
    with pytest.raises(Problem, match="weren't made"):
        place_files.made({"places.geojson": b"not JSON"})

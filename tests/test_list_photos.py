"""The photographs of places with no model yet."""

import csv
import json

import pytest
from PIL import Image

from pipeline import list_photos
from pipeline import publish as p
from pipeline.shapes import Problem
from test_publish import Pretend

ROW = {"title": "A tower", "creator": "Sam", "year": "2020", "license": "CC0-1.0", "source": "https://example.org/1"}
SIZE = {"width": "800", "height": "600", "longitude": "", "latitude": ""}


@pytest.fixture
def two(tmp_path, monkeypatch):
    """A list with two photographs of one place, and their pictures. git has what `pack` makes."""
    lines = [{"place": "a-tower", "id": f"commons-{number}"} | ROW | SIZE | {"commit": "abc"} for number in (1, 2)]
    table = tmp_path / "photos.csv"

    def write(lines):
        with open(table, "w", newline="", encoding="utf-8") as file:
            writer = csv.DictWriter(file, lines[0])
            writer.writeheader()
            writer.writerows(lines)

    write(lines)
    (tmp_path / "a-tower").mkdir()
    for line in lines:
        Image.new("RGB", (800, 600)).save(tmp_path / "a-tower" / f"{line['id']}.webp")
    monkeypatch.setattr(list_photos, "PHOTOS", table)
    monkeypatch.setattr(list_photos, "PACKED", tmp_path / "packed")

    def git(does, *what):
        path = tmp_path / "packed" / what[-1].partition(":")[2]
        return path.read_bytes() if does == "show" and path.is_file() else b""

    monkeypatch.setattr(list_photos, "_git", git)
    return tmp_path, lines, write


def test_each_is_packed_with_a_small_copy(two):
    folder = two[0]
    packed = list_photos.pack(folder)
    assert sorted(packed) == ["commons-1-small.webp", "commons-1.webp", "commons-2-small.webp", "commons-2.webp"]
    assert Image.open(packed["commons-1-small.webp"]).size == (480, 360)
    assert packed["commons-1.webp"].read_bytes() == (folder / "a-tower" / "commons-1.webp").read_bytes()


def test_the_list_says_which_commit_has_them(two, monkeypatch):
    monkeypatch.setattr("pipeline.screenshots.aside", lambda files, message: ("def", "us/here"))
    list_photos.send({"commons-2.webp": None})
    assert [row["commit"] for row in list_photos.rows(list_photos.PHOTOS)] == ["abc", "def"]


def test_a_picture_of_another_size_is_refused(two):
    folder = two[0]
    Image.new("RGB", (80, 60)).save(folder / "a-tower" / "commons-2.webp")
    with pytest.raises(Problem, match="800 by 600"):
        list_photos.pack(folder)


def test_they_are_sent_once_and_one_that_is_taken_out_goes(two):
    folder, lines, write = two
    list_photos.pack(folder)
    bucket = Pretend()
    p._send_photos(bucket)
    assert "place/a-tower/photo/commons-2-small.webp" in bucket.order
    assert bucket.order[-1] == "photos.json"
    assert [photo["id"] for photo in json.loads(bucket.files["photos.json"])["a-tower"]] == ["commons-1", "commons-2"]
    bucket.order.clear()
    p._send_photos(bucket)
    assert bucket.order == []
    write(lines[1:])
    p._send_photos(bucket)
    assert bucket.order == ["photos.json"]
    assert [photo["id"] for photo in json.loads(bucket.files["photos.json"])["a-tower"]] == ["commons-2"]


def test_one_with_no_picture_is_left_out_of_the_list(two):
    bucket = Pretend()
    p._send_photos(bucket)
    assert bucket.files == {}

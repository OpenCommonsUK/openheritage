"""The videos of places with no model yet."""

import csv
import json
import shutil
import subprocess

import pytest
from PIL import Image

from pipeline import list_videos
from pipeline import publish as p
from pipeline.shapes import Problem
from test_publish import Pretend

ROW = {"place": "a-tower", "id": "commons-1", "title": "A tower", "creator": "Sam", "year": "2020", "license": "CC0-1.0"}
ROW |= {"source": "https://example.org/1", "width": "64", "height": "48", "seconds": "2", "cover": "1", "commit": "abc"}


@pytest.fixture
def one(tmp_path, monkeypatch):
    """A list with one video. git has whatever is in the folder `left`."""
    table, left = tmp_path / "videos.csv", tmp_path / "left"
    left.mkdir()

    def write(*lines):
        with open(table, "w", newline="", encoding="utf-8") as file:
            writer = csv.DictWriter(file, ROW)
            writer.writeheader()
            writer.writerows(lines)

    def git(does, *what):
        if does == "ls-tree":
            return "\n".join(path.name for path in left.iterdir()).encode()
        return (left / what[-1].partition(":")[2]).read_bytes() if does == "show" else b""

    write(ROW)
    monkeypatch.setattr(list_videos, "VIDEOS", table)
    monkeypatch.setattr(list_videos, "PACKED", tmp_path / "packed")
    monkeypatch.setattr(list_videos, "_git", git)
    return tmp_path, left, write


def leave(left):
    for name in list_videos.names("commons-1")[1:]:
        (left / name).write_bytes(b"a picture")
    (left / "commons-1.webm.01").write_bytes(b"end")
    (left / "commons-1.webm.00").write_bytes(b"beginning, ")


def test_one_is_put_together_sent_once_and_goes_when_it_is_taken_out(one):
    _, left, write = one
    leave(left)
    bucket = Pretend()
    p._send_videos(bucket)
    assert bucket.files["place/a-tower/video/commons-1.webm"] == b"beginning, end"
    assert "place/a-tower/video/commons-1-24.webp" in bucket.files
    assert bucket.order[-1] == "videos.json"
    assert json.loads(bucket.files["videos.json"])["a-tower"][0]["seconds"] == 2
    bucket.order.clear()
    p._send_videos(bucket)
    assert bucket.order == []
    write()
    p._send_videos(bucket)
    assert bucket.order == ["videos.json"] and json.loads(bucket.files["videos.json"]) == {}


def test_one_that_github_does_not_have_whole_is_left_out(one):
    left = one[1]
    bucket = Pretend()
    p._send_videos(bucket)
    assert bucket.files == {}
    leave(left)
    (left / "commons-1-07.webp").unlink()
    p._send_videos(bucket)
    assert bucket.files == {}


@pytest.mark.skipif(not shutil.which("ffmpeg"), reason="needs FFmpeg")
def test_the_sound_goes_and_the_picture_stays(one, monkeypatch):
    folder, _, write = one
    (folder / "a-tower").mkdir()
    path = folder / "a-tower" / "commons-1.webm"
    made = ("-f", "lavfi", "-i", "testsrc=s=64x48:d=2", "-f", "lavfi", "-i", "sine=d=2", "-c:v", "libvpx", "-c:a", "libvorbis")
    subprocess.run(["ffmpeg", "-v", "error", *made, str(path)], check=True)
    monkeypatch.setattr(list_videos, "PIECE", 1000)
    packed = list_videos.pack(folder)
    whole = folder / "packed" / "commons-1.webm"
    assert b"".join(packed[name].read_bytes() for name in sorted(packed) if ".webm." in name) == whole.read_bytes()
    assert Image.open(packed["commons-1-24.webp"]).size == (64, 48)

    def packets(path, kind):
        asked = ["ffprobe", "-v", "error", "-select_streams", kind, "-show_entries", "packet=data_hash", "-show_data_hash", "md5"]
        return subprocess.run([*asked, str(path)], capture_output=True, check=True).stdout

    assert packets(path, "v") and packets(whole, "v") == packets(path, "v")
    assert packets(path, "a") and not packets(whole, "a")
    write(ROW | {"width": "32"})
    with pytest.raises(Problem, match="64 by 48"):
        list_videos.pack(folder)

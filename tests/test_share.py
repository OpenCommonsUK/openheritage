"""The pictures for links that are shared."""

import io
import json

import pytest
from PIL import Image
from test_publish import Pretend

from pipeline import share

PHOTO = {"id": "commons-9", "creator": "Unknown", "license": "LicenseRef-public-domain"}
GUIDE = {
    "guide": [{"id": "mill", "photos": ["far", "commons-1"]}, {"id": "lake"}],
    "others": [{"id": "barn", "photos": ["commons-2"]}],
    "photos": {
        "far": {"by": "Who", "license": "CC-BY-2.0"},  # only linked to
        "commons-1": {"by": "Ян", "license": "CC-BY-SA-2.0", "width": 480},
        "commons-2": {"by": "Jo", "license": "CC0-1.0", "width": 960},
    },
}


def webp(colour, size=(480, 640)):
    body = io.BytesIO()
    Image.new("RGB", size, colour).save(body, "WEBP")
    return body.getvalue()


@pytest.fixture
def bucket(tmp_path, monkeypatch):
    bucket = Pretend()
    bucket.picture = bucket.files.get
    bucket.files |= {
        "place/a-place/model/page.json": json.dumps(GUIDE).encode(),
        "place/a-place/photo/commons-1.webp": webp("red"),
        "place/b-place/photo/commons-9.webp": webp("blue", (960, 540)),
    }
    (tmp_path / "a-place.webp").write_bytes(webp("green", (800, 450)))
    (tmp_path / "inside.webp").write_bytes(webp("white", (800, 450)))
    monkeypatch.setattr(share, "PICTURES", tmp_path)
    monkeypatch.setattr(share, "drawn_in", lambda shown: {"inside": ("a-place", "lake")})
    return bucket


def send(bucket):
    def keep(name, body):
        bucket.order.append(name)
        assert body[:2] == b"\xff\xd8"  # a JPEG

    bucket.order.clear()
    listed = share.send(bucket, {"a-place"}, {"b-place": [PHOTO], "inside": [PHOTO]}, keep)
    if listed:
        bucket.files[share.NAME] = json.dumps(listed).encode()
    return listed


def test_a_place_shows_its_model_and_a_thing_its_first_photograph(bucket):
    listed = send(bucket)
    assert {page: about.get("credit") for page, about in listed.items()} == {
        "a-place": None,
        "a-place/mill": "Photo: Ян, CC BY-SA 2.0",
        "b-place": "Photo: public domain",
        "inside": None,
    }  # nothing for the barn, whose photograph isn't there yet
    assert sorted(bucket.order) == [
        "place/a-place/share.jpg",
        "place/a-place/share/mill.jpg",
        "place/b-place/share.jpg",
        "place/inside/share.jpg",
    ]


def test_each_is_made_once_and_again_when_it_changes(bucket, tmp_path):
    first = send(bucket)
    assert send(bucket) is None and bucket.order == []
    (tmp_path / "a-place.webp").write_bytes(webp("black", (800, 450)))
    assert send(bucket)["a-place"] != first["a-place"]
    assert bucket.order == ["place/a-place/share.jpg"]


def test_a_shorter_version_draws_nothing_again(bucket):
    short = send(bucket)
    longer = {page: {**about, "version": about["version"] + "0123456789"} for page, about in short.items()}
    bucket.files[share.NAME] = json.dumps(longer).encode()
    assert send(bucket) == short and bucket.order == []


def test_a_tall_photograph_is_all_shown_in_the_middle():
    with Image.open(io.BytesIO(share.draw(webp("red"), "Photo: Jo, CC0"))) as picture:
        assert picture.format == "JPEG" and picture.size == share.SIZE
        assert picture.getpixel((600, 300))[0] > 240 and picture.getpixel((100, 300))[0] < 200
        assert picture.getpixel((370, 5))[0] > 240 and picture.getpixel((830, 5))[0] > 240


def test_names_in_other_alphabets_can_be_written():
    from PIL import ImageFont

    font = ImageFont.truetype(share.FONT, 20)
    unknown = bytes(font.getmask("\uffff"))
    assert not [letter for letter in "éüņšÖВвласенкоΩ’–" if bytes(font.getmask(letter)) == unknown]

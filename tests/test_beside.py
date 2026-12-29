"""The pictures that set each thing beside its photographs. The browser is left out."""

import pytest
from PIL import Image

from pipeline import beside
from pipeline.camera import cut
from pipeline.place import PLACES, Place
from pipeline.shapes import Problem


@pytest.fixture
def asked(monkeypatch, tmp_path):
    """What the map is asked for, when only one of the chapel's photographs is here."""
    chapel = next(each for each in Place(PLACES / "clumber-park").buildings if each.id == "chapel")
    photo = chapel.tags["photos"][0]
    path = tmp_path / "clumber-park" / "photos" / f"{photo}.webp"
    path.parent.mkdir(parents=True)
    Image.new("RGB", (640, 480), "red").save(path)
    shots = []

    def pictures(slug, wanted):
        shots.extend(wanted)
        return [Image.new("RGB", (1600, 890), "blue") for _ in wanted]

    monkeypatch.setattr(beside, "BUILD", tmp_path)
    monkeypatch.setattr(beside, "BESIDE", tmp_path / "beside")
    monkeypatch.setattr(beside, "pictures", pictures)
    monkeypatch.setattr(beside, "_published", lambda slug, photo: None)
    return photo, shots


def test_a_photograph_and_the_map_are_the_same_size(asked):
    photo, shots = asked
    [page], missing = beside.beside("clumber-park", ["chapel"])
    assert page.name == f"chapel-{photo}.jpg" and len(shots) == 1
    picture = Image.open(page)
    assert picture.size == (2410, 900)
    assert picture.getpixel((600, 450))[0] > 200 and picture.getpixel((1800, 450))[2] > 200
    assert missing and all("hasn't been downloaded" in line for line in missing)


def test_the_map_is_seen_from_near_the_thing(asked):
    beside.beside("clumber-park", ["chapel"])
    [shot] = asked[1]
    place = Place(PLACES / "clumber-park")
    (x, y), (east, north) = place.grid.to_grid(shot["eye"]), place.grid.to_grid(shot["at"][:2])
    assert 2 < ((x - east) ** 2 + (y - north) ** 2) ** 0.5 < beside.FURTHEST
    assert shot["at"][2] > shot["ground"] and 30 < shot["angle"] < 60


def test_a_thing_that_is_not_in_the_guide_is_refused(asked):
    with pytest.raises(Problem, match="There is no unicorn"):
        beside.beside("clumber-park", ["unicorn"])


def test_a_picture_is_cut_to_shape_from_its_middle():
    assert cut(Image.new("RGB", (1600, 890)), 800, 450).size == (1582, 890)
    assert cut(Image.new("RGB", (1600, 890)), 450, 800).size == (500, 890)

"""Choosing photographs, with the answers that QLever and Wikimedia give made up."""

import csv
import json

import pytest

from pipeline import photos
from pipeline.check import Report, check_tables
from pipeline.landscape import photos as copies
from pipeline.place import PLACES, Place, place_list, read
from pipeline.shapes import Problem

SLUG = "merkland-cross"
HERE = place_list()[SLUG]["geometry"]["coordinates"]


@pytest.fixture
def place(tmp_path):
    """A place that has only just been started."""
    folder = tmp_path / SLUG
    folder.mkdir()
    (folder / "place.json").write_text('{"format": 1, "crs": "EPSG:27700", "origin": [0, 0], "extent": [0, 0, 1, 1]}')
    package = {"format": 2, "name": SLUG, "sources": [], "resources": []}
    (folder / "datapackage.json").write_text(json.dumps(package))
    return Place(folder)


@pytest.fixture
def online(monkeypatch, tmp_path):
    """What there is on Wikimedia Commons: online[number] = title, metres north, licence."""
    there = {}

    def answer(address, fields, kind=None):
        if address == photos.QLEVER:
            lines = [
                {
                    "file": f"https://commons.wikimedia.org/entity/M{number}",
                    "at": f"POINT({HERE[0]} {HERE[1] + north / 110950})",
                    "width": "1600",
                    "height": "1200",
                    "address": f"https://upload.wikimedia.org/wikipedia/commons/a/ab/{title.replace(' ', '_')}.jpg?utm_source=x",
                }
                for number, (title, north, _) in there.items()
            ]
            return json.dumps({"results": {"bindings": [{k: {"value": v} for k, v in line.items()} for line in lines]}})
        pages = [
            {
                "pageid": number,
                "imageinfo": [
                    {
                        "width": 1600,
                        "height": 1200,
                        "descriptionurl": f"https://commons.wikimedia.org/wiki/File:{number}.jpg",
                        "extmetadata": {
                            "LicenseShortName": {"value": there[number][2]},
                            "Artist": {"value": f'<a href="//x">Someone &amp; {number}</a>'},
                            "DateTimeOriginal": {"value": "2011-05-01 12:00:00"},
                        },
                    }
                ],
            }
            for number in map(int, fields["pageids"].split("|"))
        ]
        return json.dumps({"query": {"pages": pages}})

    monkeypatch.setattr(photos, "_get", answer)
    monkeypatch.setattr(photos, "PHOTOS", tmp_path / "photos.csv")  # none of ours, unless a test says so
    photos.PHOTOS.write_text("place,id\n", encoding="utf-8")
    monkeypatch.setattr(photos, "_stock", lambda slug: [])
    return there


@pytest.fixture
def ours(online):
    """Three that openheritage.uk shows already: commons-101 to 103."""
    row = {"place": SLUG, "title": "Merkland Cross", "creator": "Sam", "year": "2020", "license": "CC0-1.0", "commit": "abc"}
    row |= {"source": "https://example.org/1", "width": "960", "height": "720", "longitude": HERE[0], "latitude": HERE[1]}
    lines = [row | {"id": f"commons-{number}"} for number in (101, 102, 103)] + [row | {"id": "commons-104", "place": "elsewhere"}]
    with open(photos.PHOTOS, "w", encoding="utf-8", newline="") as file:
        table = csv.DictWriter(file, row | {"id": ""})
        table.writeheader()
        table.writerows(lines)


def test_a_new_place_gets_photographs_that_pass_the_check(place, online):
    online.update({n: (f"Merkland Cross {n}", n, "CC BY-SA 2.0") for n in range(1, 31)})
    added, count, most = photos.choose(place)
    assert (len(added), count, most) == (12, 12, photos.USUAL)
    fresh, report = Place(place.folder), Report()
    check_tables(fresh, report)
    assert not report.problems
    row = next(iter(fresh.photos.values()))
    assert (row["license"], row["year"], row["width"], row["height"]) == ("CC-BY-SA-2.0", "2011", "960", "720")
    assert row["creator"].startswith("Someone & ")
    assert [source["name"] for source in read(place.folder / "datapackage.json")["sources"]] == ["wikimedia-commons"]


def test_those_we_have_come_first(place, online, ours):
    online.update({n: (f"Merkland Cross {n}", n, "CC BY-SA 2.0") for n in range(1, 31)})
    added, count, _ = photos.choose(place)
    assert ([row["id"] for row in added[:3]], count) == (["commons-101", "commons-102", "commons-103"], 12)
    fresh, report = Place(place.folder), Report()
    check_tables(fresh, report)
    assert not report.problems
    photos.choose(fresh, without=["commons-101"])
    assert "commons-101" not in Place(place.folder).photos


def test_the_set_for_agents_is_enough(place, ours, monkeypatch):
    def refuse(*_, **__):
        raise AssertionError("asked Wikimedia")

    shown = photos.rows(photos.PHOTOS)[0]
    stock = [shown | {"id": f"commons-{number}", "address": "https://example.org"} for number in range(103, 133)]
    monkeypatch.setattr(photos, "_get", refuse)
    monkeypatch.setattr(photos, "_stock", lambda slug: stock)
    added, count, most = photos.choose(place)
    assert (count, most) == (32, 32)
    assert [row["id"] for row in added[:4]] == ["commons-101", "commons-102", "commons-103", "commons-104"]
    assert photos.choose(Place(place.folder), without=["commons-104"])[1] == 31


def test_wikimedia_is_only_asked_for_what_is_missing(place, ours, monkeypatch):
    def refuse(*_, **__):
        raise Problem("busy")

    monkeypatch.setattr(photos, "_get", refuse)
    assert photos.choose(place, most=2)[1:] == (2, 2)
    with pytest.raises(Problem, match="busy"):
        photos.choose(Place(place.folder))
    assert len(Place(place.folder).photos) == 3


def test_others_are_unlike_those_that_are_there():
    def photo(number, *at):
        return {"id": number, "score": 1, "besides": set(), "at": at}

    north, south = photo("1", 0, 100), photo("2", 0, -100)
    assert photos._spread([north, south], 1, [photo("3", 0, 101)])[0]["id"] == "2"
    assert photos._spread([north, south], 1, [photo("3", 0, -101)])[0]["id"] == "1"


def test_few_or_none_is_not_a_failure(place, online):
    assert photos.choose(place) == ([], 0, photos.USUAL)
    assert not (place.folder / "photos.csv").exists()
    online[1] = ("Merkland Cross", 5, "CC BY-SA 2.0")
    online[2] = ("Merkland Cross from the road", 50, "Copyrighted free use")  # not a licence we know
    online[3] = ("A tractor", 20, "CC0")
    added, count, _ = photos.choose(Place(place.folder))
    assert ([row["id"] for row in added], count) == (["commons-1"], 1)


def test_what_was_taken_out_stays_out(place, online):
    online.update({n: (f"Merkland Cross {n}", n, "CC BY-SA 2.0") for n in range(1, 31)})
    first = [row["id"] for row in photos.choose(place)[0]]
    added, count, _ = photos.choose(Place(place.folder), without=first[:2])
    again = Place(place.folder)
    assert (len(added), count) == (2, 12)
    assert again.settings["photos"]["left_out"] == sorted(first[:2])
    assert set(first[2:]) < set(again.photos) and not set(first[:2]) & set(again.photos)
    assert photos.choose(again, most=30)[1] == 28  # everything but the two


def test_a_full_place_is_left_as_it_is():
    clumber = Place(PLACES / "clumber-park")
    before = (clumber.folder / "photos.csv").read_bytes()
    with pytest.raises(Problem, match="is named in"):
        photos.choose(clumber, without=[clumber.guide[0]["properties"]["photos"][0]])
    with pytest.raises(Problem, match="isn't in this place's photos.csv"):
        photos.choose(clumber, without=["commons-1"])
    assert (clumber.folder / "photos.csv").read_bytes() == before


def test_the_number_can_be_set_for_a_place(place, online):
    online.update({n: (f"Merkland Cross {n}", n, "CC BY-SA 2.0") for n in range(1, 31)})
    settings = read(place.folder / "place.json") | {"photos": {"most": 20}}
    (place.folder / "place.json").write_text(json.dumps(settings))
    assert photos.choose(Place(place.folder))[1:] == (20, 20)


def test_a_word_that_everything_nearby_has_counts_for_little():
    facts = {"geometry": {"coordinates": [0, 52]}, "properties": {"name": "All Saints, Wickham"}}
    pubs = [
        {"id": f"commons-{n}", "title": f"Pub {n}, Wickham", "shows": False, "praised": False, "size": (960, 720)}
        for n in range(50)
    ]
    church = pubs[0] | {"id": "commons-99", "title": "All Saints church, Wickham"}
    assert [photo["id"] for photo in photos._of_the_place([*pubs, church], facts, 300)] == ["commons-99"]


@pytest.mark.parametrize(
    "name, title",
    [
        ("Merkland Cross - geograph.org.uk - 3137666.jpg", "Merkland Cross"),
        ("Barn, Clumber (geograph 4357301).jpg", "Barn, Clumber"),
        ("Path on Venniehill - geograph-4887683.jpg", "Path on Venniehill"),
        ("Blackness Castle's Pier - panoramio.jpg", "Blackness Castle's Pier"),
    ],
)
def test_titles(name, title):
    assert photos.title_of(name) == title


@pytest.mark.parametrize(
    "name, licence",
    [
        ("CC BY-SA 2.0", "CC-BY-SA-2.0"),
        ("CC BY 4.0", "CC-BY-4.0"),
        ("CC BY-SA 3.0 de", "CC-BY-SA-3.0"),
        ("CC0", "CC0-1.0"),
        ("OGL 3", "OGL-UK-3.0"),
        ("Public domain", "LicenseRef-public-domain"),
        ("CC BY-NC-SA 2.0", None),
        ("CC BY-ND 2.0", None),
        ("GFDL", None),
        ("", None),
    ],
)
def test_licences(name, licence):
    assert photos.spdx(name) == licence


def test_a_picture_is_looked_for_where_wikimedia_keeps_it():
    row = {"source": "https://commons.wikimedia.org/wiki/File:Giant's_Causeway_From_Above_01.jpg", "width": 960, "height": 540}
    thumb, whole = copies._addresses(row)
    assert whole == f"{copies.PICTURES}/a/a8/Giant%27s_Causeway_From_Above_01.jpg"
    assert (
        thumb == f"{copies.PICTURES}/thumb/a/a8/Giant%27s_Causeway_From_Above_01.jpg/960px-Giant%27s_Causeway_From_Above_01.jpg"
    )
    assert copies._addresses(row | {"width": 640, "height": 480}) == [whole]  # it was never larger than that
    assert copies._addresses(row | {"source": "https://commons.wikimedia.org/wiki/File:Plan.tif"}) == []


def test_a_picture_that_is_refused_is_asked_for_again_after_the_others(monkeypatch):
    refusals, asked, slept = {"B.jpg": [20, None]}, [], []

    def answer(address):
        name = address.rpartition("/")[2]
        asked.append(name)
        if refusals.get(name):
            raise copies._Busy(refusals[name].pop(0))
        return None if name == "960px-C.jpg" else name.encode()

    monkeypatch.setattr(copies, "_once", answer)
    monkeypatch.setattr(copies.time, "sleep", slept.append)
    row = lambda name, size: {"source": f"https://commons.wikimedia.org/wiki/File:{name}", "width": size, "height": 600}
    rows = {"b": row("B.jpg", 800), "c": row("C.jpg", 960), "a": row("A.jpg", 800)}
    assert dict(copies.from_commons(rows)) == {"b": b"B.jpg", "c": b"C.jpg", "a": b"A.jpg"}
    assert asked == ["B.jpg", "960px-C.jpg", "C.jpg", "A.jpg", "B.jpg", "B.jpg"]
    assert slept[0] == 21 and copies.REFUSED_GAP in slept
    refusals["B.jpg"] = [copies.LONGEST_WAIT + 1]
    assert dict(copies.from_commons({"b": rows["b"]})) == {}  # left for another day

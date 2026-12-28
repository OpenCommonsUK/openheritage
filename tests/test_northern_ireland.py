"""Reading the laser survey and aerial photograph of Northern Ireland's coast."""

import json
import struct

import numpy as np
import pytest
from shapely.geometry import box

from pipeline.geo import IRISH
from pipeline.landscape import northern_ireland as ni
from pipeline.landscape.grids import burn
from pipeline.landscape.ground import _photo
from pipeline.landscape.heights import write_tif

BOX = [694600, 944500, 694700, 944600]


def _packed(numbers, bits):
    each = (np.asarray(numbers, np.int64)[:, None] >> np.arange(bits)) & 1
    return np.packbits(each.astype(np.uint8).ravel(), bitorder="little").tobytes()


def _short(numbers, table=False):
    numbers = np.asarray(numbers, np.int64)
    kinds = np.unique(np.append(numbers, 0))
    bits = int(numbers.max(initial=0)).bit_length()
    head = bytes([bits | (32 if table else 0) | (1 << 6)]) + len(numbers).to_bytes(2, "little")
    if not table:
        return head + _packed(numbers, bits)
    places = np.searchsorted(kinds, numbers)
    return head + bytes([len(kinds)]) + _packed(kinds[1:], bits) + _packed(places, (len(kinds) - 1).bit_length())


def _long(numbers, table=False):
    blocks = [np.asarray(numbers[at : at + 128], np.int64) for at in range(0, len(numbers), 128)]
    return _short([block.min() for block in blocks]) + b"".join(_short(block - block.min(), table) for block in blocks)


def written(spots, step=0.01, table=False):
    """Points in the survey's own form. They have to be in rows from south to north, and from west to east in each."""
    start = spots.min(0)
    x, y, up = np.rint((spots - start) / step).astype(int).T
    rows, first, sizes = np.unique(y, return_index=True, return_counts=True)
    along = np.diff(x, prepend=0)
    along[first] = x[first]
    lists = b"".join(_long(values, table) for values in (np.diff(rows, prepend=0), sizes, along, up))
    head = struct.pack("<10s14x3d24x3dI4x", b"LEPCC     ", *start, *[step / 2] * 3, len(spots))
    return head + lists


def in_rows(spots, step=0.01):
    spots = np.round(spots / step) * step
    return spots[np.lexsort((spots[:, 0], spots[:, 1]))]


@pytest.mark.parametrize("table", [False, True])
def test_points_are_read_as_they_were_written(table):
    chance = np.random.default_rng(1)
    spots = in_rows(
        np.stack([chance.integers(0, 90, 1000), chance.integers(0, 12, 1000), chance.integers(0, 40, 1000)], -1) * 0.5
    )
    assert np.abs(ni.read_points(written(spots, table=table)) - spots).max() < 0.006


def test_points_that_are_cut_short_are_refused():
    spots = in_rows(np.random.default_rng(1).random((300, 3)) * 20)
    data = bytearray(written(spots))
    struct.pack_into("<I", data, 96, 299)
    with pytest.raises(ValueError, match="incomplete"):
        ni.read_points(bytes(data))
    with pytest.raises(ValueError, match="a form this doesn't know"):
        ni.read_points(b"<html>")


@pytest.fixture
def survey():
    """Two pieces of a survey, inside a bigger one that only repeats them, and a third a long way off."""
    lon, lat = np.array(IRISH.to_lonlat([(694650, 944550)]))[0]
    middle = np.array(ni._to_web(lon, lat))
    pieces, kinds, nodes = {}, {}, [{"childCount": 3, "firstChild": 1, "resourceId": 0, "at": middle, "reach": 90000}]
    for number, offset in enumerate(([-20, 0], [20, 0], [80000, 0]), 1):
        spots = np.random.default_rng(number).random((200, 3)) * [30, 30, 5] + [*(middle + offset), 10]
        pieces[number] = written(in_rows(spots))
        kinds[number] = np.resize([ni.GROUND, ni.GROUND, 5, 7], 200).astype("u1").tobytes()
        nodes.append({"resourceId": number, "at": middle + offset, "reach": 30})
    for node in nodes:
        reach = node.pop("reach")
        node["obb"] = {"center": [*node.pop("at"), 0], "halfSize": [reach, reach, 9]}

    def get(path):
        folder, _, rest = path.partition("/")
        if folder == "nodepages":
            return json.dumps({"nodes": nodes}).encode()
        number = int(rest.split("/")[0])
        return pieces[number] if "geometries" in rest else kinds[number]

    return get


def test_only_pieces_in_the_place_are_read(survey):
    points = ni.points_in(ni._around(BOX), survey)
    at = IRISH.to_grid(points.lonlat)
    assert len(points.height) == 300  # two pieces of 200, without the quarter that is noise
    assert set(points.kind) == {ni.GROUND, 5}
    assert (at.min(0) > BOX[:2]).all() and (at.max(0) < BOX[2:]).all()
    assert len(points.only(5).height) == 100


def test_heights_join_the_national_survey_and_the_sea():
    heights = ni.Heights([0, 0, 200, 10], 1)
    x, y = (each.ravel() for each in np.meshgrid(np.arange(60, 100) + 0.5, np.arange(10) + 0.5))
    heights.add(np.stack([x, y], -1), np.full(len(x), 12.0), np.full(len(x), ni.GROUND))
    heights.add(np.array([[70.5, 5.5], [80.5, 5.5]]), np.array([20.0, 90.0]), np.array([5, 1]))
    wet = np.arange(40) + 0.5
    heights.add(np.stack([wet, np.full(40, 5.5)], -1), np.full(40, -0.4), np.full(40, ni.WATER))
    assert heights.sea_level == pytest.approx(-0.4)
    national = np.where(np.arange(200) < 60, np.nan, 10.0)
    ground = heights.ground(lambda box, size: np.tile(national, (10, 1)), heights.sea_level)[5]
    assert ground[80] == 12  # as it was measured
    assert ground[104:140].max() < 12 and (np.diff(ground[104:145]) <= 0.01).all()  # no step where they meet
    assert ground[180] == pytest.approx(10)
    assert ground[30] < -1 and ground[0] < ground[30]  # the sea bed falls away
    assert heights.top[4, 70] == 20 and np.isnan(heights.top[4, 80])  # a plant counts, but a point of no kind doesn't


def test_a_roof_is_not_the_ground():
    heights = ni.Heights([0, 0, 60, 60], 1)
    x, y = (each.ravel() for each in np.meshgrid(np.arange(60) + 0.5, np.arange(60) + 0.5))
    roof = box(20, 20, 46, 46)
    on_it = (abs(x - 33) < 13) & (abs(y - 33) < 13)
    heights.add(np.stack([x, y], -1), np.where(on_it, 18.0, 12.0), np.full(len(x), ni.GROUND))

    def national(box, size):
        return np.full((60, 60), 12.0)

    assert heights.ground(national, 0)[30, 30] == 18
    ground = heights.ground(national, 0, burn([roof], heights.box, 1) > 0)
    assert np.nanmax(ground) == pytest.approx(12)


def test_a_large_building_has_no_hill_in_it():
    hill = np.repeat(np.arange(60, dtype="f4")[:, None], 60, 1)  # it rises to the south
    large, small = box(10, 10, 40, 50), box(45, 10, 55, 20)
    ground = ni.dug_out(hill, [large, small, box(200, 200, 260, 260)], [0, 0, 60, 60], 1)
    assert ground[45, 25] == ground[30, 25] < 25, "as low as it is beside the lower walls"
    assert (ground <= hill).all(), "and no higher than it was"
    assert (
        (ground[:, 41:] == hill[:, 41:]).all() and (ground[51:] == hill[51:]).all() and (ground[:9] == hill[:9]).all()
    ), "nothing changes outside it"


def test_the_national_survey_is_read_from_its_sheets(monkeypatch, on_the_web, zipped):
    east, north = np.meshgrid(np.arange(294505, 294905, 10), np.arange(444305, 444705, 10))
    text = "\n".join(f"{x} {y} {(x - 294505) / 10:.1f}" for x, y in zip(east.ravel(), north.ravel()))
    far = "\n".join(f"{x} 100005 500.0" for x in range(100005, 100405, 10))
    address = on_the_web("1-50.zip", zipped({"Sheet007.txt": text, "Sheet200.txt": far}))
    monkeypatch.setattr(ni, "SHEETS", address.replace("1-50", "{}"))
    monkeypatch.setattr(ni, "ROWS", {"1-50": (405, 454), "51-100": (378, 412)})  # the second isn't there to be read

    class Job:
        extent = BOX

    found = ni.national(Job)(BOX, 1)
    assert not np.isnan(found).any()
    assert np.diff(found, axis=1) == pytest.approx(0.1, abs=0.001)  # 1 m up in every 10 m east


def test_shadows_are_taken_out_but_the_sea_is_left():
    sunny, shaded, sea = [120, 125, 105], [38, 52, 66], [20, 60, 90]
    picture = np.array([sunny, shaded, sea], "u1").repeat(40, 0).T[:, None, :].repeat(20, 1)
    land = np.arange(120)[None].repeat(20, 0) < 80
    found = ni._sunlit(picture, land, 0.5).astype(float)[:, 10]
    assert picture[:, 10, 60].mean() < picture[:, 10, 20].mean() / 2
    assert found[:, 60] == pytest.approx(found[:, 20], rel=0.25)
    assert found[2, 100] > found[1, 100] > found[0, 100]


def test_a_photograph_fades_in_and_takes_the_colours_around_it(tmp_path):
    picture = np.full((4, 60, 80), 100, "u1")
    picture[3] = 255
    picture[3, :, 60:] = 0
    picture[3, 30] = 0  # a seam between two tiles
    write_tif(tmp_path / "whole.tif", IRISH.crs, [0, 0, 80, 60], 1, picture)
    painted, ground = np.full((3, 60, 80), 0.6, "f4"), np.full((60, 80), 9.0)
    photo, shown = _photo(tmp_path / "whole.tif", 1, painted, ground)
    assert photo[:, 10, 10] == pytest.approx(0.6)
    assert (shown[:, 20] == 1).all()
    assert 0 < shown[10, 55] < 1 and shown[10, 70] == 0


def test_listed_buildings_are_found_on_the_grid(monkeypatch):
    def building(number, address, at):
        facts = {"HB_ref": number, "Address": address, "CurrentGra": "B1"}
        return {"type": "Feature", "geometry": at and {"type": "Point", "coordinates": at}, "properties": facts}

    listed = [
        building("HB05/08/093", "Causeway Hotel \nCauseway Road\nBushmills", [294600, 444540]),
        building("HB26/50/001", "Somewhere in Belfast", [333000, 374000]),
        building("HB05/08/999", "Nobody knows", None),
    ]
    answers = {
        ni.LISTED: {"result": {"resources": [{"format": "GeoJSON", "url": "list"}]}},
        "list": {"type": "FeatureCollection", "features": listed},
    }
    monkeypatch.setattr(ni, "_open", lambda address: json.dumps(answers[address]))

    class Job:
        extent = [694000, 944000, 695000, 945000]

    (found,) = ni.listed(Job)["features"]
    assert found["properties"] == {"listing": "DfC HB05/08/093", "Name": "Causeway Hotel", "Grade": "B1"}

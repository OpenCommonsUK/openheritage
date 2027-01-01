"""Our own copy of England's laser surveys: how much is taken around a place, and what is cut out of the Agency's files."""

import zipfile

import laspy
import numpy as np
import rasterio
from shapely.geometry import box as rectangle

from pipeline.geo import BRITISH
from pipeline.landscape import england

BOX = (400_000, 300_000, 400_400, 300_400)


def place(*tags, at=(400_000, 300_000)):
    return {"geometry": {"coordinates": BRITISH.to_lonlat([at])[0]}, "properties": {"tags": list(tags)}}


def outline(west, south, east, north):
    corners = BRITISH.to_lonlat([(west, south), (east, north)])
    return rectangle(*corners[0], *corners[1])


def sides(box):
    return box[2] - box[0], box[3] - box[1]


def test_a_house_gets_250_metres_around_it():
    assert all(540 <= side <= 570 for side in sides(england.box_of(place("historic house"))))


def test_a_large_estate_gets_a_kilometre_around_its_boundary():
    box = england.box_of(place("country house"), outline(398_500, 298_500, 401_500, 301_500))
    assert all(4980 <= side <= 5050 for side in sides(box))


def test_what_is_around_a_place_grows_with_it():
    box = england.box_of(place("country house"), outline(399_500, 299_500, 400_500, 300_500))
    assert all(1980 <= side <= 2030 for side in sides(box))


def test_a_boundary_that_goes_on_for_miles_is_cut_short():
    box = england.box_of(place("fort"), outline(380_000, 299_900, 420_000, 300_100))
    assert box[0] >= 400_000 - england.FURTHEST - 10 and box[2] <= 400_000 + england.FURTHEST + 10


def test_all_of_what_is_drawn_is_in_it():
    box = england.box_of(place("church"), drawn=[399_000, 299_900, 400_100, 300_100])
    assert box[0] == 399_000 and box[2] >= 400_270


def tile(product, year, metres="1"):
    return {"product": {"id": product}, "year": {"id": str(year)}, "resolution": {"id": metres}, "uri": f"{product}-{year}"}


class Files:
    def __init__(self, folder):
        self.folder = folder

    def get(self, wanted):
        path = self.folder / f"{wanted['uri']}.zip"
        return path if path.exists() else None

    def add(self, name, inside):
        with zipfile.ZipFile(self.folder / f"{name}.zip", "w") as archive:
            archive.write(inside, inside.name)


def cloud(path, box, version="1.2", kind=1, scale=0.01):
    """A point in every square metre of a box."""
    header = laspy.LasHeader(point_format=kind, version=version)
    header.scales, header.offsets = [scale] * 3, [box[0], box[1], 0]
    points = laspy.LasData(header)
    x, y = np.meshgrid(np.arange(box[0], box[2]) + 0.5, np.arange(box[1], box[3]) + 0.5)
    points.x, points.y, points.z = x.ravel(), y.ravel(), np.full(x.size, 12.5)
    points.intensity = np.full(x.size, 7)
    points.write(str(path))


def test_points_are_cut_to_the_box_and_joined(tmp_path):
    files, made = Files(tmp_path), {}
    cloud(tmp_path / "a.laz", (399_900, 299_900, 400_200, 300_500))
    cloud(tmp_path / "b.laz", (400_200, 299_900, 400_500, 300_500), scale=0.001)
    files.add(f"{england.NATIONAL}-2019", tmp_path / "a.laz")
    with zipfile.ZipFile(tmp_path / f"{england.NATIONAL}-2019.zip", "a") as archive:
        archive.write(tmp_path / "b.laz", "b.laz")
    england._points(tmp_path, [tile(england.NATIONAL, 2019)], BOX, files, made)
    found = laspy.read(tmp_path / "points-2019.laz")
    assert len(found) == made["points-2019.laz"]["points"] == 400 * 400
    assert found.x.min() == 400_000.5 and abs(found.x.max() - 400_399.5) < 0.011
    assert (found.intensity == 7).all() and np.allclose(found.z, 12.5)


def test_a_later_flight_has_to_cover_the_middle(tmp_path):
    files, made = Files(tmp_path), {}
    for product, year, box in (
        (england.NATIONAL, 2019, BOX),
        (england.FLIGHTS, 2023, (400_000, 300_000, 400_100, 300_400)),
        (england.FLIGHTS, 2021, BOX),
        (england.FLIGHTS, 2020, BOX),
        (england.FLIGHTS, 2015, BOX),
    ):
        cloud(tmp_path / f"{year}.laz", box)
        files.add(f"{product}-{year}", tmp_path / f"{year}.laz")
    tiles = [tile(england.NATIONAL, 2019), *(tile(england.FLIGHTS, year, "NaN") for year in (2015, 2020, 2021, 2023))]
    england._points(tmp_path, tiles, BOX, files, made)
    assert sorted(made) == ["points-2019.laz", "points-2021.laz"]
    assert not (tmp_path / "points-2023.laz").exists()


def test_flights_of_different_kinds_are_joined(tmp_path):
    files = Files(tmp_path)
    cloud(tmp_path / "a.laz", (400_000, 300_000, 400_200, 300_400))
    cloud(tmp_path / "b.laz", (400_200, 300_000, 400_400, 300_400), version="1.4", kind=6)
    late = laspy.read(tmp_path / "b.laz")
    late.return_number[:] = late.number_of_returns[:] = 9
    late.write(str(tmp_path / "b.laz"))
    with zipfile.ZipFile(tmp_path / f"{england.FLIGHTS}-2021.zip", "w") as archive:
        archive.write(tmp_path / "a.laz", "a.laz")
        archive.write(tmp_path / "b.laz", "b.laz")
    made = {}
    england._points(tmp_path, [tile(england.FLIGHTS, 2021, "NaN")], BOX, files, made)
    found = laspy.read(tmp_path / "points-2021.laz")
    assert len(found) == 400 * 400 and np.asarray(found.return_number).max() == 7


def test_an_older_flight_stands_in_for_a_damaged_file(tmp_path):
    files, made = Files(tmp_path), {}
    for product, year in ((england.NATIONAL, 2019), (england.FLIGHTS, 2016)):
        cloud(tmp_path / f"{year}.laz", BOX)
        if year == 2019:  # as the Agency's are: the right length, but zeros after the start
            whole = (tmp_path / "2019.laz").read_bytes()
            (tmp_path / "2019.laz").write_bytes(whole[:3000] + bytes(len(whole) - 3000))
        files.add(f"{product}-{year}", tmp_path / f"{year}.laz")
    england._points(tmp_path, [tile(england.NATIONAL, 2019), tile(england.FLIGHTS, 2016, "NaN")], BOX, files, made)
    assert list(made) == ["points-2016.laz"] and not (tmp_path / "points-2019.laz").exists()


def test_fine_heights_come_from_the_newest_flight_with_both(tmp_path):
    files, made = Files(tmp_path), {}
    tiles = []
    for year, metres, filled in ((2022, 0.5, 0.2), (2018, 0.25, 1), (2016, 0.5, 1), (2006, 0.25, 1)):
        for product in england.FINE.values():
            count = round(400 / metres)
            grid = np.full((count, count), float(year))
            grid[:, round(count * filled) :] = np.nan
            england.write(tmp_path / f"{product}.tif", grid, BOX, metres)
            files.add(f"{product}-{year}", tmp_path / f"{product}.tif")
            tiles.append(tile(product, year, str(metres)))
    england._fine(tmp_path, tiles, BOX, files, made)
    assert {(each["year"], each["metres"]) for each in made.values()} == {(2018, 0.25)}
    with rasterio.open(tmp_path / "fine-ground.tif") as file:
        assert file.res == (0.25, 0.25) and tuple(file.bounds) == BOX and (file.read(1) == 2018).all()


def test_neighbours_are_made_together():
    near = [england._strip((x, 300_000, x + 1, 300_001)) for x in (400_000, 401_000)]
    assert near[0] == near[1] != england._strip((500_000, 300_000, 500_001, 300_001))

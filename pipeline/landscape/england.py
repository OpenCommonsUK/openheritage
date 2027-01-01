"""Our own copy of the Environment Agency's laser surveys, cut out around each place in England, for whoever draws one.

The Agency's files are 5 km squares, and the points of one can be hundreds of megabytes, so a place takes minutes to download.
Ours have only the place and what is around it: about 250 m around a house, and up to 1 km around a large estate.

`python3 -m pipeline.landscape.england plan <folder>` works out how much of each place to take, in plan.json. `make <folder>
<number>` cuts out one batch of the places there, and `send <folder>` puts them on R2. `finish <folder>` makes the list of all of
them once they are there. The workflow "Laser surveys" does all four. The maps aren't made from this copy, but from the whole
squares, which fetch.py downloads.
"""

import json
import shutil
import sys
import time
import urllib.error
import urllib.request
import zipfile
from collections import OrderedDict
from concurrent.futures import ThreadPoolExecutor
from datetime import date
from pathlib import Path
from threading import Lock

import laspy
import lazrs
import numpy as np
import rasterio
from rasterio.shutil import copy
from rasterio.transform import from_origin
from shapely.geometry import Point, shape

from .. import areas, boundaries
from ..geo import BRITISH
from ..place import PLACES, place_list, read, shared_sources
from ..shapes import Problem
from .fetch import OLDEST_FINE, _full, _tiles
from .grids import EMPTY, mosaic
from .laser import _overlap, _unzipped
from .web import AGENT, CUT_OFF

OURS = "https://files.openheritage.uk"
LIST = "laser.json"
SOURCE = "environment-agency-lidar"

# How far across a place is, in metres, when nothing gives its outline. The first line with one of its tags is used.
ACROSS = (
    (400, "country house|castle|abbey or priory|garden|deer park|fort|roman fort|hillfort|industrial site|harbour|battlefield"),
    (50, "church|chapel|holiday let|historic house|town house|manor house|cottage|farmhouse|lighthouse|mill|watermill|windmill"),
    (50, "bridge|folly|barn or dovecote|gatehouse|bookshop|museum|public building|tombs and memorials|milecastle or turret"),
    (
        1500,
        "hill or mountain|heath or moorland|valley|dunes|marsh or wetland|island|farmland|woodland|parkland|nature|coast|cliffs",
    ),
)
UNKNOWN = 150
LEAST, MOST = 250, 1000  # metres that are kept around a place, which are half of how far across it is
FURTHEST = 4000  # metres from the pin, for a boundary that goes on for miles
MINE = 300  # metres from the pin to a piece of the boundary that is still taken for the place

BATCH = 40  # places that one computer makes
SQUARE = 5000  # metres along the side of the Agency's files
HEIGHTS = {"ground": "lidar_composite_dtm", "surface": "lidar_composite_first_return_dsm"}
ISLES = {**HEIGHTS, "surface": "lidar_composite_last_return_dsm"}  # Scilly and Lundy lack the other
FINE = {"fine-ground": "lidar_tiles_dtm", "fine-surface": "lidar_tiles_dsm"}
NATIONAL, FLIGHTS = "national_lidar_programme_point_cloud", "lidar_point_cloud"
MIDDLE = 200  # metres across the middle of a place, which a flight of part of a square has to cover to be of use
COVERED = 0.8  # how much of it. Water and glass send nothing back
KEPT = 12e9  # bytes of the Agency's files that are kept while a batch is made


# How much to take


def plan(folder, asked=()):
    """The box of each place, on the British National Grid, and which places are made together."""
    listed = {slug: place for slug, place in place_list().items() if place["properties"]["country"] == "England"}
    if wrong := set(asked) - set(listed):
        raise Problem(f"There is no place in England called {', '.join(sorted(wrong))}")
    if asked:
        listed = {slug: listed[slug] for slug in asked}
    outlines = _outlines(listed)
    boxes = {slug: box_of(place, outlines.get(slug), _drawn(slug)) for slug, place in listed.items()}
    # Neighbours go together, so that few of the Agency's files are downloaded twice
    order = sorted(boxes, key=lambda slug: _strip(boxes[slug]))
    batches = [order[start : start + BATCH] for start in range(0, len(order), BATCH)]
    folder.mkdir(parents=True, exist_ok=True)
    (folder / "plan.json").write_text(json.dumps({"boxes": boxes, "batches": batches}), encoding="utf-8")
    print(json.dumps(list(range(len(batches)))))


def _strip(box):
    """Where a box comes in an order that goes up and down the country in strips 20 km wide."""
    east, north = box[0] // SQUARE, box[1] // SQUARE
    strip = east // 4
    return strip, north if strip % 2 else -north, east


def box_of(place, outline=None, drawn=None):
    """The box to keep: the place, and around it half as much again as it is across, within limits."""
    ((x, y),) = BRITISH.to_grid([place["geometry"]["coordinates"][:2]])
    half = across(place["properties"].get("tags", [])) / 2
    boxes = [(x - half, y - half, x + half, y + half)]
    if outline is not None:
        west, south, east, north = outline.bounds
        xs, ys = zip(*BRITISH.to_grid([(a, b) for a in (west, east) for b in (south, north)]))
        boxes.append((min(xs), min(ys), max(xs), max(ys)))
    box = _around(boxes)
    margin = min(max(max(box[2] - box[0], box[3] - box[1]) / 2, LEAST), MOST)
    box = box[0] - margin, box[1] - margin, box[2] + margin, box[3] + margin
    limit = x - FURTHEST, y - FURTHEST, x + FURTHEST, y + FURTHEST
    box = (*map(max, box[:2], limit[:2]), *map(min, box[2:], limit[2:]))
    west, south, east, north = _around([box, drawn] if drawn else [box])
    return [int(west // 10 * 10), int(south // 10 * 10), int(-(-east // 10) * 10), int(-(-north // 10) * 10)]


def _around(boxes):
    west, south, east, north = zip(*boxes)
    return min(west), min(south), max(east), max(north)


def across(tags):
    return next((size for size, some in ACROSS if set(some.split("|")) & set(tags)), UNKNOWN)


def _drawn(slug):
    """The area of the model, if there is one."""
    path = PLACES / slug / "place.json"
    return read(path)["extent"] if path.exists() else None


def _outlines(listed):
    """What is known of the shape of each place: its official boundary, or else its outline on OpenStreetMap."""
    entries = {slug: boundaries._entries(place["properties"]) for slug, place in listed.items() if slug not in boundaries.NOT_IT}
    pieces = boundaries._ask({entry for some in entries.values() for entry in some})
    ids = {slug: name for slug, place in listed.items() if (name := areas._id(place["properties"])) and slug not in areas.NOT_IT}
    things = _boxes(set(ids.values()))
    found = {}
    for slug, place in listed.items():
        pin = Point(place["geometry"]["coordinates"][:2])
        near = [p for entry in entries.get(slug, []) for p in pieces.get(entry, []) if p.distance(pin) < MINE / 70_000]
        thing = things.get(ids.get(slug))
        if thing and "bounds" in thing:
            b = thing["bounds"]
            near.append(shape({"type": "MultiPoint", "coordinates": [(b["minlon"], b["minlat"]), (b["maxlon"], b["maxlat"])]}))
        if near:
            found[slug] = near[0] if len(near) == 1 else _joined(near)
    return found


def _boxes(ids):
    """How far each thing on OpenStreetMap reaches. That is much less to ask of the free servers than its outline."""
    kinds = {kind: ",".join(sorted(name.split("/")[1] for name in ids if name.startswith(kind))) for kind in ("way", "relation")}
    wanted = "".join(f"{kind}(id:{numbers});" for kind, numbers in kinds.items() if numbers)
    found = areas._elements(f"[out:json][timeout:120];({wanted});out ids bb;") if wanted else []
    return {f"{thing['type']}/{thing['id']}": thing for thing in found}


def _joined(shapes):
    west, south, east, north = _around([each.bounds for each in shapes])
    return shape({"type": "MultiPoint", "coordinates": [(west, south), (east, north)]})


# Cutting out


class Files:
    """The Agency's files, downloaded one at a time and kept while there is room."""

    def __init__(self, folder):
        self.folder, self.kept, self.one_at_a_time = folder, OrderedDict(), Lock()
        folder.mkdir(parents=True, exist_ok=True)

    def get(self, tile):
        """A file, or None if the Agency lists it but doesn't have it."""
        address = tile["uri"]
        with self.one_at_a_time:
            if address not in self.kept:
                path = self.folder / ("-".join(address.split("/")[-4:]) + ".zip")
                self.kept[address] = path if self._download(address, path) else None
            self.kept.move_to_end(address)
            while sum(each.stat().st_size for each in self.kept.values() if each) > KEPT:
                _, old = self.kept.popitem(last=False)
                if old:
                    old.unlink()
            return self.kept[address]

    @staticmethod
    def _download(address, path):
        request = urllib.request.Request(address + "?subscription-key=public", headers=AGENT)
        missing = 0
        for wait in (5, 15, 30, 60, 120, 0):
            try:
                with urllib.request.urlopen(request, timeout=120) as answer, open(path, "wb") as file:
                    shutil.copyfileobj(answer, file, 1 << 20)
                if _full(path):
                    return True
                missing += 1
            except urllib.error.HTTPError as error:
                missing += error.code == 404
            except CUT_OFF:
                pass
            if missing == 3:  # it sometimes answers with a 404 or an empty file, and then with the whole one
                path.unlink(missing_ok=True)
                return False
            time.sleep(wait)
        path.unlink(missing_ok=True)
        raise Problem(f"{address} would not download")


def make(folder, batch):
    todo = read(folder / "plan.json")
    slugs = todo["batches"][int(batch)]
    boxes = {slug: todo["boxes"][slug] for slug in slugs}
    files = Files(folder / "from")
    failed = []

    def one(slug, box):
        try:
            _place(folder / "place" / slug / "laser", slug, box, files)
        except Exception as error:  # whatever it is, the other places can still be made
            shutil.rmtree(folder / "place" / slug, ignore_errors=True)
            failed.append(slug)
            print(f"  {slug} failed: {type(error).__name__} {error}", flush=True)

    with ThreadPoolExecutor(2) as pool:  # so that one is cut out while the files of the next are downloaded
        list(pool.map(one, boxes, boxes.values()))
    if failed:  # the rest are still sent
        (folder / "failed.json").write_text(json.dumps(failed), encoding="utf-8")


def _place(folder, slug, box, files):
    tiles = _tiles(BRITISH, box)
    folder.mkdir(parents=True, exist_ok=True)
    made = {}
    national = any(tile["product"]["id"] == HEIGHTS["surface"] for tile in tiles)
    for name, product in (HEIGHTS if national else ISLES).items():
        some = [t for t in tiles if (t["product"]["id"], t["resolution"]["id"]) == (product, "1")]
        if some:
            newest = max(t["year"]["id"] for t in some)
            _heights(folder, name, [t for t in some if t["year"]["id"] == newest], box, 1, files, made)
    _fine(folder, tiles, box, files, made)
    _points(folder, tiles, box, files, made)
    if not made:
        shutil.rmtree(folder)
        print(f"  {slug}: there is no survey", flush=True)
        return
    about = {"place": slug, "made": date.today().isoformat(), "crs": BRITISH.crs, "box": box, "files": made}
    about |= {"license": shared_sources()[SOURCE]["license"], "credit": shared_sources()[SOURCE]["credit"]}
    (folder / "index.json").write_text(json.dumps(about, ensure_ascii=False), encoding="utf-8")
    size = sum(each["bytes"] for each in made.values()) / 1e6
    print(f"  {slug}: {size:.0f} MB, {', '.join(made)}", flush=True)


def _grid(tiles, box, size, files):
    """The heights in a box from some of the Agency's files, with gaps as nan, or None if they have none there."""
    inside = []
    for tile in tiles:
        if path := files.get(tile):
            with zipfile.ZipFile(path) as archive:
                names = [name for name in archive.namelist() if name.lower().endswith((".tif", ".tiff")) and "_HS_" not in name]
            inside += [f"/vsizip/{path.resolve()}/{name}" for name in names]
    near = []
    for name in inside:
        with rasterio.open(name) as source:
            west, south, east, north = source.bounds
        if west < box[2] and east > box[0] and south < box[3] and north > box[1]:
            near.append(name)
    if not near:
        return None
    grid = mosaic(near, box, size)
    return None if np.isnan(grid).all() else grid


def _heights(folder, name, tiles, box, size, files, made, grid=None):
    if grid is None:
        grid = _grid(tiles, box, size, files)
    if grid is None:
        return
    path = folder / f"{name}.tif"
    write(path, grid, box, size)
    made[path.name] = {
        "product": tiles[0]["product"]["id"],
        "year": int(tiles[0]["year"]["id"]),
        "metres": size,
        "empty": round(float(np.isnan(grid).mean()), 3),
        "bytes": path.stat().st_size,
    }


def write(path, grid, box, size):
    """A GeoTIFF of heights, to the nearest 1/128 of a metre. That halves the file, and the survey is right to about 15 cm."""
    pixels = np.where(np.isnan(grid), EMPTY, np.round(grid * 128) / 128).astype("f4")
    about = {"driver": "GTiff", "count": 1, "dtype": "float32", "crs": BRITISH.crs, "nodata": EMPTY}
    about |= {"height": grid.shape[0], "width": grid.shape[1], "transform": from_origin(box[0], box[3], size, size)}
    with rasterio.MemoryFile() as memory:
        with memory.open(**about) as file:
            file.write(pixels, 1)
            file.update_tags(TIFFTAG_COPYRIGHT=shared_sources()[SOURCE]["credit"])
        with memory.open() as file:
            copy(file, path, driver="COG", compress="deflate", predictor=3, level=9, overview_resampling="AVERAGE")


def _middle(box):
    x, y = (box[0] + box[2]) / 2, (box[1] + box[3]) / 2
    return x - MIDDLE / 2, y - MIDDLE / 2, x + MIDDLE / 2, y + MIDDLE / 2


def _fine(folder, tiles, box, files, made):
    """The newest heights that are finer than 1 m, if a flight has both kinds for the middle of the place."""
    kinds = {}
    for tile in tiles:
        size, year = float(tile["resolution"]["id"].replace("NaN", "9")), int(tile["year"]["id"])
        if tile["product"]["id"] in FINE.values() and 0 < size < 1 and year >= OLDEST_FINE:
            kinds.setdefault((year, -size), {}).setdefault(tile["product"]["id"], []).append(tile)
    for (_, size), of in sorted(kinds.items(), reverse=True):
        if len(of) < len(FINE):
            continue
        grids = {}
        for name, product in FINE.items():
            grid = _grid(of[product], box, -size, files)
            if grid is None or _seen(grid, box, -size) < COVERED:
                break
            grids[name] = grid
        else:
            for name, grid in grids.items():
                _heights(folder, name, of[FINE[name]], box, -size, files, made, grid)
            return


def _seen(grid, box, size):
    """How much of the middle of a box a grid has."""
    west, south, east, north = _middle(box)
    part = grid[round((box[3] - north) / size) : round((box[3] - south) / size), round((west - box[0]) / size) :]
    return float((~np.isnan(part[:, : round((east - west) / size)])).mean())


def _points(folder, tiles, box, files, made):
    """The points of the national programme, and of the newest later flight that has the middle of the place."""
    flights = {}
    for tile in tiles:
        if tile["product"]["id"] in (NATIONAL, FLIGHTS):
            flights.setdefault((tile["product"]["id"], int(tile["year"]["id"])), []).append(tile)
    national = sorted(year for product, year in flights if product == NATIONAL)
    covered = sum([_cloud(folder / f"points-{year}.laz", flights[NATIONAL, year], box, files, made) for year in national])
    after = national[-1] if covered >= COVERED else OLDEST_FINE - 1  # an older one is better than none
    others = {y for product, y in flights if product == FLIGHTS and y > after and f"points-{y}.laz" not in made}
    for year in sorted(others, reverse=True):
        path = folder / f"points-{year}.laz"
        if _cloud(path, flights[FLIGHTS, year], box, files, made) >= COVERED:
            return
        path.unlink(missing_ok=True)
        made.pop(path.name, None)


def _cloud(path, tiles, box, files, made):
    """Cuts the points in a box out of some files. Returns how much of the middle of the box they cover.

    A few of the Agency's files are damaged, and go on as zeros after the first few million points. Those can't be used.
    """
    middle, seen, count, writer = _middle(box), np.zeros((20, 20), bool), 0, None
    try:
        for tile in tiles:
            for cloud in _unzipped(archive) if (archive := files.get(tile)) else ():
                with laspy.open(cloud, laz_backend=laspy.LazBackend.LazrsParallel) as reader:  # which sees the damage first
                    if not _overlap(reader.header, box):
                        continue
                    if writer is None:
                        writer = laspy.open(path, "w", header=_header(reader.header))
                    for chunk in _chunks(reader, tile):
                        x, y = np.asarray(chunk.x), np.asarray(chunk.y)
                        mine = (x >= box[0]) & (x < box[2]) & (y > box[1]) & (y <= box[3])
                        if not mine.any():
                            continue
                        writer.write_points(_same(chunk[mine], writer.header))
                        count += int(mine.sum())
                        column, row = ((at - low) // (MIDDLE / 20) for at, low in ((x[mine], middle[0]), (y[mine], middle[1])))
                        inside = (column >= 0) & (column < 20) & (row >= 0) & (row < 20)
                        seen[row[inside].astype(int), column[inside].astype(int)] = True
    finally:
        if writer is not None:
            writer.close()
    if not count:
        path.unlink(missing_ok=True)
        return 0
    about = {"product": tiles[0]["product"]["id"], "year": int(tiles[0]["year"]["id"]), "points": count}
    made[path.name] = about | {"bytes": path.stat().st_size}
    return float(seen.mean())


def _chunks(reader, tile):
    try:
        yield from reader.chunk_iterator(4_000_000)
    except lazrs.LazrsError as error:
        print(f"  {tile['uri']} is damaged, and is left out: {error}", flush=True)


def _header(theirs):
    header = laspy.LasHeader(point_format=theirs.point_format, version=theirs.version)
    header.scales, header.offsets = theirs.scales, theirs.offsets
    header.vlrs.extend(vlr for vlr in theirs.vlrs if vlr.user_id == "LASF_Projection")
    header.global_encoding = theirs.global_encoding
    return header


def _same(points, header):
    """Points as the file that they go into keeps them, as flights can differ in that."""
    if points.point_format == header.point_format and all(
        np.array_equal(getattr(points, of), getattr(header, of)) for of in ("scales", "offsets")
    ):
        return points
    moved = laspy.ScaleAwarePointRecord.zeros(len(points), header=header)
    names = set(moved.point_format.dimension_names) & set(points.point_format.dimension_names)
    for name in names - {"X", "Y", "Z"}:
        most = moved.point_format.dimension_by_name(name).max  # older kinds of file count no more than 7 returns
        moved[name] = np.asarray(points[name]) if most is None else np.minimum(points[name], most)
    moved.x, moved.y, moved.z = np.asarray(points.x), np.asarray(points.y), np.asarray(points.z)
    return moved


# Sending


def send(folder):
    """Puts the files on R2, with what says which there are last."""
    from ..publish import BRIEFLY, HOUR, Bucket

    bucket = Bucket()

    def one(path):
        slug = path.parent.parent.name
        start = f"place/{slug}/laser/"
        before = bucket.names(start)
        ours = sorted(each for each in path.parent.iterdir() if each != path)
        for each in ours:
            bucket.write(start + each.name, each.read_bytes(), HOUR)
        bucket.write(start + path.name, path.read_bytes(), BRIEFLY)
        for old in set(before) - {start + each.name for each in (*ours, path)}:
            bucket.delete(old)

    done = sorted(folder.glob("place/*/laser/index.json"))
    with ThreadPoolExecutor(4) as pool:
        list(pool.map(one, done))
    print(f"{len(done)} places sent")
    if (folder / "failed.json").exists():
        raise Problem(f"These failed, so run the workflow again with their names: {' '.join(read(folder / 'failed.json'))}")


def finish(_):
    """The list of all of the places that have files, and what those are."""
    from ..publish import BRIEFLY, Bucket

    bucket = Bucket()
    with ThreadPoolExecutor(16) as pool:
        found = list(pool.map(lambda slug: bucket.read(f"place/{slug}/laser/index.json")[0], sorted(place_list())))
    places = {
        each["place"]: {"address": f"{OURS}/place/{each['place']}/laser/", "box": each["box"], "files": each["files"]}
        for each in found
        if each
    }
    source = shared_sources()[SOURCE]
    about = {"crs": BRITISH.crs, "license": source["license"], "credit": source["credit"], "places": places}
    bucket.write(LIST, json.dumps(about, ensure_ascii=False).encode(), BRIEFLY)
    size = sum(file["bytes"] for each in places.values() for file in each["files"].values())
    print(f"{len(places)} places have a survey, {size / 1e9:.1f} GB")


if __name__ == "__main__":
    what, where, *rest = sys.argv[1:]
    if what == "plan":
        plan(Path(where), rest)
    else:
        {"make": make, "send": send, "finish": finish}[what](Path(where), *rest)

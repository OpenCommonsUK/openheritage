"""Gardens that are laid out by hand, from the files in a place's gardens/ folder: their ground, and every plant in them."""

import math
import zlib
from functools import cached_property

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage
from scipy.spatial import KDTree
from shapely import contains_xy
from shapely.geometry import Polygon
from shapely.ops import unary_union

from ..place import features, read
from .grids import colour, noise, sample

FINE = 8  # cells to the metre
AROUND = 6  # metres painted outside the outline
DRIFT = 5  # plants in a group
DESCRIBED, GUESSED = 3, 4  # how sure we are, as in pipeline/downloads.py
SURFACES = {
    "lawn": "#6f8450", "bed": "#4f3d2c", "gravel": "#b9a988", "pebblestone": "#b2aea5", "paving_stones": "#a8a294", "brick": "#8f5f4a", "sett": "#7d7a74",
    "asphalt": "#6c6a66", "earth": "#7a6248", "woodchips": "#8b6f4e", "wood": "#8a7355",
}  # fmt: skip
# Grown flat along a wall, wires or a frame, so they face the way the row runs.
TRAINED = {"espalier", "cordon", "raspberry", "pleached-lime", "pleached-hornbeam"}


def of(place):
    mapped = {thing["id"]: thing["properties"].get("osm", "") for thing in place.guide}
    paths = sorted((place.folder / "gardens").glob("*.geojson"))
    return [Garden(path, place.library, place.grid, mapped.get(path.stem, "")) for path in paths]


class Garden:
    """One garden, in metres of its own: `u` runs along the side that is nearest to east, and `v` runs to the right of that."""

    def __init__(self, path, library, national, mapped=""):
        self.name = path.stem
        self.mapped = [name for name in mapped.split(";") if name]  # its OpenStreetMap ids
        self.file = read(path)
        self.features = features(path)
        self.library, self.national = library, national
        self.keeps_trees = self.file.get("keeps_trees", False)
        edge = Polygon(self.national.to_grid(self.of_kind("outline")[0]["geometry"]["coordinates"][0]))
        x, y = _side(edge)
        self.along = np.array(max(((x, y), (-x, -y), (y, -x), (-y, x))))
        self.across = np.array([self.along[1], -self.along[0]])
        self.zero = np.array(edge.exterior.coords[0])

    def of_kind(self, *kinds):
        return [f for f in self.features if f["properties"]["kind"] in kinds]

    def outline(self, osm):
        """Its edge on the grid. Wherever OpenStreetMap says it reaches is part of it too."""
        found = Polygon(self.national.to_grid(self.of_kind("outline")[0]["geometry"]["coordinates"][0]))
        return unary_union([found, *(osm.area(name) for name in self.mapped if name[0] != "n")])

    def local(self, points):
        away = np.asarray(points, float) - self.zero
        return np.stack([away @ self.along, away @ self.across], -1)

    def grid(self, u, v):
        return self.zero + np.multiply.outer(u, self.along) + np.multiply.outer(v, self.across)

    def corners(self, feature):
        """The points of a line, or of the outside of an area, in the garden's own metres."""
        points = feature["geometry"]["coordinates"]
        return self.local(self.national.to_grid(points if feature["geometry"]["type"] == "LineString" else points[0]))

    def box(self, feature):
        points = self.corners(feature).round(2)
        return *points.min(0), *points.max(0)

    @cached_property
    def frame(self):
        """The part that is painted, as (left, top, right, bottom) in the garden's own metres."""
        left, top, right, bottom = self.box(self.of_kind("outline")[0])
        return math.floor(left) - AROUND, math.floor(top) - AROUND, math.ceil(right) + AROUND, math.ceil(bottom) + AROUND

    def reach(self):
        """A box on the grid that holds its middle, where the closest tiles are worth cutting."""
        left, top, right, bottom = self.box(self.of_kind("outline")[0])
        edge = self.grid(np.array([left, right, left, right]), 0) + np.multiply.outer(
            np.array([top, top, bottom, bottom]), self.across
        )
        return *edge.min(0), *edge.max(0)

    def cells(self):
        """The `u` and `v` of the middle of every cell that is painted."""
        left, top, right, bottom = self.frame
        return np.meshgrid(np.arange(left, right, 1 / FINE) + 0.5 / FINE, np.arange(top, bottom, 1 / FINE) + 0.5 / FINE)

    def stretched(self, layers, box, size):
        """Pictures on the grid, turned to line up with the garden."""
        u, v = self.cells()
        x, y = np.moveaxis(self.zero + u[..., None] * self.along + v[..., None] * self.across, -1, 0)
        return sample(layers, box, size, x, y)

    def mask(self, shapes, soft):
        """1 inside the shapes and 0 outside, blurred over `soft` metres at the edge."""
        left, top, right, bottom = self.frame
        picture = Image.new("L", ((right - left) * FINE * 2, (bottom - top) * FINE * 2))
        draw = ImageDraw.Draw(picture)
        for points in shapes:
            draw.polygon([tuple(p) for p in (np.asarray(points) - (left, top)) * FINE * 2], fill=255)
        picture = picture.resize((picture.width // 2, picture.height // 2), Image.Resampling.BILINEAR)
        return ndimage.gaussian_filter(np.asarray(picture, "f4") / 255, soft * FINE)

    def paint(self, job, ground, brightness):
        """Its ground as a picture from 0 to 1, and how much of it to show over the ground around it."""
        picture = self.stretched(ground, job.core, 0.5)
        laser = self.stretched([np.nan_to_num(brightness)], job.core, 0.5)[0]
        laser = (laser / max(np.percentile(laser, 90), 1e-6)).clip(0.2, 1.1)
        shape = laser.shape
        grain, small, large, broad = (noise(shape, *n) for n in ((1, 1), (3, 2), (9, 3), (40, 4)))
        inside = self.mask([self.corners(f) for f in self.of_kind("outline")], 0.1)
        grass = colour(SURFACES["lawn"]) * np.array([1, 1, 0.95], "f4")[:, None, None]
        grass = grass * (1 + 0.04 * small + 0.05 * large + 0.03 * broad + 0.1 * (laser - 0.9))
        lawn = self.mask([self.corners(f) for f in self.of_kind("lawn")], 0.1) if self.keeps_trees else inside
        picture = picture * (1 - lawn) + grass * lawn
        stripes = np.sign(np.sin(self.cells()[1] * np.pi / 0.9))
        picture *= 1 + 0.022 * stripes * self.mask([self.corners(f) for f in self.of_kind("lawn")], 0.1)
        laid = [(name, 0.035, 0.08, 0.5, f) for f in self.of_kind("path") for name in [f["properties"].get("surface", "gravel")]]
        dug = [("bed", 0.1, 0.35, 0.35, f) for f in self.of_kind("bed")]
        shown = lawn
        for look in dict.fromkeys(item[:4] for item in laid + dug):
            name, rough, lift, middle = look
            here = self.mask([self.corners(item[4]) for item in laid + dug if item[:4] == look], 0.06)
            texture = colour(SURFACES[name]) * (1 + rough * (grain + 0.8 * small + 0.8 * large)) * (1 + lift * (laser - middle))
            picture = picture * (1 - here) + texture * here
            picture *= 1 - here * (1 - here)  # a dark line along the edge
            shown = np.maximum(shown, here)
        picture *= 1 - 0.42 * self.mask(self._shadows(job), 0.15) * inside
        return picture.clip(0, 1), ndimage.gaussian_filter(shown, 0.1 * FINE)

    def _shadows(self, job):
        """What the garden's walls shade, on the side away from the sun."""
        sun = job.settings["sun"]
        azimuth = math.radians(sun["azimuth"])
        away = -np.array([math.sin(azimuth), math.cos(azimuth)]) / math.tan(math.radians(sun["altitude"]))
        away = np.array([away @ self.along, away @ self.across])
        left, top, right, bottom = self.frame
        for wall in job.place.barriers:
            if wall["properties"].get("barrier") != "wall":
                continue
            points = self.corners(wall)
            if ((points > (left, top)) & (points < (right, bottom))).all():
                throw = away * wall["properties"]["height"] * 0.9
                yield from ([a, b, b + throw, a + throw] for a, b in zip(points, points[1:]))

    def planting(self, brightness, box):
        """Every plant: kind, u, v, height, spread (from the middle to the edge), how sure we are, and the way it faces."""
        found = []
        trees = self._dark_spots(brightness, box) if self.of_kind("orchard") else None
        for feature in self.features:
            tags = feature["properties"]
            if "plants" not in tags:
                continue
            # A thing's id decides how its plants fall, so changing one bed leaves the others as they were.
            random = np.random.default_rng(zlib.crc32(f"{self.name}/{feature['id']}".encode()))
            if tags["kind"] == "bed":
                plants = getattr(self, "_" + tags["layout"]["pattern"])(feature, random)
            else:
                ways = {"row": self._row, "orchard": self._orchard, "plants": self._singles, "meadow": self._meadow}
                plants = ways[tags["kind"]](feature, trees, random)
            basis = (self.file["evidence"] | tags.get("evidence", {}))["plants"]["basis"]
            sure = GUESSED if basis in ("typical", "guess") else DESCRIBED
            for line, u, v, facing in plants:
                height = line.get("height") or self.library.plants[line["plant"]]["height"]
                spread = line.get("spread") or tags["layout"]["spacing"] * 1.04
                if line["plant"] not in TRAINED:
                    height, spread = height * random.uniform(0.85, 1.15), spread * random.uniform(0.88, 1.12)
                    facing = random.uniform(0, math.tau)
                found.append((line["plant"], u, v, height, spread / 2, sure, facing))
        return found

    def _row(self, feature, _, random):
        """Plants evenly spaced along a line, with half a space at each end."""
        tags = feature["properties"]
        turn = math.atan2(self.along[1], self.along[0])
        lines = [line for line in tags["plants"] for _ in range(line.get("share", 1))]
        points = self.corners(feature)
        number = 0
        for start, end in zip(points, points[1:]):
            count = max(1, int(np.hypot(*(end - start)) / tags["layout"]["spacing"] + 0.01))
            facing = turn - math.atan2(end[1] - start[1], end[0] - start[0])
            for i in range(count):
                yield lines[number % len(lines)], *(start + (end - start) * (i + 0.5) / count), facing
                number += 1

    def _meadow(self, feature, _, random):
        """Flowers in grass or under trees: the groups of a border, but scattered, never in rows."""
        stray = feature["properties"]["layout"]["spacing"] * 0.7
        for line, u, v, facing in self._drifts(feature, random):
            yield line, u + random.uniform(-stray, stray), v + random.uniform(-stray, stray), facing

    def _singles(self, feature, _, random):
        points = feature["geometry"]["coordinates"]
        points = self.local(self.national.to_grid([points] if feature["geometry"]["type"] == "Point" else points))
        lines = [line for line in feature["properties"]["plants"] for _ in range(line.get("share", 1))]
        for number, (u, v) in enumerate(points):
            yield lines[number % len(lines)], u, v, 0

    def _dark_spots(self, brightness, box):
        """Where single trees stand: they show as dark spots in the brightness of mown grass."""
        laser = self.stretched([np.nan_to_num(brightness)], box, 0.5)[0]
        spots = ndimage.gaussian_filter(laser, 2.2 * FINE) - ndimage.gaussian_filter(laser, 0.75 * FINE)
        dark = spots > np.percentile(laser, 97) * 0.028
        row, column = np.nonzero((spots == ndimage.maximum_filter(spots, size=int(3.6 * FINE))) & dark)
        return (column + 0.5) / FINE + self.frame[0], (row + 0.5) / FINE + self.frame[1]

    def _orchard(self, feature, trees, random):
        u, v = trees
        lines = [line for line in feature["properties"]["plants"] for _ in range(line.get("share", 1))]
        for point in np.stack(trees, -1)[contains_xy(Polygon(self.corners(feature)), u, v)]:
            yield lines[int(random.integers(len(lines)))], *point, 0

    def _places(self, feature, along, across):
        """Points `along` apart in rows that are `across` apart, inside a bed of any shape: the row each is in, `u` and `v`."""
        bed = Polygon(self.corners(feature))
        way = _side(bed)
        if (bearing := feature["properties"]["layout"].get("bearing")) is not None:
            east, north = math.sin(math.radians(bearing)), math.cos(math.radians(bearing))
            way = np.array([[east, north] @ self.along, [east, north] @ self.across])
        side = np.array([way[1], -way[0]])
        corners = np.array(bed.exterior.coords)
        (low, near), (high, far) = (edge(corners @ np.stack([way, side], -1), 0) for edge in (np.min, np.max))
        rows, count = max(1, round((far - near) / across)), max(1, round((high - low) / along))
        row, number = (n.ravel() for n in np.mgrid[0:rows, 0:count])
        ahead, aside = low + (number + 0.5) * (high - low) / count, near + (row + 0.5) * (far - near) / rows
        points = np.multiply.outer(ahead, way) + np.multiply.outer(aside, side)
        inside = contains_xy(bed, *points.T)
        return row[inside], points[inside]

    def _rows(self, feature, random):
        """Straight rows, with one kind in each."""
        tags = feature["properties"]
        spacing = tags["layout"]["spacing"]
        lines = [line for line in tags["plants"] for _ in range(line.get("share", 1))]
        first = int(random.integers(len(lines)))
        for row, point in zip(*self._places(feature, spacing, tags["layout"].get("row_spacing", spacing))):
            yield lines[(first + row) % len(lines)], *(point + random.normal(0, 0.05 * spacing, 2)), 0

    def _drifts(self, feature, random):
        """Groups that run into each other. If the bed has a front, low plants are there and tall ones are at the back."""
        tags = feature["properties"]
        layout, spacing = tags["layout"], tags["layout"]["spacing"]
        _, points = self._places(feature, spacing, layout.get("row_spacing", spacing))
        points = points + random.normal(0, 0.12 * spacing, points.shape)
        lines = [line for line in tags["plants"] for _ in range(line.get("share", 1))]
        middles = points[random.permutation(len(points))[: max(1, round(len(points) / DRIFT))]]
        if "front" in layout:
            front = math.radians(layout["front"])
            front = np.array([math.sin(front), math.cos(front)])
            forward = points @ np.array([front @ self.along, front @ self.across])
            depth = (forward.max() - middles @ np.array([front @ self.along, front @ self.across])) / max(np.ptp(forward), 0.1)
            lines.sort(key=lambda line: line.get("height") or self.library.plants[line["plant"]]["height"])
            place = depth.clip(0, 1) * (len(lines) - 1) + random.normal(0, 0.12 * len(lines), len(middles))
            chosen = place.round().astype(int).clip(0, len(lines) - 1)
        else:
            chosen = np.resize(random.permutation(len(lines)), len(middles))
        _, nearest = KDTree(middles).query(points)
        for point, drift in zip(points, nearest):
            yield lines[chosen[drift]], *point, 0


def _side(shape):
    """The way the longest side of a shape runs, as a step of one metre."""
    corners = np.array(shape.minimum_rotated_rectangle.exterior.coords)[:3]
    sides = np.diff(corners, axis=0)
    longest = sides[np.argmax(np.hypot(*sides.T))]
    return longest / np.hypot(*longest)

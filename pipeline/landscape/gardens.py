"""Gardens that are laid out by hand, from the files in a place's gardens/ folder: their ground, and every plant in them."""

import math
from functools import cached_property

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage
from shapely.geometry import Polygon

from ..geo import to_grid
from ..place import features, read
from .grids import colour, noise, sample

FINE = 8  # cells to the metre
AROUND = 6  # metres painted outside the outline
DESCRIBED, GUESSED = 3, 4  # how sure we are, as in pipeline/downloads.py
SURFACES = {"path": "#b9a988", "bed": "#4f3d2c", "lawn": "#6f8450"}
TRAINED = {"espalier", "cordon", "raspberry"}  # grown flat along a wall or wires, so they face the way the row runs
# Metres high when full grown. The library says what a plant looks like, and this says how big a gardener lets it get.
HEIGHTS = {
    "achillea": 0.8, "aster": 0.85, "beans": 2.0, "beetroot": 0.35, "cabbage": 0.45, "canna": 1.3, "chard": 0.55, "cosmos": 1.1,
    "currant": 1.1, "dahlia": 1.1, "delphinium": 1.7, "dianthus": 0.3, "echinops": 1.3, "geranium": 0.48, "grass": 1.4,
    "helenium": 1.1, "kale": 0.8, "lavender": 0.5, "leek": 0.6, "lettuce": 0.25, "pelargonium": 0.4, "peony": 0.8, "phlox": 1.0,
    "potato": 0.55, "rhubarb": 0.78, "rose": 1.05, "rudbeckia": 0.85, "sage": 0.5, "salvia": 0.68, "sedum": 0.48, "squash": 0.45,
}  # fmt: skip
BORDER = ("delphinium", "helenium", "phlox", "geranium", "achillea", "salvia", "aster", "rudbeckia", "grass", "peony", "sedum",
          "echinops")  # fmt: skip
VEGETABLES = ("leek", "cabbage", "lettuce", "beetroot", "beans", "chard", "potato", "kale")
# Beds planted in a pattern: which plants, and metres between them along the bed and across it.
PATTERNS = {
    "rhubarb": (("rhubarb",), 1.5, 1.35),
    "roses": (("rose",), 1.15, 1.1),
    "herbs": (("lavender", "sage", "geranium", "dianthus", "salvia"), 0.75, 0.75),
    "cut-flowers": (("dahlia", "cosmos", "dahlia", "rudbeckia"), 0.75, 0.75),
    "mixed-border": (("geranium", "sedum", "phlox", "aster", "grass", "currant"), 1.0, 1.0),
    "bedding": (("pelargonium", "canna", "pelargonium"), 0.5, 0.5),
    "squash": (("squash",), 1.5, 1.5),
}
PLANTINGS = ("herbaceous", "vegetables", *PATTERNS)


def of(place):
    return [Garden(path) for path in sorted((place.folder / "gardens").glob("*.geojson"))]


class Garden:
    """One garden, in metres of its own: `u` runs along it, `turn` degrees anticlockwise from east, and `v` runs to the right of that."""

    def __init__(self, path):
        self.name = path.stem
        self.file = read(path)
        self.features = features(path)
        angle = math.radians(self.file["turn"])
        self.along = np.array([math.cos(angle), math.sin(angle)])
        self.across = np.array([self.along[1], -self.along[0]])
        self.zero = np.array(to_grid(self.of_kind("outline")[0]["geometry"]["coordinates"][0][0]))

    def of_kind(self, *kinds):
        return [f for f in self.features if f["properties"]["kind"] in kinds]

    def outline(self, osm):
        """Its edge on the grid. Wherever OpenStreetMap says it reaches is part of it too."""
        found = Polygon(to_grid(self.of_kind("outline")[0]["geometry"]["coordinates"][0]))
        return found.union(osm.area(self.file["osm"])) if "osm" in self.file else found

    def local(self, points):
        away = np.asarray(points, float) - self.zero
        return np.stack([away @ self.along, away @ self.across], -1)

    def grid(self, u, v):
        return self.zero + np.multiply.outer(u, self.along) + np.multiply.outer(v, self.across)

    def corners(self, feature):
        """The points of a line, or of the outside of an area, in the garden's own metres."""
        points = feature["geometry"]["coordinates"]
        return self.local(to_grid(points if feature["geometry"]["type"] == "LineString" else points[0]))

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
        picture = picture * (1 - inside) + grass * inside
        stripes = np.sign(np.sin(self.cells()[1] * np.pi / 0.9))
        picture *= 1 + 0.022 * stripes * self.mask([self.corners(f) for f in self.of_kind("lawn")], 0.1)
        for kind, rough, lift, middle in (("path", 0.035, 0.08, 0.5), ("bed", 0.1, 0.35, 0.35)):
            here = self.mask([self.corners(f) for f in self.of_kind(kind)], 0.06)
            texture = colour(SURFACES[kind]) * (1 + rough * (grain + 0.8 * small + 0.8 * large)) * (1 + lift * (laser - middle))
            picture = picture * (1 - here) + texture * here
            picture *= 1 - here * (1 - here)  # a dark line along the edge
        picture *= 1 - 0.42 * self.mask(self._shadows(job), 0.15) * inside
        return picture.clip(0, 1), ndimage.gaussian_filter(inside, 0.1 * FINE)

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
        random = np.random.default_rng(1772)
        found = []
        trees = self._dark_spots(brightness, box) if self.of_kind("orchard") else None
        for feature in self.features:
            tags = feature["properties"]
            sure = DESCRIBED if tags.get("known") == "described" else GUESSED
            if tags["kind"] == "row":
                plants = self._row(feature, random)
            elif tags["kind"] == "orchard":
                plants = self._orchard(feature, trees, random)
            elif tags["kind"] == "bed" and "planting" in tags:
                bed = {"herbaceous": self._border, "vegetables": self._vegetables}.get(tags["planting"], self._pattern)
                plants = bed(self.box(feature), tags, random)
            else:
                continue
            found += [(*plant[:5], sure, plant[5] if len(plant) > 5 else random.uniform(0, math.tau)) for plant in plants]
        return found

    def _row(self, feature, random):
        """Plants evenly spaced along a line, with half a space at each end."""
        tags = feature["properties"]
        angle = math.radians(self.file["turn"])
        points = self.corners(feature)
        for start, end in zip(points, points[1:]):
            count = max(1, int(np.hypot(*(end - start)) / tags["spacing"] + 0.01))
            runs = angle - math.atan2(end[1] - start[1], end[0] - start[0])
            for i in range(count):
                u, v = start + (end - start) * (i + 0.5) / count
                facing = runs if tags["plant"] in TRAINED else random.uniform(0, math.tau)
                yield tags["plant"], u, v, tags["height"], tags["spread"] / 2, facing

    def _dark_spots(self, brightness, box):
        """Where single trees stand: they show as dark spots in the brightness of mown grass."""
        laser = self.stretched([np.nan_to_num(brightness)], box, 0.5)[0]
        spots = ndimage.gaussian_filter(laser, 2.2 * FINE) - ndimage.gaussian_filter(laser, 0.75 * FINE)
        dark = spots > np.percentile(laser, 97) * 0.028
        row, column = np.nonzero((spots == ndimage.maximum_filter(spots, size=int(3.6 * FINE))) & dark)
        return (column + 0.5) / FINE + self.frame[0], (row + 0.5) / FINE + self.frame[1]

    def _orchard(self, feature, trees, random):
        u, v = trees
        left, top, right, bottom = self.box(feature)
        mine = (u > left) & (u < right) & (v > top) & (v < bottom)
        tags = feature["properties"]
        for u, v in zip(u[mine], v[mine]):
            yield tags["plant"], u, v, random.uniform(*tags["height"]), random.uniform(*tags["spread"]) / 2

    def _border(self, box, tags, random):
        """Drifts of flowers, low at the front and tall at the back."""
        left, top, right, bottom = box
        drift = None
        for v in np.arange(top + 0.5, bottom - 0.3, 0.82):
            for back in np.arange(0.45, right - left - 0.3, 0.85):
                if random.random() < 0.55 or drift is None:
                    drift = str(random.choice([k for k in BORDER if 1.2 <= back < 2.8 or (HEIGHTS[k] < 0.75) == (back < 1.2)]))
                u = right - back if tags["front"] == "east" else left + back
                height = HEIGHTS[drift] * random.uniform(0.85, 1.15)
                yield drift, u + random.normal(0, 0.12), v + random.normal(0, 0.12), height, random.uniform(0.38, 0.55)

    def _vegetables(self, box, _, random):
        """Two rows of one crop, then two of the next. Beans take one row, because they are tall."""
        left, top, right, bottom = box
        u, crop = left + 0.5, int(random.integers(len(VEGETABLES)))
        while u < right - 0.3:
            plant = VEGETABLES[crop % len(VEGETABLES)]
            close = plant == "lettuce"
            for _ in range(1 if plant == "beans" else 2):
                if u > right - 0.3:
                    break
                for v in np.arange(top + 0.4, bottom - 0.2, 0.45 if close else 0.62):
                    height = HEIGHTS[plant] * random.uniform(0.8, 1.15)
                    yield plant, u + random.normal(0, 0.03), v + random.normal(0, 0.05), height, 0.2 if close else 0.3
                u += 0.72
            crop, u = crop + 1, u + 0.15

    def _pattern(self, box, tags, random):
        """Plants on a grid, with the kinds drifting into each other."""
        left, top, right, bottom = box
        kinds, along, across = PATTERNS[tags["planting"]]
        for u in np.arange(left + along / 2, right - along / 4, along):
            for v in np.arange(top + across / 2, bottom - across / 4, across):
                drift = (math.sin(u * 0.45) + math.cos(v * 0.9 + u * 0.13) + 2) * 1.6 + random.uniform(0, 0.9)
                plant = kinds[int(drift) % len(kinds)]
                height = HEIGHTS[plant] * random.uniform(0.82, 1.2)
                yield plant, u + random.normal(0, 0.08), v + random.normal(0, 0.08), height, min(along, across) * 0.52

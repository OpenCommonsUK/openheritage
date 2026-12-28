"""Compares the shapes that people have drawn with the laser survey, seen from above.

A picture can look right when an arch is three metres out of place. The survey doesn't look at the picture.
"""

from dataclasses import dataclass

import numpy as np
from scipy import ndimage
from shapely.geometry import MultiPoint, box

from ..scene import Scene
from .measure import Heights

STEP = 0.5  # metres between the points that are compared
NEAR = 0.5  # metres. Nearer than this is as good as the survey can tell
ENOUGH = 0.8  # the share of a building's roof that has to be near
ALIKE = 0.05  # shares nearer to each other than this say nothing about which way a building faces
FEW = 12  # points away from the edges. With fewer, one of them decides, so it says nothing about the shape


@dataclass
class Compared:
    building: object
    points: int = 0
    near: float = 0.0  # the share of the points within NEAR
    middle: float = 0.0  # the middle difference in metres. Above 0, the shape is too high
    turned: float = 0.0  # the share that would be near if the shape faced the other way
    bare: bool = False  # nothing stands there in the survey
    worst: tuple = ()  # the biggest piece that is wrong: x and y in the shape's own metres, square metres, and how far out

    @property
    def told(self):
        return self.points >= FEW and not self.bare

    @property
    def backwards(self):
        """Whether the shape would fit clearly better if it faced the other way."""
        return self.told and self.turned > self.near + ALIKE

    @property
    def symmetrical(self):
        """Whether the survey can't tell the shape's front from its back."""
        return self.told and self.good and self.turned >= self.near - ALIKE

    @property
    def good(self):
        return self.near >= ENOUGH and abs(self.middle) <= NEAR

    def __str__(self):
        name = self.building.tags["name"]
        if self.bare:
            return f"? {name}: nothing stands there in the survey. It may be older than the building, or not cover it, or it stands somewhere else"
        if not self.told:
            return f"? {name}: the survey can't tell, because it is too small or thin, made of glass or outside the area. Use photographs"
        text = f"{'✓' if self.good else '✗'} {name}: {self.near:.0%} of it is within {NEAR} m of the survey"
        if abs(self.middle) >= 0.1:
            text += f". Most of it is {abs(self.middle):.1f} m too {'high' if self.middle > 0 else 'low'}"
        if self.backwards:
            text += f". Turned round, {self.turned:.0%} of it would be, so it may face the wrong way"
        elif self.symmetrical:
            text += ". It would fit as well turned round, so see from photographs which way it faces"
        if self.worst:
            x, y, area, out = self.worst
            text += f". The biggest difference is round x {x:.0f}, y {y:.0f}: {area:.0f} m² that is {abs(out):.1f} m too "
            text += "high" if out > 0 else "low, unless a tree stands over it"
        return text


def run(job, names=()):
    """What the survey says about each standing building with a drawn shape, or about those that are named."""
    heights = Heights(job)
    if not heights.measured:
        return None
    wanted = [b for b in job.place.buildings if b.model and not b.former and (not names or b.id in names)]
    return [building(job.place, each, heights) for each in wanted]


def building(place, wanted, heights):
    scene = Scene(place)
    for osm in wanted.outlines if wanted.on_top else ():
        if osm in place.surveyed:
            scene.surveyed(osm)
    scene.building(wanted, wanted.shown)
    corners, _, materials, _ = scene.mesh.arrays()
    corners = corners[materials != scene.materials.index("glass")] + [*scene.origin, 0]  # a laser goes through glass
    if not len(corners) or not box(*place.settings["extent"]).contains(MultiPoint(corners.reshape(-1, 3)[:, :2])):
        return Compared(wanted)
    found = _against(place, wanted, corners, heights)
    if found.told:
        found.turned = max(
            _against(place, wanted, turned, heights).near
            for turned in turned_round(corners, wanted.model.get("turn", 0), place.grid.to_grid(wanted.anchor))
        )
    return found


def turned_round(corners, turn, zero):
    """The same shape facing the other way: on the same spot, and as it would be if `turn` were half a circle out."""
    along = np.radians(turn)
    axes = np.array([[np.cos(along), np.sin(along)], [-np.sin(along), np.cos(along)]])
    flat = corners[..., :2].reshape(-1, 2) @ axes.T
    middle = (flat.min(0) + flat.max(0)) / 2 @ axes
    return [np.concatenate([2 * np.array(at) - corners[..., :2], corners[..., 2:]], -1) for at in (middle, zero)]


def _against(place, wanted, corners, heights):
    low = np.floor(corners.reshape(-1, 3).min(0)[:2] / STEP - 1) * STEP
    high = np.ceil(corners.reshape(-1, 3).max(0)[:2] / STEP + 1) * STEP
    top = from_above(corners, low, high)
    rows, columns = np.indices(top.shape)
    x, y = low[0] + (columns + 0.5) * STEP, low[1] + (rows + 0.5) * STEP
    ground, surface = heights.around(box(*low, *high))(x, y)
    there = ~np.isnan(top) & (np.nan_to_num(top) > ground + 0.5)  # what is lower is lost in the grass
    out, plain = np.where(there, _outside(surface, top), 0), np.where(there, surface - top, 0)
    whole = there & ndimage.binary_erosion(there, np.ones((3, 3)))  # a survey sees only some of what is thinner than this
    if whole.sum() < FEW:
        return Compared(wanted, int(whole.sum()))
    if np.percentile((surface - ground)[whole], 90) < 0.5:
        return Compared(wanted, int(whole.sum()), bare=True)
    off = np.abs(out[there])
    return Compared(
        wanted,
        int(whole.sum()),
        float((off <= NEAR).mean()),
        float(np.median(-plain[whole])),
        worst=_worst(place, wanted, -out, -plain, x, y),
    )


def from_above(corners, low, high):
    """The height of the highest triangle at each point, and nan where there is none. The first row is the south."""
    across, up = np.round((high - low) / STEP).astype(int)
    top = np.full((up, across), np.nan)
    for a, b, c in corners:
        size = (b[0] - a[0]) * (c[1] - a[1]) - (c[0] - a[0]) * (b[1] - a[1])
        if abs(size) < 1e-9:
            continue  # upright, so it can't be seen from above
        flat = np.stack([a[:2], b[:2], c[:2]])
        x0, y0 = np.floor((flat.min(0) - low) / STEP).astype(int)
        x1, y1 = np.ceil((flat.max(0) - low) / STEP).astype(int)
        x, y = np.meshgrid((np.arange(x0, x1) + 0.5) * STEP + low[0], (np.arange(y0, y1) + 0.5) * STEP + low[1])
        u = ((x - a[0]) * (c[1] - a[1]) - (c[0] - a[0]) * (y - a[1])) / size
        v = ((b[0] - a[0]) * (y - a[1]) - (x - a[0]) * (b[1] - a[1])) / size
        inside = (u >= -1e-6) & (v >= -1e-6) & (u + v <= 1 + 1e-6)
        here = top[y0:y1, x0:x1]
        here[inside] = np.fmax(here[inside], (a[2] + u * (b[2] - a[2]) + v * (c[2] - a[2]))[inside])
    return top


def _outside(surface, top):
    """How far the survey is above or below the shape. Beside a step in the shape, any height between its two sides will do,
    because the survey can be half a metre to one side."""
    known = ~np.isnan(top)
    lowest = ndimage.minimum_filter(np.where(known, top, np.inf), 3)
    highest = ndimage.maximum_filter(np.where(known, top, -np.inf), 3)
    edge = ~ndimage.binary_erosion(known, np.ones((3, 3)))
    lowest = np.where(edge, -np.inf, lowest)  # and at its edge, the ground
    return np.where(known, surface - np.clip(surface, lowest, highest), 0)


def _worst(place, wanted, out, plain, x, y):
    """The biggest piece that is wrong by more than a metre, where the person who draws it will look for it."""
    pieces, count = ndimage.label(ndimage.binary_opening(np.abs(out) > 1, np.ones((2, 2))))
    if not count:
        return ()
    sizes = ndimage.sum_labels(pieces > 0, pieces, range(1, count + 1))
    piece = pieces == int(np.argmax(sizes)) + 1
    zero = np.array(place.grid.to_grid(wanted.anchor))
    turn = np.radians(wanted.model.get("turn", 0))
    east, north = np.array([x[piece].mean(), y[piece].mean()]) - zero
    along, across = east * np.cos(turn) + north * np.sin(turn), north * np.cos(turn) - east * np.sin(turn)
    return float(along), float(across), float(piece.sum() * STEP**2), float(np.median(plain[piece]))

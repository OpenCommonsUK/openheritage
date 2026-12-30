"""What the laser survey says about one building, for whoever draws it, and water that OpenStreetMap doesn't have."""

import json
from dataclasses import dataclass

import numpy as np
from scipy import ndimage
from shapely import union_all
from shapely.geometry import MultiPoint, Point, Polygon, box

from ..scene import Scene
from ..shapes import Problem
from ..start import _survey_of, start_building
from ..tidy import text_of
from . import compare
from .measure import Heights

AROUND = 4  # metres round the building that the table shows
WIDEST = 46  # columns of the table. A larger building has a wider step
SLIDES = 3  # metres that an outline is tried in each direction
OUT = 0.75  # metres. Less than this is as good as the survey can tell
BETTER = 0.06  # how much more of a shape has to fit somewhere else before it is said to be in the wrong place
REACH = 150  # metres from the point where water is looked for
RISE = 0.4  # metres above the point that the ground can be, and still be the same water
GAP = 8  # metres of a bridge or a fallen tree that water goes on behind
SMALLEST = 25  # square metres of a pool worth drawing
ABOVE = 0.1  # metres that the water is drawn above the survey, so that the banks on the map don't show through


@dataclass
class Survey:
    x: np.ndarray  # metres in the shape's own axes
    y: np.ndarray
    heights: np.ndarray  # metres above the shape's zero. The first row is the lowest y
    slide: tuple = ()  # x and y in metres to where it fits better, and the shares that fit now and there

    def __str__(self):
        lines = ["Decimetres above the shape's zero. x goes across and y goes up, in the shape's own metres", ""]
        lines.append("     x" + "".join(f"{x:5g}" for x in self.x))
        for y, row in zip(self.y[::-1], self.heights[::-1]):
            lines.append(f"{y:6g}" + "".join(f"{height * 10:5.0f}" for height in row))
        if self.slide:
            x, y, now, there = self.slide
            lines += ["", f"✗ The shape fits better {x:+g} m along x and {y:+g} m along y: {there:.0%} of it, and {now:.0%} now."]
            lines.append("  Move it before you draw anything on it, unless a tree or a building beside it explains that")
        return "\n".join(lines)


def survey(job, name):
    """The survey over a building, in the axes of its shape."""
    building = next((b for b in job.place.buildings if b.id == name and b.model), None)
    if not building:
        raise Problem(f"There is no {name} with a shape in {job.place.slug}. Begin it with: python3 -m pipeline start")
    heights = Heights(job)
    scene = Scene(job.place)
    scene.building(building, building.shown)
    corners = scene.mesh.arrays()[0] + [*scene.origin, 0]
    if not heights.measured or not len(corners):
        raise Problem("The survey here has only the ground, or the shape is empty, so there is nothing to show")
    zero, turn = np.array(job.place.grid.to_grid(building.anchor)), np.radians(building.model.get("turn", 0))
    axes = np.array([[np.cos(turn), np.sin(turn)], [-np.sin(turn), np.cos(turn)]])  # from the grid to the shape
    flat = (corners.reshape(-1, 3)[:, :2] - zero) @ axes.T
    low, high = np.floor(flat.min(0) - AROUND), np.ceil(flat.max(0) + AROUND)
    step = max(1, int(np.ceil((high - low).max() / WIDEST)))
    x, y = np.arange(low[0], high[0] + 1, step), np.arange(low[1], high[1] + 1, step)
    across, up = np.meshgrid(x, y)
    on_grid = np.stack([across, up], -1) @ axes + zero
    _, surface = heights.around(MultiPoint(on_grid.reshape(-1, 2)).envelope)(on_grid[..., 0], on_grid[..., 1])
    return Survey(x, y, surface - building.tags["ele"], _slide(corners, heights, axes))


def _slide(corners, heights, axes):
    """Where the shape fits the survey better than it does now, if that is plainly somewhere else."""
    low = np.floor(corners.reshape(-1, 3).min(0)[:2] - 1)
    high = np.ceil(corners.reshape(-1, 3).max(0)[:2] + 1)
    top = compare.from_above(corners, low, high)
    known = ~np.isnan(top)
    if known.sum() < compare.FEW:
        return ()
    rows, columns = np.nonzero(known)
    x, y = low[0] + (columns + 0.5) * compare.STEP, low[1] + (rows + 0.5) * compare.STEP
    read = heights.around(box(*low, *high).buffer(SLIDES * 1.5))
    tries = np.arange(-SLIDES, SLIDES + 0.1, 0.5)

    def fits(east, north):
        return float((np.abs(read(x + east, y + north)[1] - top[known]) <= compare.NEAR).mean())

    now = fits(0, 0)
    there, _, east, north = max((fits(e, n), -np.hypot(e, n), e, n) for e in tries for n in tries)
    if there < now + BETTER or np.hypot(east, north) < OUT:
        return ()
    along, across = axes @ [east, north]
    return round(float(along), 1), round(float(across), 1), now, there


def water(job, name, at):
    """Begins a building file for still water that isn't on OpenStreetMap, such as a moat: the ground round a point in it that
    the survey found flat and low. `at` is a latitude and longitude. Returns the file and the square metres."""
    zero = np.array(job.grid.to_grid(at[::-1]))
    area = box(*(zero - REACH), *(zero + REACH)).intersection(box(*job.extent))
    if not area.covers(Point(zero)):
        raise Problem("That point is outside the place")
    west, south, east, north = (int(v) for v in np.round(area.bounds))
    x, y = np.meshgrid(np.arange(west, east) + 0.5, np.arange(south, north) + 0.5)
    ground, _ = Heights(job).around(area)(x, y)
    row, column = int(zero[1] - south), int(zero[0] - west)
    low = ndimage.binary_opening(ground < ground[row, column] + RISE, np.ones((2, 2)))
    pools, _ = ndimage.label(ndimage.binary_dilation(low, iterations=GAP // 2))
    if not low[row, column]:
        raise Problem("The ground there isn't flat enough to be water. Try a point nearer the middle of it")
    mine = low & (pools == pools[row, column])
    shape = union_all([box(west + c, south + r, west + c + 1, south + r + 1) for r, c in np.argwhere(mine)])
    parts = [p for p in getattr(shape, "geoms", [shape]) if p.area >= SMALLEST]
    if not parts:
        raise Problem(f"The flat ground there is less than {SMALLEST} square metres, so it isn't worth drawing")
    shape = union_all(parts).buffer(1).buffer(-0.5).simplify(0.4)
    level = round(float(np.percentile(ground[mine], 90)) + ABOVE, 2)
    path = start_building(job.place, name, at=at, ground=level)
    path.with_suffix(".scad").write_text(_as_openscad(name, shape, zero), encoding="utf-8")
    file = json.loads(path.read_text(encoding="utf-8"))
    measured = {"basis": "measured", "sources": [_survey_of(job.place)]}
    file["properties"] |= {
        "how": "Drawn where the laser survey is flat and lowest, because the water isn't on OpenStreetMap.",
        "evidence": {
            "position": measured,
            "outline": measured,
            "heights": measured,
            "details": {"basis": "guess", "note": "The colour of the water"},
        },
    }
    path.write_text(text_of(path, file), encoding="utf-8")
    return path, shape.area


def _as_openscad(name, shape, zero):
    def ring(line):
        return f"polygon([{', '.join(f'[{x - zero[0]:.1f}, {y - zero[1]:.1f}]' for x, y in line.coords[:-1])}]);"

    lines = [
        f"// {name.replace('-', ' ').capitalize()}: the water, where the laser survey is flat and lowest. Lengths are in metres,",
        "// and zero is the water's surface at the point in the building file.",
        "",
        "use <openheritage-1.scad>",
        "",
        'material("still-water") translate([0, 0, -0.3]) linear_extrude(0.3) {',
    ]
    for pool in getattr(shape, "geoms", [shape]):
        islands = [ring(line) for line in pool.interiors if Polygon(line).area > 6]
        lines += ["  difference() {", *(f"    {line}" for line in (ring(pool.exterior), *islands)), "  }"]
    return "\n".join([*lines, "}", ""])

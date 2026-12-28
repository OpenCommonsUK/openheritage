"""Turns simple shapes into triangles.

Every shape is drawn in the building's own frame: metres, x and y along the
ground, z up. `frame` says where that frame sits and which way it is turned.
Each triangle remembers its material and the feature (building, hedge, bench)
it belongs to.
"""

import mapbox_earcut as earcut
import numpy as np
from shapely.geometry import Polygon
from shapely.geometry import box as rectangle
from shapely.geometry.polygon import orient

FOOTING = 0.8  # walls start this far below the ground, so no gap shows on a slope


def arch(centre, width, sill, spring, kind="round", steps=8):
    """Outline of an opening, counter-clockwise seen from outside.

    `spring` is where the curve starts, or the top of a flat opening.
    """
    half = width / 2
    left, right = centre - half, centre + half
    if kind == "flat":
        return [(left, sill), (right, sill), (right, spring), (left, spring)]
    foot = [(left, sill), (right, sill)]
    if kind == "round":
        return foot + [(centre + half * np.cos(t), spring + half * np.sin(t)) for t in np.linspace(0, np.pi, steps + 1)]
    if kind == "segmental":
        rise = half * 0.45
        radius = (half * half + rise * rise) / (2 * rise)
        t0 = np.arcsin(half / radius)
        return foot + [
            (centre + radius * np.sin(t), spring + radius * (np.cos(t) - np.cos(t0))) for t in np.linspace(t0, -t0, steps + 1)
        ]
    if kind == "pointed":  # each side is an arc as wide as the opening
        top = np.arccos((width - half) / width)
        up = np.linspace(0, top, steps // 2 + 1)
        side = [(half - width + width * np.cos(t), width * np.sin(t)) for t in up]
        return foot + [(centre + x, spring + z) for x, z in side] + [(centre - x, spring + z) for x, z in side[-2::-1]]
    raise ValueError(f"unknown arch: {kind}")


def polygons(shape):
    """The separate polygons in a shapely result, wound counter-clockwise."""
    for part in getattr(shape, "geoms", [shape]):
        if part.geom_type == "Polygon" and not part.is_empty:
            yield orient(part)


def rings(polygon):
    return [list(polygon.exterior.coords)[:-1]] + [list(hole.coords)[:-1] for hole in polygon.interiors]


class Mesh:
    def __init__(self, origin, materials):
        self.origin = np.array([*origin, 0.0])
        self.material_index = {name: i for i, name in enumerate(materials)}
        self.points, self.uvs, self.materials, self.features = [], [], [], []
        self.ids = []
        self.blocks = None  # the blocks of a joined building, see `hidden`
        self.block = 0
        self.door = False  # the next long wall with windows gets a door
        self.frame(*origin, 0.0, 0.0)

    # Where things go

    def feature(self, name):
        self.ids.append(name)

    def frame(self, x, y, z, degrees):
        a = np.radians(degrees)
        self.offset = np.array([x, y, z]) - self.origin
        self.turn = np.array([[np.cos(a), -np.sin(a), 0], [np.sin(a), np.cos(a), 0], [0, 0, 1.0]])

    def shifted(self, offset, degrees=0.0, scale=1.0):
        """A context in which everything is moved, turned and scaled within the current frame."""
        return _Shifted(self, offset, degrees, scale)

    # Triangles

    def face(self, points, material, uv=None):
        """A flat convex polygon, counter-clockwise seen from outside."""
        p = np.asarray(points, float)
        keep = np.linalg.norm(p - np.roll(p, 1, 0), axis=1) > 1e-5
        if not keep.all():
            p = p[keep]
            uv = None if uv is None else np.asarray(uv, float)[keep]
        if len(p) < 3:
            return
        if uv is None:
            uv = flat_uv(p)
        uv = np.asarray(uv, float)
        world = p @ self.turn.T + self.offset
        for i in range(1, len(p) - 1):
            self.points += [world[0], world[i], world[i + 1]]
            self.uvs += [uv[0], uv[i], uv[i + 1]]
            self.materials.append(self.material_index[material])
            self.features.append(len(self.ids) - 1)

    def sheet(self, outlines, at, material, uv=None):
        """A flat polygon with holes, given as (u, z) outlines. `at` turns (u, z) into a point."""
        corners = np.vstack([np.asarray(o, float) for o in outlines])
        ends = np.cumsum([len(o) for o in outlines]).astype("uint32")
        for triangle in earcut.triangulate_float64(corners, ends).reshape(-1, 3):
            t = corners[triangle]
            area = np.linalg.det([t[1] - t[0], t[2] - t[0]])
            if abs(area) < 1e-7:
                continue
            if area < 0:
                t = t[::-1]
            self.face([at(*c) for c in t], material, [uv(*c) if uv else tuple(c) for c in t])

    def lid(self, outline, z, material):
        corners = np.array(outline, float)
        for triangle in earcut.triangulate_float64(corners, np.array([len(corners)], "uint32")).reshape(-1, 3):
            t = corners[triangle]
            if np.linalg.det([t[1] - t[0], t[2] - t[0]]) < 0:
                t = t[::-1]
            self.face([(*c, z) for c in t], material)

    # Walls

    def panel(self, a, b, outline, material, openings=(), stand_off=0.0):
        """A wall from a to b, its outside on the right, with real openings cut through it."""
        a, b = np.asarray(a, float), np.asarray(b, float)
        length = np.hypot(*(b - a))
        along = (b - a) / length
        out = np.array([along[1], -along[0]])

        def at(u, z, proud=0.0):
            return (*(a + along * u + out * (proud + stand_off)), z)

        if len(outline) == 2:
            z0, z1 = outline
            outline = [(0, z0), (length, z0), (length, z1), (0, z1)]
        self.sheet([outline] + [o["outline"][::-1] for o in openings], at, material)
        for o in openings:
            self._opening(o, at, material)
        return at

    def _opening(self, o, at, material):
        edge = np.asarray(o["outline"], float)
        depth = o.get("depth", 0.12)
        for p, q in zip(edge, np.roll(edge, -1, 0)):
            if np.hypot(*(q - p)) >= 1e-4:
                self.face([at(*p), at(*q), at(*q, -depth), at(*p, -depth)], o.get("reveal", material))
        low, high = edge.min(0), edge.max(0)
        if o.get("back"):  # the picture is stretched once over the whole opening
            self.sheet(
                [edge], lambda u, z: at(u, z, -depth), o["back"], lambda u, z: tuple((np.array([u, z]) - low) / (high - low))
            )
        if o.get("ring"):
            self._ring(edge, low, high, at, **o["ring"])
        if o.get("sill"):
            self._sill(low, high, depth, at, **o["sill"])

    def _ring(self, edge, low, high, at, width, material, proud, above=None):
        """The raised surround of an opening, down to the height `above`."""
        foot = low[1] if above is None else above
        clip = rectangle(low[0] - width - 1, foot, high[0] + width + 1, high[1] + width + 1)
        hole = Polygon(edge)
        surround = hole.buffer(width, join_style=2, mitre_limit=2.5).intersection(clip).difference(hole.buffer(1e-6))
        for part in polygons(surround):
            outlines = rings(part)
            self.sheet(outlines, lambda u, z: at(u, z, proud), material)
            for outline in outlines:
                for p, q in zip(outline, outline[1:] + outline[:1]):
                    self.face([at(*p), at(*q), at(*q, proud), at(*p, proud)], material)

    def _sill(self, low, high, depth, at, material, proud):
        u0, u1, z1 = low[0] - 0.09, high[0] + 0.09, low[1]
        z0 = z1 - 0.12
        self.face([at(u0, z0, proud), at(u1, z0, proud), at(u1, z1, proud), at(u0, z1, proud)], material)
        self.face([at(u0, z1, proud), at(u1, z1, proud), at(u1, z1, -depth), at(u0, z1, -depth)], material)
        self.face([at(u0, z0), at(u1, z0), at(u1, z0, proud), at(u0, z0, proud)], material)
        self.face([at(u0, z0), at(u0, z0, proud), at(u0, z1, proud), at(u0, z1)], material)
        self.face([at(u1, z0, proud), at(u1, z0), at(u1, z1), at(u1, z1, proud)], material)

    def wall(self, a, b, z0, z1, material, windows=None, bay=3.2, storey=2.95):
        """A plain wall, or one with rows of windows. Parts hidden behind a joined block are left out."""
        a, b = np.asarray(a, float), np.asarray(b, float)
        length = np.hypot(*(b - a))
        if length < 0.05 or z1 - z0 < 0.02:
            return
        covered = self.hidden(a, b)
        if not covered:
            self._wall(a, b, z0, z1, material, windows, bay, storey)
            return
        cuts = sorted({0.0, length, *(u for h in covered for u in h[:2])})
        pieces = []
        for u0, u1 in zip(cuts, cuts[1:]):
            if u1 - u0 < 0.02:
                continue
            middle = (u0 + u1) / 2
            foot = max([z0] + [top for start, end, top in covered if start <= middle <= end])
            if pieces and abs(pieces[-1][2] - foot) < 0.05:
                pieces[-1][1] = u1
            else:
                pieces.append([u0, u1, foot])
        along = (b - a) / length
        for u0, u1, foot in pieces:
            if z1 - foot > 0.05:
                whole = foot <= z0
                start = foot if whole else foot - 0.05
                self._wall(a + along * u0, a + along * u1, start, z1, material, windows if whole else None, bay, storey)

    def _wall(self, a, b, z0, z1, material, windows, bay, storey):
        length = np.hypot(*(b - a))
        ground = z0 + FOOTING
        if not windows or length <= 1.9 or z1 - ground <= 1.9:
            uv = [(0, z0), (length, z0), (length, z1), (0, z1)]
            self.face([(*a, z0), (*b, z0), (*b, z1), (*a, z1)], material, uv)
            return
        openings = self._windows(length, ground, z1, material, windows, bay, storey)
        at = self.panel(a, b, (z0, z1), material, openings)
        for o in openings:
            if "head" in o:
                (u0, _), (u1, top) = np.min(o["outline"], 0), np.max(o["outline"], 0)
                head = [at(u0 - 0.03, top, 0.012), at(u1 + 0.03, top, 0.012)]
                head += [at(u1 + 0.14, top + 0.27, 0.012), at(u0 - 0.14, top + 0.27, 0.012)]
                self.face(head, o["head"], [(0, 0), (1, 0), (1, 1), (0, 1)])

    def _windows(self, length, ground, top, material, style, bay, storey):
        """Evenly spaced windows. `brick` and `stone` name the lintel; `framed` has a stone surround."""
        columns = max(1, round(length / bay))
        rows = max(1, round((top - ground) / storey))
        across, up = length / columns, (top - ground) / rows
        framed = style == "framed"
        width = min(1.25 if framed else 1.02, across * 0.40)
        door = -1
        if self.door and columns >= 2 and length > 5:
            door, self.door = columns // 2, False
        openings = []
        for row in range(rows):
            share = 0.56 if row == 0 or rows == 1 else 0.46 if row == rows - 1 else 0.54
            height = min(2.3 if framed else 1.62, up * share)
            sill = ground + row * up + (up - height) * (0.46 if row == 0 else 0.42)
            for column in range(columns):
                centre = (column + 0.5) * across
                if row == 0 and column == door:
                    openings.append(
                        {
                            "outline": arch(centre, 1.0, ground + 0.12, ground + 2.15, "flat"),
                            "depth": 0.16,
                            "back": "door",
                            "ring": {"width": 0.09, "material": "cream-paint", "proud": 0.03},
                        }
                    )
                    continue
                window = {
                    "outline": arch(centre, width, sill, sill + height, "flat"),
                    "depth": 0.11,
                    "back": "sash-window",
                    "reveal": "brick" if style == "brick" else material,
                    "sill": {"material": "ashlar", "proud": 0.07},
                }
                if framed:
                    window["ring"] = {"width": 0.14, "material": "ashlar", "proud": 0.05}
                else:
                    window["head"] = "brick-lintel" if style == "brick" else "ashlar"
                openings.append(window)
        return openings

    def hidden(self, a, b):
        """Stretches of the wall a-b that a joined block covers: (from, to, up to this height)."""
        if not self.blocks:
            return []
        length = np.hypot(*(np.asarray(b) - np.asarray(a)))
        a, b = (self._in_building(p) for p in (a, b))
        near = 0.07
        found = []
        for i, (x0, y0, x1, y1, top) in enumerate(self.blocks):
            if i == self.block:
                continue
            t0, t1, inside, on_edge = 0.0, 1.0, True, False
            for axis, (low, high) in enumerate(((x0 - near, x1 + near), (y0 - near, y1 + near))):
                step = b[axis] - a[axis]
                if abs(step) < 0.02:
                    inside = inside and low <= a[axis] <= high
                    on_edge = on_edge or min(a[axis] - low, high - a[axis]) < 2 * near
                else:
                    enter, leave = sorted(((low - a[axis]) / step, (high - a[axis]) / step))
                    t0, t1 = max(t0, enter), min(t1, leave)
            # where two blocks share a wall line, only the first one draws it
            if inside and (t1 - t0) * length > 0.3 and (not on_edge or i < self.block):
                u0, u1 = t0 * length, t1 * length
                found.append((0.0 if u0 < 0.15 else u0, length if u1 > length - 0.15 else u1, top))
        return found

    def _in_building(self, p):
        world = self.turn @ np.array([*p, 0.0]) + self.offset
        turn, offset = self.building
        return (np.linalg.inv(turn) @ (world - offset))[:2]

    def gable_end(self, a, b, outline, material):
        """The part of an end wall under the roof slope, as (u, z) corners from a to b."""
        a, b = np.asarray(a, float), np.asarray(b, float)
        along = (b - a) / np.hypot(*(b - a))
        shape = Polygon(outline).buffer(0)
        for u0, u1, top in self.hidden(a, b):
            shape = shape.difference(rectangle(u0, -99, u1, top))
        for part in polygons(shape):
            if part.area >= 0.01:
                self.sheet(rings(part), lambda u, z: (*(a + along * u), z), material)

    # Blocks and roofs

    def prism(self, outline, z0, z1, material, top="lead", windows=None, bay=3.2, storey=2.95):
        """An outline pulled up from z0 to z1. `top` is None for an open one."""
        outline = [tuple(p) for p in outline]
        if not Polygon(outline).exterior.is_ccw:
            outline = outline[::-1]
        for a, b in zip(outline, outline[1:] + outline[:1]):
            self.wall(a, b, z0, z1, material, windows, bay, storey)
        if top:
            self.lid(outline, z1, top)

    def box(self, x0, y0, x1, y1, z0, z1, material, top=None, windows=None, bay=3.2, storey=2.95):
        self.prism([(x0, y0), (x1, y0), (x1, y1), (x0, y1)], z0, z1, material, top or material, windows, bay, storey)

    def house(
        self, x0, y0, x1, y1, z0, eaves, ridge, walls, roof, windows=None, along="x", overhang=0.3, hip=0.0, bay=3.2, storey=2.95
    ):
        """Four walls under a gabled roof. `hip` pulls the ridge in by that much at each end."""
        if along == "y":
            with self.shifted((0, 0, 0), 90):
                self.house(y0, -x1, y1, -x0, z0, eaves, ridge, walls, roof, windows, "x", overhang, hip, bay, storey)
            return
        for a, b in (((x0, y0), (x1, y0)), ((x1, y1), (x0, y1)), ((x1, y0), (x1, y1)), ((x0, y1), (x0, y0))):
            self.wall(a, b, z0, eaves, walls, windows, bay, storey)
        middle, half = (y0 + y1) / 2, (y1 - y0) / 2
        slope = (ridge - eaves) / max(half, 0.1)
        beyond = overhang if hip else 0.12
        left, right = x0 - beyond, x1 + beyond
        front, back = y0 - overhang, y1 + overhang
        edge = eaves - overhang * slope
        pull = min(hip, (x1 - x0) / 2 - 0.01) + overhang if hip else 0
        start, end = left + pull, right - pull
        self.face([(left, front, edge), (right, front, edge), (end, middle, ridge), (start, middle, ridge)], roof)
        self.face([(right, back, edge), (left, back, edge), (start, middle, ridge), (end, middle, ridge)], roof)
        if hip:
            self.face([(right, front, edge), (right, back, edge), (end, middle, ridge)], roof)
            self.face([(left, back, edge), (left, front, edge), (start, middle, ridge)], roof)
        else:
            triangle = [(0, eaves), (y1 - y0, eaves), (half, ridge)]
            self.gable_end((x1, y0), (x1, y1), triangle, walls)
            self.gable_end((x0, y1), (x0, y0), triangle, walls)
        pitched = ridge - eaves > 0.5
        capping = {"slate": "lead", "clay-tile": "clay-tile"}.get(roof)
        if capping and pitched and right - left > 2.5:
            low, high = ridge - 0.13 * slope + 0.02, ridge + 0.07
            self.face(
                [(start, middle - 0.13, low), (end, middle - 0.13, low), (end, middle, high), (start, middle, high)], capping
            )
            self.face(
                [(start, middle, high), (end, middle, high), (end, middle + 0.13, low), (start, middle + 0.13, low)], capping
            )
            if hip and pull - overhang > 0.5:
                for x, y, top in ((left, front, start), (left, back, start), (right, front, end), (right, back, end)):
                    self._strip((x, y, edge + 0.03), (top, middle, ridge + 0.06), 0.11, capping)
        if overhang > 0.12:
            soffit = edge - 0.1
            self.face([(left, y0, soffit), (right, y0, soffit), (right, front, soffit), (left, front, soffit)], "cream-paint")
            self.face([(left, back, soffit), (right, back, soffit), (right, y1, soffit), (left, y1, soffit)], "cream-paint")
            if capping and pitched:
                self._gutter(left, right, front, -1, edge)
                self._gutter(left, right, back, 1, edge)
        board = "cream-paint" if roof != "lead" else walls
        low = edge - 0.16
        self.face([(left, front, low), (right, front, low), (right, front, edge), (left, front, edge)], board)
        self.face([(right, back, low), (left, back, low), (left, back, edge), (right, back, edge)], board)

    def _strip(self, p, q, half, material):
        """A flat strip along the line p-q, facing up."""
        p, q = np.array(p), np.array(q)
        side = np.array([-(q - p)[1], (q - p)[0], 0])
        side *= half / np.linalg.norm(side)
        corners = [p - side, q - side, q + side, p + side]
        up = np.cross(corners[1] - corners[0], corners[3] - corners[0])[2]
        self.face(corners if up > 0 else corners[::-1], material)

    def _gutter(self, left, right, y, side, z):
        outer, inner = y + side * 0.11, y
        low, high = z - 0.10, z + 0.01
        front = [(left, outer, low), (right, outer, low), (right, outer, high), (left, outer, high)]
        self.face(front if side < 0 else front[::-1], "iron")
        near, far = min(outer, inner), max(outer, inner)
        self.face([(left, near, high), (right, near, high), (right, far, high), (left, far, high)], "shadow")

    def shed(self, x0, y0, x1, y1, z0, start, end, walls, roof, windows=None, along="x"):
        """Four walls under one slope, from height `start` to height `end` along x or y."""

        def height(x, y):
            return start + (end - start) * ((x - x0) / (x1 - x0) if along == "x" else (y - y0) / (y1 - y0))

        low, high = min(start, end), max(start, end)
        corners = [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]
        for a, b in zip(corners, corners[1:] + corners[:1]):
            za, zb = height(*a), height(*b)
            if min(za, zb) > high - 0.01:
                self.wall(a, b, z0, high, walls, windows)
                continue
            self.wall(a, b, z0, low, walls, windows)
            if max(za, zb) > low + 0.05:
                length = np.hypot(b[0] - a[0], b[1] - a[1])
                self.gable_end(a, b, [(0, low), (length, low), (length, zb), (0, za)], walls)
        self.face([(x, y, height(x, y) + 0.05) for x, y in corners], roof)

    # Round things

    def cone(self, x, y, r0, r1, z0, z1, sides, material, turn=0.0, cap=None):
        """A cylinder, cone or cut-off cone. `turn` is in radians."""
        angles = turn + np.arange(sides + 1) * 2 * np.pi / sides
        c, s = np.cos(angles), np.sin(angles)
        for i in range(sides):
            corners = [(x + r0 * c[i], y + r0 * s[i], z0), (x + r0 * c[i + 1], y + r0 * s[i + 1], z0)]
            if r1 < 1e-3:
                corners.append((x + r1 * c[i + 1], y + r1 * s[i + 1], z1))
            else:
                corners += [(x + r1 * c[i + 1], y + r1 * s[i + 1], z1), (x + r1 * c[i], y + r1 * s[i], z1)]
            self.face(corners, material)
        if cap:
            self.face([(x + r1 * c[i], y + r1 * s[i], z1) for i in range(sides)], cap)

    def turned(self, x, y, z, profile, sides, material, turn=0.0, cap=None):
        """A shape turned on a lathe: (radius, height) pairs from the bottom up."""
        steps = list(zip(profile, profile[1:]))
        for i, ((r0, z0), (r1, z1)) in enumerate(steps):
            self.cone(x, y, r0, r1, z + z0, z + z1, sides, material, turn, cap if i == len(steps) - 1 else None)

    def dome(self, x, y, radius, z, height, sides, material, rings=5):
        for i in range(rings):
            a, b = i / rings * np.pi / 2, (i + 1) / rings * np.pi / 2
            top = radius * np.cos(b) if i < rings - 1 else 0
            self.cone(x, y, radius * np.cos(a), top, z + height * np.sin(a), z + height * np.sin(b), sides, material)

    # Details that buildings share

    def bar(self, p, q, half, material):
        """A square bar between two points, such as a glazing bar."""
        p, q = np.array(p, float), np.array(q, float)
        d = (q - p) / np.linalg.norm(q - p)
        a = np.cross(d, [0, 0, 1.0] if abs(d[2]) < 0.95 else [1.0, 0, 0])
        a /= np.linalg.norm(a)
        b = np.cross(a, d)
        square = [a * half * u + b * half * v for u, v in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
        for m, n in zip(square, square[1:] + square[:1]):
            self.face([p + n, p + m, q + m, q + n], material)

    def band(self, a, b, z0, z1, proud, material):
        """A string course or plinth along a wall, with a sloping top."""
        a, b = np.asarray(a, float), np.asarray(b, float)
        d = (b - a) / np.hypot(*(b - a))
        out = np.array([d[1], -d[0]]) * proud
        slope = z1 + proud * 0.6
        self.face([(*(a + out), z0), (*(b + out), z0), (*(b + out), z1), (*(a + out), z1)], material)
        self.face([(*(a + out), z1), (*(b + out), z1), (*b, slope), (*a, slope)], material)
        self.face([(*a, z0), (*b, z0), (*(b + out), z0), (*(a + out), z0)], material)

    def buttress(self, x, y, degrees, height, half, depth, material):
        """A stepped buttress against a wall, standing out towards `degrees` (0 is +x, 90 is +y)."""
        with self.shifted((x, y, 0), degrees):
            w, mid, top = half, height * 0.52, height * 0.86
            for z0, z1, out in ((-1, 1.2, depth + 0.18), (1.2, mid, depth), (mid, top, depth * 0.66)):
                self.box(0, -w, out, w, z0, z1, material)
            for z, out, back in ((mid, depth, depth * 0.66), (top, depth * 0.66, 0.05)):
                peak = z + (out - back) * 1.3
                self.face([(out, -w, z), (out, w, z), (back, w, peak), (back, -w, peak)], material)
                self.face([(out, w, z), (back, w, z), (back, w, peak)], material)
                self.face([(back, -w, z), (out, -w, z), (back, -w, peak)], material)

    def pinnacle(self, x, y, z, half, height, material):
        """A square shaft with a small spire and crockets."""
        w, h = half, height
        self.box(x - w, y - w, x + w, y + w, z, z + h * 0.42, material)
        self.cone(x, y, w * 1.5, w * 1.5, z + h * 0.42, z + h * 0.46, 4, material, np.pi / 4, cap=material)
        self.cone(x, y, w * 1.25, 0, z + h * 0.46, z + h, 4, material, np.pi / 4)
        self.cone(x, y, w * 0.35, w * 0.35, z + h * 0.9, z + h * 0.95, 6, material, cap=material)
        for t in (0.55, 0.68, 0.81):
            q = w * 1.25 * (1 - (t - 0.46) / 0.54) * 0.75
            for sx in (-1, 1):
                for sy in (-1, 1):
                    cx, cy = x + sx * q, y + sy * q
                    self.box(cx - 0.05, cy - 0.05, cx + 0.05, cy + 0.05, z + h * t, z + h * t + 0.12, material)

    def moulding(self, a, b, centre, spring, inner, outer, proud, material, steps=24):
        """A raised half-ring round an arch in the wall a-b. inner and outer are (half width, rise)."""
        a, b = np.asarray(a, float), np.asarray(b, float)
        d = (b - a) / np.hypot(*(b - a))
        out = np.array([d[1], -d[0]])

        def at(size, t, stand):
            return (*(a + d * (centre + size[0] * np.cos(t)) + out * stand), spring + size[1] * np.sin(t))

        for t0, t1 in zip(np.linspace(0, np.pi, steps + 1), np.linspace(0, np.pi, steps + 1)[1:]):
            self.face([at(inner, t0, proud), at(outer, t0, proud), at(outer, t1, proud), at(inner, t1, proud)], material)
            self.face([at(outer, t0, proud), at(outer, t0, 0), at(outer, t1, 0), at(outer, t1, proud)], material)

    def chimney(self, x, y, z0, z1, half_x=0.45, half_y=0.35, material="brick", pots=2):
        w, d = half_x, half_y
        self.box(x - w, y - d, x + w, y + d, z0, z1 - 0.22, material)
        self.box(x - w - 0.07, y - d - 0.07, x + w + 0.07, y + d + 0.07, z1 - 0.22, z1 - 0.08, material, "ashlar")
        self.box(x - w, y - d, x + w, y + d, z1 - 0.08, z1, material, "shadow")
        for i in range(pots):
            px = x + (i - (pots - 1) / 2) * (2 * w / max(pots, 1.6)) * 0.8
            self.cone(px, y, 0.14, 0.115, z1 - 0.02, z1 + 0.42, 7, "clay-pot", cap="shadow")
            self.cone(px, y, 0.15, 0.15, z1 + 0.34, z1 + 0.42, 7, "clay-pot")

    # Runs along the ground: each piece is (x0, y0, x1, y1, ground, height)

    def hedge(self, pieces, material="hedge"):
        """A clipped hedge with rounded shoulders."""
        for i, (x0, y0, x1, y1, ground, height) in enumerate(pieces):
            a, b = np.array([x0, y0]), np.array([x1, y1])
            d = (b - a) / np.hypot(*(b - a))
            side = np.array([-d[1], d[0]])
            w, h = 0.45 + 0.12 * height, height
            section = [(-w, -0.4), (-w, h * 0.80), (-w * 0.55, h), (w * 0.55, h), (w, h * 0.80), (w, -0.4)]
            for (o0, h0), (o1, h1) in zip(section, section[1:]):
                low, high = ground + h0, ground + h1
                self.face(
                    [(*(a + side * o0), low), (*(b + side * o0), low), (*(b + side * o1), high), (*(a + side * o1), high)],
                    material,
                )
            before = i and pieces[i - 1][2:4] == [x0, y0]
            after = i + 1 < len(pieces) and pieces[i + 1][:2] == [x1, y1]
            if not before:
                self.face([(*(a + side * o), ground + z) for o, z in section[::-1]], material)
            if not after:
                self.face([(*(b + side * o), ground + z) for o, z in section], material)

    def boundary(self, pieces, thickness, material, coping=None, coping_height=0.09, footing=0.6):
        """A free-standing wall, with a coping of its own height or just a different top."""
        for x0, y0, x1, y1, ground, height in pieces:
            a, b = np.array([x0, y0]), np.array([x1, y1])
            side = np.array([-(b - a)[1], (b - a)[0]]) / np.hypot(*(b - a)) * thickness / 2
            outline = [tuple(a - side), tuple(b - side), tuple(b + side), tuple(a + side)]
            top = ground + height
            if coping and coping_height:
                self.prism(outline, ground - footing, top, material, None)
                self.prism(outline, top, top + coping_height, coping, coping)
            else:
                self.prism(outline, ground - footing, top, material, coping or material)

    def arrays(self):
        """Corner points, texture positions, and the material and feature of each triangle."""
        return (
            np.array(self.points, "f8").reshape(-1, 3, 3),
            np.array(self.uvs, "f8").reshape(-1, 3, 2),
            np.array(self.materials, "u1"),
            np.array(self.features, "u2"),
        )


def flat_uv(p):
    """Texture positions in metres on the plane of a face, level with the ground."""
    n = np.cross(p, np.roll(p, -1, 0)).sum(0)
    size = np.linalg.norm(n)
    n = n / size if size else np.array([0, 0, 1.0])
    if abs(n[2]) > 0.95:
        return p[:, :2]
    across = np.array([-n[1], n[0], 0])
    across /= np.linalg.norm(across)
    return np.c_[p @ across, p @ np.cross(n, across)]


class _Shifted:
    def __init__(self, mesh, offset, degrees, scale):
        self.mesh, self.offset, self.scale = mesh, np.asarray(offset, float), scale
        a = np.radians(degrees)
        self.turn = np.array([[np.cos(a), -np.sin(a), 0], [np.sin(a), np.cos(a), 0], [0, 0, 1.0]])

    def __enter__(self):
        mesh = self.mesh
        self.before = mesh.turn, mesh.offset
        mesh.offset = mesh.turn @ self.offset + mesh.offset
        mesh.turn = mesh.turn @ self.turn * self.scale

    def __exit__(self, *_):
        self.mesh.turn, self.mesh.offset = self.before

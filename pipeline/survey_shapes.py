"""Turns surveyed features, tagged the OpenStreetMap way, into the simple shapes that shapes.py draws."""

import numpy as np

from .geo import compass
from .mesh import FOOTING

# OpenStreetMap's words for materials, and ours
WALLS = {
    "brick": "brick",
    "stone": "stone",
    "granite": "granite",
    "plaster": "render",
    "wood": "timber",
    "metal": "cladding",
    "concrete": "concrete",
    "glass": "glass-wall",
    "brown_brick": "brown-brick",
    "yellow_brick": "yellow-brick",
}
ROOFS = {"slate": "slate", "roof_tiles": "clay-tile", "metal": "cladding", "lead": "lead", "thatch": "thatch", "glass": "glass"}
BARRIERS = {"brick": "brick", "stone": "ashlar", "granite": "granite", "ragstone": "buff-ragstone"}
WEIR = "weathered-stone"
USUAL = {"stone": "stone", "brick": "brick", "tiles": "clay-tile"}  # what a place can have its own kind of, and ours

FURNITURE = {
    ("amenity", "bench"): "bench",
    ("amenity", "post_box"): "post-box",
    ("leisure", "picnic_table"): "picnic-table",
    ("information", "board"): "notice-board",
    ("information", "guidepost"): "guidepost",
    ("barrier", "gate"): "field-gate",
}


# Buildings


def building(features, grid):
    """Where a surveyed building stands (x, y, degrees) and its parts in that frame."""
    corners = [grid.to_grid(f["geometry"]["coordinates"][0]) for f in features if f["geometry"]["type"] == "Polygon"]
    sides = np.array([(*ring[0], *step) for ring in corners for step in (ring[1] - ring[0], ring[2] - ring[1])])
    length = np.hypot(sides[:, 2], sides[:, 3])
    longest = int(length.argmax())
    angle = np.arctan2(sides[longest, 3], sides[longest, 2])
    if longest % 2:  # the second side of an outline runs along y
        angle -= np.pi / 2
    x, y = corners[0][0]
    into = np.array([[np.cos(angle), np.sin(angle)], [-np.sin(angle), np.cos(angle)]])

    def local(points):
        return np.round((np.asarray(points) - (x, y)) @ into.T, 3)

    parts = []
    for feature in features:
        tags = feature["properties"]
        if tags["building:part"] == "chimney":
            at = local(grid.to_grid(feature["geometry"]["coordinates"]))
            z = [tags["ele"] + tags["min_height"], tags["ele"] + tags["height"]]
            parts.append({"shape": "chimney", "at": at.tolist(), "z": z})
        else:
            parts.append(_block(local(grid.to_grid(feature["geometry"]["coordinates"][0])), tags, np.degrees(angle)))
    return x, y, np.degrees(angle), parts


def _block(ring, tags, turn):
    (x0, y0), (x1, y1) = low, high = ring.min(0), ring.max(0)
    ground, top = tags["ele"], tags["ele"] + tags["height"]
    eaves = top - tags.get("roof:height", 0)
    wall, roof = WALLS[tags["building:material"]], ROOFS[tags["roof:material"]]
    windows = {}
    if tags.get("windows") == "yes" and wall != "glass-wall":
        windows = {"windows": "brick" if "brick" in wall else "stone" if wall == "stone" else "framed"}
    frame = {"from": low.tolist(), "to": high.tolist(), "z": [ground - FOOTING, eaves, top], "walls": wall, "roof": roof}
    shape = tags["roof:shape"]
    if shape == "flat":
        if not is_rectangle(ring):
            return {
                "shape": "prism",
                "outline": ring[:-1].tolist(),
                "z": [ground - FOOTING, top],
                "material": wall,
                "top": roof,
                **windows,
            }
        return {"shape": "box", "from": [x0, y0, ground - FOOTING], "to": [x1, y1, top], "material": wall, "top": roof, **windows}
    wide = x1 - x0 >= y1 - y0
    if shape == "skillion":
        down = np.radians(compass(tags["roof:direction"]) - turn)  # the way the roof falls, in the building's frame
        along = "x" if abs(np.cos(down)) > abs(np.sin(down)) else "y"
        falls_up_axis = (np.cos(down) if along == "x" else np.sin(down)) > 0
        frame["z"][1:] = [top, eaves] if falls_up_axis else [eaves, top]
        return {"shape": "shed", **frame, "slope": along, **windows}
    ridge = "x" if wide != (tags.get("roof:orientation") == "across") else "y"
    hip = {"hip": min(x1 - x0, y1 - y0) / 2} if shape == "hipped" else {}
    return {"shape": "house", **frame, "ridge": ridge, **hip, **windows}


def largest(parts):
    """The area of the largest block that isn't a chimney, and how far apart its nearest walls are."""
    sizes = [(0, 0)]
    for part in parts:
        if part["shape"] != "chimney":
            corners = np.array(part["outline"] if "outline" in part else [part["from"][:2], part["to"][:2]])
            long, wide = np.ptp(corners, axis=0)
            sizes.append((long * wide, min(long, wide)))
    return max(sizes)


def is_rectangle(ring, tolerance=0.05):
    """Whether an outline in the building's frame is a rectangle square to that frame."""
    low, high = ring.min(0), ring.max(0)
    return len(ring) == 5 and bool((np.minimum(abs(ring - low), abs(ring - high)) < tolerance).all())


# Hedges, walls and weirs


def barrier(feature, origin, grid):
    """A hedge or wall as one shape, in metres from the place's origin."""
    tags = feature["properties"]
    points = np.round(grid.to_grid(feature["geometry"]["coordinates"]) - origin, 3).tolist()
    pieces = len(points) - 1
    ground = tags["ele"] if isinstance(tags["ele"], list) else [tags["ele"]] * pieces
    heights = tags.get("heights") or [tags["height"]] * pieces
    runs = [[*a, *b, g, h] for a, b, g, h in zip(points, points[1:], ground, heights)]
    if tags.get("barrier") == "hedge":
        return {"shape": "hedge", "pieces": runs}
    weir = tags.get("waterway") == "weir"
    shape = {
        "shape": "boundary",
        "pieces": runs,
        "thickness": tags["width"],
        "material": WEIR if weir else BARRIERS[tags["material"]],
        "footing": 0 if weir or tags["barrier"] == "retaining_wall" else FOOTING,
    }
    if "coping" in tags:
        shape.update(coping="ashlar", coping_height=0.09 if tags["coping"] == "raised" else 0)
    return shape


# Benches, gates and signs


def furniture_part(tags):
    """The shared part for a bench, gate or sign, going by its tags."""
    return next((part for (key, value), part in FURNITURE.items() if tags.get(key) == value), None)

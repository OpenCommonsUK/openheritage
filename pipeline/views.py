"""Takes pictures of one building on the map from each of its sides, on one sheet.

`beside` stands where the photographers stood, but many photographs give a position that is a hundred metres out. These
pictures need no photograph, so they can be held against any.
"""

import math
from concurrent.futures import ThreadPoolExecutor

import numpy as np

from .build import BUILD, build
from .camera import cut, pictures
from .place import PLACES, Place
from .scene import Scene
from .shapes import Problem

VIEWS = BUILD / "views"
SIDES = {"front": (0, -1), "right": (1, 0), "back": (0, 1), "left": (-1, 0)}  # as in the shape file, where the front is at low y
ANGLE = 45  # degrees that a picture shows from bottom to top
SIZE = 1000, 560  # pixels of each picture
WINDOW = 1000, 760
ROOM = 1.25  # how much more than the building a picture shows
UP = 3  # metres from the ground to the camera
WAIT = 900  # seconds. The first can take minutes for a place with a great many trees
BROWSERS = 2  # each draws on a core of its own


def views(slug, name):
    """Write the sheet: the map as it opens, and the building from its four sides. Returns the file and what is on it."""
    from PIL import Image

    place = Place(PLACES / slug)
    building = next((b for b in place.buildings if b.id == name and b.model), None)
    if not building:
        raise Problem(f"There is no {name} with a shape in {slug}. Its README.md lists the names")
    if not (BUILD / slug / "landscape" / "ground.png").exists():
        raise Problem(f"Make the ground of {slug} first, with: python3 -m pipeline landscape {slug} --no-photos")
    shots = [("the map as it opens", {}), *_from_each_side(place, building)]
    build(slug)

    def some(part):
        return list(pictures(slug, [shot for _, shot in part], window=WINDOW, wait=WAIT, built=True))

    with ThreadPoolExecutor(BROWSERS) as browsers:
        taken = [picture for part in browsers.map(some, (shots[:3], shots[3:])) for picture in part]
    wide, high = SIZE
    page = Image.new("RGB", (wide * 2 + 10, high * 3 + 20), "white")
    for number, picture in enumerate(taken):
        at = (number % 2) * (wide + 10), number // 2 * (high + 10)
        page.paste(cut(picture, wide, high).resize(SIZE, Image.Resampling.LANCZOS), at)
    file = VIEWS / slug / f"{name}.jpg"
    file.parent.mkdir(parents=True, exist_ok=True)
    page.save(file, quality=88)
    return file, [words for words, _ in shots]


def _from_each_side(place, building):
    scene = Scene(place)
    scene.building(building, building.shown)
    corners = scene.mesh.arrays()[0].reshape(-1, 3) + [*scene.origin, 0]
    if not len(corners):
        raise Problem(f"{building.id} has an empty shape, so there is nothing to look at")
    turn, ground = np.radians(building.model.get("turn", 0)), building.tags["ele"]
    axes = np.array([[np.cos(turn), np.sin(turn)], [-np.sin(turn), np.cos(turn)]])
    flat = corners[:, :2] @ axes.T
    low, high = flat.min(0), flat.max(0)
    middle, half, tall = (low + high) / 2, (high - low) / 2, max(corners[:, 2].max() - ground, 1)
    slope = math.tan(math.radians(ANGLE / 2))
    for name, side in SIDES.items():
        side = np.array(side)
        across, deep = half @ np.abs(side[::-1]), half @ np.abs(side)
        away = deep + ROOM * max(tall / 2 / slope, across / slope * SIZE[1] / SIZE[0])
        eye = (middle + side * away) @ axes
        at = [*place.grid.to_lonlat(middle @ axes), ground + tall / 2]
        shot = {"eye": list(place.grid.to_lonlat(eye)), "at": at, "ground": ground, "up": UP, "angle": ANGLE}
        yield f"the {name}, from {away:.0f} m", shot

"""Works out where a photographer stood, from points in a photograph that are known on the building.

A photograph's own position is often 10 metres out. A camera that is moved by eye until the picture looks right hides
mistakes in the model. This finds the one place from which every point falls where the photograph has it, or nearly, and says
how far off each is. One point that is far off when the rest fit is a mistake, in the model or in reading the photograph.
"""

import csv
import math

import numpy as np

from .beside import HIGH
from .build import BUILD
from .camera import WINDOW, cut, pictures
from .place import PLACES, Place
from .shapes import Problem

STOOD = BUILD / "stood"
FEWEST = 6
EYE = 1.6  # metres above the ground at the building
COLUMNS = ["x", "y", "z", "across", "down"]
NEAR = 0.05  # metres. Nothing nearer than this to the camera can be in the picture
FAR_OFF = 0.02  # of the longer side of the photograph


def stood(slug, name, photo, path):
    """Where the photographer stood, how far off each point is, and the `shot` that shows the map from there."""
    place = Place(PLACES / slug)
    building = next((each for each in place.buildings if each.id == name), None)
    if not building or not building.model:
        raise Problem(f"{slug} has no building called {name} that is drawn")
    wide, tall = _photograph(slug, photo).size
    points, seen = _read(path)
    camera = find(points, seen, (wide, tall))
    turn = math.radians(building.model.get("turn", 0))
    east, north = place.grid.to_grid(building.anchor)

    def on_map(x, y):
        return place.grid.to_lonlat((east + x * math.cos(turn) - y * math.sin(turn), north + x * math.sin(turn) + y * math.cos(turn)))

    x, y, z, heading, tilt, long, _ = camera
    ahead = 20 * np.array([math.cos(heading) * math.cos(tilt), math.sin(heading) * math.cos(tilt), math.sin(tilt)])
    ground = building.tags["ele"]
    half = tall / 2 / long  # half of the photograph's height, a metre away
    half *= max(1, (WINDOW[1] / WINDOW[0]) * (wide / tall))  # and of the window's, as in `beside`
    eye = [float(each) for each in on_map(x, y)]
    shot = {
        "eye": eye,
        "high": float(ground + z),
        "ground": ground,
        "at": [*(float(each) for each in on_map(x + ahead[0], y + ahead[1])), float(ground + z + ahead[2])],
        "angle": math.degrees(2 * math.atan(half)),
    }
    misses = np.hypot(*(project(camera, points, (wide, tall)) - seen).T)
    bearing = (90 - math.degrees(heading + turn)) % 360
    return {
        "longitude": round(eye[0], 6),
        "latitude": round(eye[1], 6),
        "bearing": round(bearing),
        "tilt": round(math.degrees(tilt), 1),
        "up": round(float(z), 1),
        "doubt": round(doubt(camera, points, seen, (wide, tall)), 1),
        "wide": round(math.degrees(2 * math.atan(wide / 2 / long))),
        "misses": [(*point, round(float(miss)), bool(miss > FAR_OFF * max(wide, tall))) for point, miss in zip(points.tolist(), misses)],
        "shot": shot,
    }


def from_there(slug, photo, shot):
    """Set the photograph beside the map from where the photographer stood. It takes a minute or two."""
    from PIL import Image

    picture = _photograph(slug, photo)
    size = round(picture.width * HIGH / picture.height), HIGH
    page = Image.new("RGB", (size[0] * 2 + 10, HIGH), "white")
    page.paste(picture.resize(size, Image.Resampling.LANCZOS), (0, 0))
    model = next(pictures(slug, [shot]))
    page.paste(cut(model, *size).resize(size, Image.Resampling.LANCZOS), (size[0] + 10, 0))
    file = STOOD / slug / f"{photo}.jpg"
    file.parent.mkdir(parents=True, exist_ok=True)
    page.save(file, quality=88)
    return file


def _photograph(slug, photo):
    from PIL import Image

    image = BUILD / slug / "photos" / f"{photo}.webp"
    if not image.exists():
        raise Problem(f"{photo} hasn't been downloaded. Get it with: python3 -m pipeline landscape {slug} photos")
    return Image.open(image).convert("RGB")


def _read(path):
    with open(path, encoding="utf-8", newline="") as file:
        rows = list(csv.DictReader(file))
    if not rows or set(COLUMNS) - rows[0].keys():
        raise Problem(f"{path} needs a first line that says {','.join(COLUMNS)}, then a line for each point")
    try:
        numbers = np.array([[float(row[column]) for column in COLUMNS] for row in rows])
    except (TypeError, ValueError):
        raise Problem(f"{path} has a line with something missing, or that isn't a number") from None
    if len(numbers) < FEWEST:
        raise Problem(f"{path} has {len(numbers)} points. Give at least {FEWEST}, and about ten is better")
    return numbers[:, :3], numbers[:, 3:]


def project(camera, points, size):
    """Where points fall in a photograph, in pixels across and down. x, y, z, heading, tilt, long and roll make a camera."""
    x, y, z, heading, tilt, long, roll = camera
    ahead = np.array([math.cos(heading) * math.cos(tilt), math.sin(heading) * math.cos(tilt), math.sin(tilt)])
    right = np.array([math.sin(heading), -math.cos(heading), 0])
    up = np.cross(right, ahead)
    right, up = right * math.cos(roll) + up * math.sin(roll), up * math.cos(roll) - right * math.sin(roll)
    away = np.asarray(points) - [x, y, z]
    deep = np.maximum(away @ ahead, NEAR)
    return np.stack([size[0] / 2 + long * (away @ right) / deep, size[1] / 2 - long * (away @ up) / deep], -1)


def find(points, seen, size):
    """The camera that puts the points nearest to where they are seen. It starts from all round them, and keeps the best."""
    middle, reach = points.mean(0), max(np.ptp(points, axis=0).max(), 3)
    best = None
    for far in (1.2, 3):
        for step in range(12):
            angle = step * math.pi / 6
            start = [middle[0] - far * reach * math.cos(angle), middle[1] - far * reach * math.sin(angle), EYE]
            tilt = math.atan2(middle[2] - EYE, far * reach)
            camera, cost = _settle(np.array([*start, angle, tilt, math.log(max(size) * 0.9), 0]), points, seen, size)
            if best is None or cost < best[1]:
                best = camera, cost
    camera = best[0]
    camera[5] = math.exp(camera[5])
    return camera


def doubt(camera, points, seen, size):
    """How many metres along the ground the position could be out, as well as the points can tell.

    A long lens far away and a short one close by see almost the same, if the points are all at about the same distance.
    """
    camera = np.array([*camera[:5], math.log(camera[5]), camera[6]])

    def misses(each):
        return (project([*each[:5], math.exp(each[5]), each[6]], points, size) - seen).ravel()

    here = misses(camera)
    slope = np.stack([(misses(camera + nudge) - here) / 1e-5 for nudge in np.eye(7) * 1e-5], -1)
    # Nobody marks a point better than to about 3 thousandths of the picture
    usual = max(math.sqrt((here**2).sum() / max(len(here) - 7, 1)), max(size) * 0.003)
    known = np.diag([0, 0, 1 / 0.3, 0, 0, 0, 1 / 0.03]) ** 2  # the height of the eye, and that the camera was level
    spread = np.linalg.pinv(slope.T @ slope / usual**2 + known)[:2, :2]
    return 2 * math.sqrt(np.linalg.eigvalsh(spread)[-1])


def _settle(camera, points, seen, size, steps=60):
    """Improve a camera a step at a time, by damped least squares. A point that is far off counts for less."""
    scale = max(size) / 1000  # of what counts as a pixel, so that a small photograph is judged like a large one

    def misses(each):
        off = (project([*each[:5], math.exp(min(each[5], 20)), each[6]], points, size) - seen) / scale
        # Weak wishes: a person's height, an ordinary lens and a level camera
        return off.ravel(), np.array([(each[2] - EYE) * 10, (each[5] - math.log(max(size) * 0.9)) * 15, each[6] * 300])

    def cost(off, wishes):
        return float((2 * 64 * (np.sqrt(1 + off**2 / 64) - 1)).sum() + (wishes**2).sum())

    now = misses(camera)
    least, damping = cost(*now), 1e-2
    for _ in range(steps):
        off, wishes = now
        weight = np.concatenate([(1 + off**2 / 64) ** -0.25, np.ones(len(wishes))])
        here = np.concatenate(now)
        slope = np.stack([(np.concatenate(misses(camera + nudge)) - here) / 1e-5 for nudge in np.eye(7) * 1e-5], -1)
        slope, short = slope * weight[:, None], here * weight
        square = slope.T @ slope
        for _ in range(8):
            move = np.linalg.solve(square + damping * np.diag(np.diag(square) + 1e-9), -slope.T @ short)
            tried = misses(camera + move)
            if (worth := cost(*tried)) < least:
                break
            damping *= 5
        else:
            break
        gained, camera, now, least, damping = least - worth, camera + move, tried, worth, damping / 5
        if gained < 1e-6 * least:
            break
    return camera, least

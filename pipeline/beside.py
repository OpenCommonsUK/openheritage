"""Sets each thing that people come to see beside its photographs, as it is on the map.

`preview` and `review` draw a building by itself. This takes in the ground, the fence and the trees too, because that is what
a visitor sees, and what a photograph shows.
"""

import io
import math

from .build import BUILD
from .camera import WINDOW, cut, pictures
from .place import PLACES, Place
from .serve import public_file
from .shapes import Problem

BESIDE = BUILD / "beside"
LONG = 55  # degrees that an ordinary camera sees along the longer side of its picture
HIGH = 900  # pixels
AWAY = 2.5  # times as far as a thing reaches from its middle, if nobody knows where the photographer stood
FURTHEST = 600  # metres. From further away, it is a photograph of something else


def beside(slug, names=()):
    """Write a picture for each photograph of each thing: the photograph on the left, and the map on the right.

    Returns where they are, and what couldn't be compared.
    """
    from PIL import Image

    place = Place(PLACES / slug)
    things = {thing["id"]: thing["properties"] for thing in place.guide} | {
        each.id: each.tags for each in place.buildings if each.tags.get("group") and not each.former
    }
    if unknown := [name for name in names if name not in things]:
        raise Problem(f"There is no {', '.join(unknown)} in the guide of {slug}. It has: {', '.join(sorted(things))}")
    drawn = {each.id: each for each in place.buildings if each.model and not each.former}
    folder, photos = BESIDE / slug, BUILD / slug / "photos"
    shots, pairs, missing = [], [], []
    for name in names or things:
        if not things[name].get("photos"):
            missing.append(f"{name} has no photographs in its `photos`")
        for photo in things[name].get("photos", []):
            path = photos / f"{photo}.webp"
            if not (path := path if path.exists() else _published(slug, photo)):
                missing.append(
                    f"{name}: {photo} hasn't been downloaded. Get it with: python3 -m pipeline landscape {slug} photos"
                )
                continue
            picture = Image.open(path).convert("RGB")
            view = things[name].get("view")
            if name in drawn:
                shots.append(_from_there(place, drawn[name], place.photos[photo], picture.size, view))
            elif view:
                shots.append({"view": view})
            else:
                missing.append(f"{name} isn't drawn and has no `view`, so there is nothing to set beside {photo}")
                continue
            pairs.append((folder / f"{name}-{photo}.jpg", picture))
    folder.mkdir(parents=True, exist_ok=True)
    for (path, picture), model in zip(pairs, pictures(slug, shots) if shots else (), strict=True):
        size = round(picture.width * HIGH / picture.height), HIGH
        page = Image.new("RGB", (size[0] * 2 + 10, HIGH), "white")
        page.paste(picture.resize(size, Image.Resampling.LANCZOS), (0, 0))
        page.paste(cut(model, *size).resize(size, Image.Resampling.LANCZOS), (size[0] + 10, 0))
        page.save(path, quality=88)
    return [path for path, _ in pairs], missing


def _published(slug, photo):
    """The photograph from the public map, or None if it isn't there."""
    try:
        return io.BytesIO(public_file(slug, "photos", f"{photo}.webp")[0])
    except OSError:
        return None


def _from_there(place, building, row, size, view):
    """The map from where a photographer stood, or from nearby on the side of its `view` if nobody knows where that was."""
    from .review import middle

    (x, y), reach, (_, top) = middle(place, building)
    ground = building.tags["ele"]
    eye = None
    if row.get("longitude") and row.get("latitude"):
        eye = float(row["longitude"]), float(row["latitude"])
        east, north = place.grid.to_grid(eye)
        if not 2 < math.hypot(east - x, north - y) < FURTHEST:
            eye = None
    if not eye:
        towards, away = math.radians((view or {}).get("bearing", 0)), max(AWAY * reach, 5)
        eye = place.grid.to_lonlat((x - away * math.sin(towards), y - away * math.cos(towards)))
    wide, tall = size
    across, up = WINDOW
    angle = math.tan(math.radians(LONG / 2)) * min(1, tall / wide)  # half of the photograph's height, a metre away
    angle *= max(1, (up / across) * (wide / tall))  # and of the window's, which is higher than a very wide photograph
    at = [*place.grid.to_lonlat((x, y)), (ground + top) / 2]
    level = {"sea": place.settings["sea"]} if "sea" in place.settings else {}
    return {"eye": list(eye), "at": at, "ground": ground, "angle": math.degrees(2 * math.atan(angle)), **level}

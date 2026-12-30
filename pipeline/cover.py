"""Takes the picture of a place that the front page shows."""

from .build import BUILD, build
from .camera import cut, pictures
from .inside import drawn_in
from .place import PICTURES, places
from .shapes import Problem

SIZE = 800, 450


def cover(slug, thing=None):
    """Write the picture, seen as the map opens or as it shows one thing in the guide. Returns where it is.

    A place that is drawn in the model of another is shown there.
    """
    from PIL import Image

    path = PICTURES / f"{slug}.webp"
    if slug not in places():
        slug, thing = drawn_in()[slug]
    if thing:
        build(slug)
        things = sorted(path.stem for path in (BUILD / slug / "thing").glob("*.json"))
        if thing not in things:
            raise Problem(f"There is no {thing} in {slug}. These are its things: {', '.join(things)}")
    [picture] = pictures(slug, [{}], thing)
    PICTURES.mkdir(parents=True, exist_ok=True)
    cut(picture, *SIZE).resize(SIZE, Image.Resampling.LANCZOS).save(path, "WEBP", quality=82, method=6)
    return path

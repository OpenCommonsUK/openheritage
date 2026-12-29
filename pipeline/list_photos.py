"""The photographs on the page of a place that has no model yet.

data/photos.csv lists them, best first. The pictures are too big for git, and Wikimedia hands them out slowly, so whoever has
them leaves them on GitHub in a commit that no branch has, as `screenshots` does, and the list says which. Publishing takes
them from there, once. They get the addresses that a place with a model uses, so when it gets one, `landscape` finds them
there and needn't ask Wikimedia.
"""

import csv
import subprocess

from .place import DATA, ROOT, rows
from .shapes import Problem

PHOTOS = DATA / "photos.csv"
NAME = "photos.json"
MOST = 5  # for one place
LARGEST = 960  # pixels along the longer side, as in landscape/photos.py
SMALL = 480  # pixels across, for a phone or a small one on the page
PACKED = ROOT / "build" / "list-photos"
MESSAGE = "Photographs to be published [skip ci]"


def listed():
    """What the site needs to know about each photograph, by place."""
    found = {}
    for row in rows(PHOTOS):
        photo = {name: row[name] for name in ("id", "title", "creator", "license")} | {"url": row["source"]}
        photo |= {name: int(row[name]) for name in ("year", "width", "height") if row[name]}
        found.setdefault(row["place"], []).append(photo)
    return found


def names(photo):
    return f"{photo}.webp", f"{photo}-small.webp"


def pack(folder, slugs=()):
    """Copy the pictures of these places from <folder>/<slug>/<id>.webp, with a small one of each. Returns them by name."""
    from PIL import Image

    PACKED.mkdir(parents=True, exist_ok=True)
    theirs = [row for row in rows(PHOTOS) if not slugs or row["place"] in slugs]
    if missing := set(slugs) - {row["place"] for row in theirs}:
        raise Problem(f"data/photos.csv has none of {', '.join(sorted(missing))}")
    packed = {}
    for row in theirs:
        path = folder / row["place"] / f"{row['id']}.webp"
        if not path.exists():
            raise Problem(f"There is no {path}")
        whole, small = names(row["id"])
        with Image.open(path) as picture:
            size = int(row["width"]), int(row["height"])
            if picture.format != "WEBP" or picture.size != size:
                raise Problem(f"{path} isn't a WebP picture of {size[0]} by {size[1]}, as data/photos.csv says")
            across = min(SMALL, size[0])
            smaller = picture.convert("RGB").resize((across, round(size[1] * across / size[0])), Image.Resampling.LANCZOS)
            smaller.save(PACKED / small, "WEBP", quality=78, method=6)
        (PACKED / whole).write_bytes(path.read_bytes())
        packed |= {name: PACKED / name for name in (whole, small)}
    return packed


def send(packed):
    """Leave them on GitHub, and write the commit that has them in the list."""
    from .screenshots import aside

    commit, _ = aside(packed, MESSAGE)
    lines = rows(PHOTOS)
    with open(PHOTOS, "w", encoding="utf-8", newline="") as file:
        table = csv.DictWriter(file, lines[0], lineterminator="\n")
        table.writeheader()
        table.writerows(row | ({"commit": commit} if names(row["id"])[0] in packed else {}) for row in lines)
    return commit


def fetch(wanted):
    """The pictures of these photographs, large and small, by file name. One that GitHub doesn't have is left out."""
    commits = {row["id"]: row["commit"] for row in rows(PHOTOS) if row["id"] in wanted}
    for commit in sorted({commit for commit in commits.values() if commit}):
        _git("fetch", "--quiet", "--depth=1", "origin", commit)
    found = {name: _git("show", f"{commit}:{name}") for photo, commit in commits.items() if commit for name in names(photo)}
    return {name: picture for name, picture in found.items() if picture}


def _git(*words):
    return subprocess.run(["git", *words], capture_output=True, cwd=ROOT, check=False).stdout

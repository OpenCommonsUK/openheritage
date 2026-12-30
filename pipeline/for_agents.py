"""The photographs for whoever draws a place, which no page shows.

There are tens of thousands, chosen by a program. They are beside the ones that pages show, at
files.openheritage.uk/place/<place>/photo/<id>.webp. photos.csv there lists them all, says whose they are, and which ones the
place's page shows. Git doesn't list them, and pages only show what git lists. Whoever has some leaves them on GitHub in a
commit that no branch has, as `list-photos` does, together with their lines of that table. The workflow "Photographs for
agents" copies them from there.

What is in such a commit was never in a pull request. So only photographs are taken from it, for places that we have, with a
licence that we can use, and they never replace a file that is there.
"""

import csv
import io
import re
import subprocess
from concurrent.futures import ThreadPoolExecutor

from .aside import aside
from .list_photos import LARGEST, PACKED
from .list_photos import PHOTOS as SHOWN
from .photos import COLUMNS, FILES, spdx
from .place import ROOT, place_list, rows
from .shapes import Problem

TABLE = "photos.csv"
LISTED = [*COLUMNS, "shown", "rank", "address"]  # `shown` is yes for those on the place's page. The lowest rank is the best
MOST = 1_000_000  # bytes in one picture. They have about 120,000
MESSAGE = "Photographs for agents, to be published [skip ci]"


def pack(folder, table):
    """Make a WebP picture of each line of `table` from <folder>/<id>, whatever kind it is. Returns the files by name."""
    from PIL import Image

    from .landscape.photos import plain

    PACKED.mkdir(parents=True, exist_ok=True)
    theirs, packed = [], {}
    for row in rows(table):
        path = folder / row["id"]
        if not path.exists():
            raise Problem(f"There is no {path}")
        with Image.open(path) as picture:
            picture = plain(picture)
            picture.thumbnail((LARGEST, LARGEST), Image.Resampling.LANCZOS)
            picture.save(PACKED / f"{row['id']}.webp", "WEBP", quality=75, method=4)
        theirs.append(row | dict(zip(("width", "height"), picture.size, strict=True)))
        packed[f"{row['id']}.webp"] = PACKED / f"{row['id']}.webp"
    (PACKED / TABLE).write_text(_text(theirs, ["place", *COLUMNS, "rank"]), encoding="utf-8")
    return packed | {TABLE: PACKED / TABLE}


def send(packed):
    return aside(packed, MESSAGE)[0]


def publish(bucket, commit, cache):
    """Copy the photographs in a commit to the public address, and list them there. Returns how many were new."""
    if not re.fullmatch(r"[0-9a-f]{40}", commit):
        raise Problem("That isn't the whole name of a commit")
    _git("fetch", "--quiet", "--depth=1", "origin", commit)
    given = list(csv.DictReader(io.StringIO(_git("show", f"{commit}:{TABLE}").decode())))
    for row in given:
        _check(row)
    places = list(dict.fromkeys(row["place"] for row in given))
    with ThreadPoolExecutor(16) as pool:
        there = {name for names in pool.map(lambda slug: bucket.names(f"place/{slug}/photo/"), places) for name in names}
    new = [(_name(row), row["id"]) for row in given if _name(row) not in there]

    def copy(each):
        name, photo = each
        picture = _git("show", f"{commit}:{photo}.webp")
        if picture[:4] != b"RIFF" or picture[8:12] != b"WEBP" or len(picture) > MOST:
            raise Problem(f"{photo} isn't a small WebP picture")
        bucket.write(name, picture, cache)

    with ThreadPoolExecutor(16) as pool:
        list(pool.map(copy, new))
    for slug in places:
        name = f"place/{slug}/photo/{TABLE}"
        before = bucket.picture(name) if name in there else None
        listed = {row["id"]: row for row in csv.DictReader(io.StringIO((before or b"").decode()))}
        listed |= {row["id"]: row for row in given if row["place"] == slug}
        bucket.write(name, _table(slug, listed.values()).encode(), cache)
    return len(new)


def _table(slug, listed):
    """All that we have of a place: first those that its page shows, then these, best first."""
    shown = [row | {"shown": "yes", "rank": 0} for row in _shown().get(slug, [])]
    known = {row["id"] for row in shown}
    rest = sorted((row for row in listed if row["id"] not in known), key=lambda row: (int(row["rank"]), row["id"]))
    lines = shown + [row | {"shown": ""} for row in rest]
    return _text([row | {"address": f"{FILES}/{_name(row | {'place': slug})}"} for row in lines], LISTED)


def _shown():
    found = {}
    for row in rows(SHOWN):
        found.setdefault(row["place"], []).append(row)
    return found


def _check(row):
    if not re.fullmatch(r"commons-\d+", row["id"]) or row["place"] not in place_list() or not row["rank"].isdigit():
        raise Problem(f"{row['place']} {row['id']} isn't a photograph of a place that we have")
    if row["license"] != spdx(row["license"]) and not row["license"].startswith("LicenseRef-public-domain"):
        raise Problem(f"{row['id']} has a licence that we can't use: {row['license']}")
    if not row["creator"] or not row["source"].startswith("https://commons.wikimedia.org/"):
        raise Problem(f"{row['id']} doesn't say who took it, or where it is from")


def _name(row):
    return f"place/{row['place']}/photo/{row['id']}.webp"


def _text(lines, columns):
    file = io.StringIO()
    table = csv.DictWriter(file, columns, lineterminator="\n", extrasaction="ignore")
    table.writeheader()
    table.writerows(lines)
    return file.getvalue()


def _git(*words):
    done = subprocess.run(["git", *words], capture_output=True, cwd=ROOT, check=False)
    if done.returncode:
        raise Problem(f"`git {words[0]}` stopped: {done.stderr.decode().strip()[-300:]}")
    return done.stdout

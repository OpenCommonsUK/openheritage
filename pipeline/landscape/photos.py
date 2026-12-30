"""Gets the photographs that a place shows and makes small copies of them.

Copies that are already on openheritage.uk come from there. Wikimedia Commons slows down anyone who asks for many
pictures, so a place with a lot of new ones can take an hour or more the first time.
"""

import base64
import hashlib
import io
import json
import time
import urllib.error
import urllib.parse
import urllib.request

from PIL import Image, ImageCms, ImageOps

from ..downloads import SITE
from ..photos import AGENT, STOCK
from ..shapes import Problem
from .fetch import CUT_OFF

LARGEST = 960  # pixels along the longer side
SMALL = (200, 150)
COMMONS = "https://commons.wikimedia.org/w/api.php"
PICTURES = "https://upload.wikimedia.org/wikipedia/commons"
INATURALIST = "https://inaturalist-open-data.s3.amazonaws.com/photos/{}/large.{}"
GAP = 6  # seconds between pictures from Commons
REFUSED_GAP = 15  # seconds, at least, after it refuses one
PATIENCE = 3600  # seconds to go on asking for a place's pictures. What is missing by then waits for the next run
LONGEST_WAIT = 900  # seconds. A site that asks for more than this is left for another day


def run(job):
    sizes = {str(number): row for number, row in job.place.photos.items() if row["width"]}
    animals = {row["photo"]: row for row in job.place.wildlife if row["width"]}
    sizes |= animals
    wanted = [name for name in sizes if not _path(job, name).exists()]
    print(f"  {len(sizes) - len(wanted)} of {len(sizes)} photographs are already here")
    wanted = [name for name in wanted if not _save(job, name, sizes[name], _published(job, name))]
    for name in [name for name in wanted if name in animals]:
        if _save(job, name, sizes[name], _first(INATURALIST.format(_number(name), ending) for ending in ("jpg", "jpeg", "png"))):
            wanted.remove(name)
    for name, data in from_commons({name: sizes[name] for name in wanted if name not in animals}):
        if _save(job, name, sizes[name], data):
            wanted.remove(name)
            print(f"  {name} is here, and {len(wanted)} are left", flush=True)
    for path in job.photos.glob("*.webp"):
        if path.stem not in sizes:
            path.unlink()
    small = {name: _thumbnail(_path(job, name)) for name in sizes if name not in wanted}
    (job.photos / "thumbs.json").write_text(json.dumps(small), encoding="utf-8")  # the map can be looked at without the rest
    if wanted:
        raise Problem(f"{len(wanted)} photographs would not download, such as {wanted[0]}. Run this step again to carry on")


def _number(name):
    """What the site a photograph is from calls it: 13926973 for commons-13926973."""
    return name.rpartition("-")[2]


def _path(job, name):
    return job.photos / f"{name}.webp"


def _save(job, name, row, data):
    if not data:
        return False
    picture = Image.open(io.BytesIO(data))
    size = int(row["width"]), int(row["height"])
    if picture.format == "WEBP" and picture.size == size:
        _path(job, name).write_bytes(data)  # our own copy, which would only lose by being squeezed again
        return True
    picture = ImageOps.exif_transpose(picture)
    if profile := picture.info.get("icc_profile"):
        try:
            picture = ImageCms.profileToProfile(picture, io.BytesIO(profile), ImageCms.createProfile("sRGB"), outputMode="RGB")
        except ImageCms.PyCMSError:
            pass  # a profile that can't be read is no worse than none
    if max(size) > LARGEST:
        raise Problem(f"Photograph {name} is {size[0]} by {size[1]} in its CSV file. The longer side can be {LARGEST} at most")
    picture.convert("RGB").resize(size, Image.Resampling.LANCZOS).save(_path(job, name), quality=80, method=6)
    return True


def _thumbnail(path):
    file = io.BytesIO()
    with Image.open(path) as picture:
        ImageOps.fit(picture.convert("RGB"), SMALL, Image.Resampling.LANCZOS).save(file, "WEBP", quality=70, method=6)
    return "data:image/webp;base64," + base64.b64encode(file.getvalue()).decode()


def _published(job, name):
    """Our copy: the one that pages show, or the one in the set for agents."""
    slug = job.place.slug
    return _first((f"{SITE}/place/{slug}/photo/{name}.webp", STOCK.format(slug, f"{name}.jpg")))


def _first(addresses):
    return next((data for data in map(_get, addresses) if data), None)


class _Busy(Exception):
    """A site that asks us to wait. Its number is how many seconds, or None if it didn't say."""


def from_commons(rows, patience=PATIENCE, longest=LONGEST_WAIT):
    """Each photograph's name and data, as they come. `rows` are lines of photos.csv, by name.

    Their addresses can be worked out from their names. That saves asking Wikimedia for them, which it refuses more often
    than it refuses the pictures. One is asked for at a time, and one that is refused goes to the back of the queue.
    """
    waiting, end = [(name, _addresses(row)) for name, row in rows.items()], time.monotonic() + patience
    unknown = []
    while waiting:
        name, addresses = waiting.pop(0)
        if not addresses:
            unknown.append(name)
            continue
        try:
            data = _once(addresses[0])
        except _Busy as busy:
            waiting.append((name, addresses))
            wait = REFUSED_GAP if busy.args[0] is None else max(REFUSED_GAP, busy.args[0] + 1)
            if wait > longest or time.monotonic() + wait > end:
                return
            time.sleep(wait)
            continue
        if data:
            yield name, data
        else:
            waiting.insert(0, (name, addresses[1:]))
        time.sleep(GAP)
    for name, address in _on_commons(unknown):  # renamed since, or a kind of file that is kept in another way
        if data := _get(address, longest=min(longest, max(0, end - time.monotonic()))):
            yield name, data
        time.sleep(GAP)


def _addresses(row):
    """Where Wikimedia keeps a picture: a copy of about the right size if it is large, and then the picture itself."""
    name = urllib.parse.unquote(row["source"].partition("/File:")[2]).replace(" ", "_")
    if not name.lower().endswith((".jpg", ".jpeg", ".png")):
        return []
    code = hashlib.md5(name.encode(), usedforsecurity=False).hexdigest()
    place, quoted = f"{code[0]}/{code[:2]}", urllib.parse.quote(name)
    short = quoted if len(name.encode()) <= 160 else "thumbnail" + name[name.rindex(".") :]
    original = f"{PICTURES}/{place}/{quoted}"
    if max(int(row["width"]), int(row["height"])) < LARGEST:  # it was never any larger
        return [original]
    return [f"{PICTURES}/thumb/{place}/{quoted}/{LARGEST}px-{short}", original]


def _once(address):
    """What is at an address, or None if there is nothing. One try."""
    try:
        with urllib.request.urlopen(urllib.request.Request(address, headers={"User-Agent": AGENT}), timeout=60) as answer:
            return answer.read()
    except urllib.error.HTTPError as error:
        if error.code not in (429, 500, 502, 503):
            return None
        asked = error.headers.get("Retry-After", "")
        raise _Busy(int(asked) if asked.isdigit() else None) from error
    except CUT_OFF as error:
        raise _Busy(None) from error


def _on_commons(names):
    """The address of a copy of each picture that is about the right size, from Wikimedia itself."""
    for start in range(0, len(names), 50):
        some = names[start : start + 50]
        query = {
            "action": "query",
            "pageids": "|".join(map(_number, some)),
            "prop": "imageinfo",
            "iiprop": "url",
            "iiurlwidth": LARGEST,
            "format": "json",
        }
        pages = json.loads(_get(f"{COMMONS}?{urllib.parse.urlencode(query)}") or "{}").get("query", {}).get("pages", {})
        for name in some:
            if about := pages.get(_number(name), {}).get("imageinfo"):
                yield name, about[0].get("thumburl", about[0]["url"])


def _get(address, tries=4, longest=LONGEST_WAIT):
    """What is at an address, or None if there is nothing. Waits as long as a busy site asks us to."""
    for left in reversed(range(tries)):
        try:
            return _once(address)
        except _Busy as busy:
            wait = 30 if busy.args[0] is None else busy.args[0] + 1
            if not left or wait > longest:
                return None
            time.sleep(wait)
    return None

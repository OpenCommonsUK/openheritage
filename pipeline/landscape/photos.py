"""Gets the photographs that a place shows and makes small copies of them.

Copies that are already on openheritage.uk come from there. Wikimedia Commons slows down anyone who asks for many
pictures, so a place with a lot of new ones can take a few hours the first time.
"""

import base64
import io
import json
import time
import urllib.error
import urllib.parse
import urllib.request

from PIL import Image, ImageCms, ImageOps

from ..downloads import SITE
from ..shapes import Problem
from .fetch import AGENT, CUT_OFF

LARGEST = 960  # pixels along the longer side
SMALL = (200, 150)
COMMONS = "https://commons.wikimedia.org/w/api.php"
INATURALIST = "https://inaturalist-open-data.s3.amazonaws.com/photos/{}/large.{}"
GAP = 6  # seconds between pictures from Commons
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
    for name, address in _on_commons([name for name in wanted if name not in animals]):
        if _save(job, name, sizes[name], _get(address)):
            wanted.remove(name)
        time.sleep(GAP)
    if wanted:
        raise Problem(f"{len(wanted)} photographs would not download, such as {wanted[0]}. Run this step again to carry on")
    for path in job.photos.glob("*.webp"):
        if path.stem not in sizes:
            path.unlink()
    small = {name: _thumbnail(_path(job, name)) for name in sizes}
    (job.photos / "thumbs.json").write_text(json.dumps(small), encoding="utf-8")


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
    return _get(f"{SITE}/place/{job.place.slug}/photo/{name}.webp")


def _first(addresses):
    return next((data for data in map(_get, addresses) if data), None)


def _on_commons(names):
    """The address of a copy of each picture that is about the right size."""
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
            with urllib.request.urlopen(urllib.request.Request(address, headers=AGENT), timeout=60) as answer:
                return answer.read()
        except urllib.error.HTTPError as error:
            if error.code not in (429, 500, 502, 503) or not left:
                return None
            asked = error.headers.get("Retry-After", "")
            wait = int(asked) if asked.isdigit() else 30
            if wait > longest:
                return None
            time.sleep(wait + 1)
        except CUT_OFF:
            time.sleep(5)
    return None

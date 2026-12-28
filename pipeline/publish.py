"""Builds the places that changed and puts them on Cloudflare R2, where the map reads them.

Every build goes in a folder named after its contents, so nothing that a visitor has open ever changes. `latest.json`
says which folder is current, and it is written last. To go back to an older build, undo the change in git: the same
files make the same folder name, so the map only has to be pointed back at it.

    places/<slug>/latest.json                which folder of each kind to read
    places/<slug>/models/<version>/          what `build` makes
    places/<slug>/landscape/<version>/       the ground, trees and water
    places/<slug>/photos/<version>/          the photographs
    places.geojson                           the list of every place
    organisations.json                       who looks after them
    published.json                           the commit that was last published
"""

import base64
import gzip
import hashlib
import json
import os
import subprocess
from concurrent.futures import ThreadPoolExecutor

from .build import BUILD, build
from .downloads import every_organisation, every_place, write_plants
from .place import DATA, PLACES, ROOT, Place, places
from .shapes import Problem

ENDPOINT = "https://211195b9bf606f797a6d2dbc0bf41791.r2.cloudflarestorage.com"
BUCKET = "openheritage-builds"
LAST = "published.json"
NEW = "new"

FOREVER = "public, max-age=31536000, immutable"
BRIEFLY = "public, max-age=60"
KINDS = {
    ".json": "application/json",
    ".geojson": "application/geo+json",
    ".glb": "model/gltf-binary",
    ".webp": "image/webp",
    ".png": "image/png",
}
SQUEEZED = (".glb", ".geojson")  # Cloudflare squeezes JSON as it goes out, but not models, and plants are 40 MB before
BY_HAND = ("landscape", "photos")  # made on somebody's computer, because they need the laser survey
EVERYWHERE = ("pipeline/", "schemas/", "data/models/shared/", "data/organisations.json")  # a change here can change any place


class Bucket:
    """The few things we ask of R2."""

    def __init__(self):
        import boto3
        from botocore.config import Config

        key, secret = os.environ.get("R2_ACCESS_KEY_ID"), os.environ.get("R2_SECRET_ACCESS_KEY")
        if not key or not secret:
            raise Problem(
                "Publishing needs R2_ACCESS_KEY_ID and R2_SECRET_ACCESS_KEY. docs/publishing.md says where they come from"
            )
        settings = Config(retries={"mode": "standard", "max_attempts": 5}, request_checksum_calculation="when_required")
        self.client = boto3.client(
            "s3", endpoint_url=ENDPOINT, aws_access_key_id=key, aws_secret_access_key=secret, region_name="auto", config=settings
        )

    def names(self, start):
        """Every name that begins this way."""
        pages = self.client.get_paginator("list_objects_v2").paginate(Bucket=BUCKET, Prefix=start)
        return {item["Key"] for page in pages for item in page.get("Contents", [])}

    def read(self, name):
        """A JSON file and its tag, or two Nones if it isn't there."""
        try:
            answer = self.client.get_object(Bucket=BUCKET, Key=name)
        except self.client.exceptions.NoSuchKey:
            return None, None
        return json.load(answer["Body"]), answer["ETag"]

    def write(self, name, body, cache, tag=None):
        """`tag` refuses to write over a file that has changed since it was read, or over any file if it is NEW."""
        kind = KINDS[os.path.splitext(name)[1]]
        extra = {} if tag is None else {"IfNoneMatch": "*"} if tag == NEW else {"IfMatch": tag}
        if name.endswith(SQUEEZED):
            body, extra["ContentEncoding"] = gzip.compress(body, mtime=0), "gzip"
        self.client.put_object(Bucket=BUCKET, Key=name, Body=body, ContentType=kind, CacheControl=cache, **extra)


def publish(bucket, slugs=None):
    """Build and send these places, or every place that changed since the last time. Returns what is now current."""
    commit = _git("rev-parse", "HEAD")
    if chosen := slugs is None:
        last, _ = bucket.read(LAST)
        slugs = changed_places((last or {}).get("commit"))
    current = {}
    for slug in slugs:
        build(slug)
        current[slug] = send(bucket, slug, "models", models(slug))
    send_list(bucket)
    if chosen:  # only now, so that a run that failed halfway is made up for by the next one
        bucket.write(LAST, _json({"commit": commit}), "no-store")
    return current


def publish_by_hand(bucket, slug):
    """Send the landscape and photographs, which GitHub can't make."""
    for kind in BY_HAND:
        if not (BUILD / slug / kind).is_dir():
            raise Problem(f"build/{slug}/ has no {kind} folder, so there is nothing to send")
    write_plants(BUILD / slug / "landscape", Place(PLACES / slug))
    write_small(BUILD / slug / "photos")
    for kind in BY_HAND:
        latest = send(bucket, slug, kind, files(BUILD / slug / kind))
    send_list(bucket)
    return latest


def write_small(folder):
    """The small photographs as files of their own. The map loads them all at once, but the sources page only wants a few."""
    (folder / "small").mkdir(exist_ok=True)
    for name, picture in json.loads((folder / "thumbs.json").read_text(encoding="utf-8")).items():
        (folder / "small" / f"{name}.webp").write_bytes(base64.b64decode(picture.split(",", 1)[1]))


def send_list(bucket):
    """Send the lists of places and organisations, with links to the places that have everything the map needs."""
    latest = {slug: bucket.read(f"places/{slug}/latest.json")[0] or {} for slug in places()}
    shown = {slug for slug, kinds in latest.items() if {"models", *BY_HAND} <= set(kinds)}
    bucket.write("places.geojson", every_place(shown), BRIEFLY)
    bucket.write("organisations.json", every_organisation(), BRIEFLY)


def models(slug):
    """What `build` made, without the folders that are sent by hand."""
    return {name: path for name, path in files(BUILD / slug).items() if name.split("/")[0] not in (*BY_HAND, "latest.json")}


def files(folder):
    return {path.relative_to(folder).as_posix(): path for path in sorted(folder.rglob("*")) if path.is_file()}


def send(bucket, slug, kind, found):
    """Send one folder if it isn't there yet, then point the map at it."""
    folder = f"{kind}/{version(found)}"
    place = f"places/{slug}"
    there = bucket.names(f"{place}/{folder}/")
    missing = {f"{place}/{folder}/{name}": path for name, path in found.items() if f"{place}/{folder}/{name}" not in there}
    with ThreadPoolExecutor(16) as pool:
        list(pool.map(lambda item: bucket.write(item[0], item[1].read_bytes(), FOREVER), missing.items()))
    latest, tag = bucket.read(f"{place}/latest.json")
    latest = latest or {}
    if latest.get(kind) != folder:
        latest[kind] = folder
        bucket.write(f"{place}/latest.json", _json(latest), BRIEFLY, tag or NEW)
    print(f"{slug}: {folder}, {len(missing)} of {len(found)} files sent")
    return latest


def version(found):
    """A short name that is different whenever anything in the folder is."""
    total = hashlib.sha256()
    for name, path in found.items():
        how = "gzip\0" if name.endswith(SQUEEZED) else ""
        total.update(f"{name}\0{how}{hashlib.sha256(path.read_bytes()).hexdigest()}\n".encode())
    return total.hexdigest()[:16]


def changed_places(since):
    """Places to build again after the changes since a commit. All of them if that commit can't be found."""
    everywhere = places()
    if not since or subprocess.run(["git", "cat-file", "-e", f"{since}^{{commit}}"], cwd=ROOT, capture_output=True).returncode:
        return everywhere
    changed = _git("diff", "--name-only", since, "HEAD").splitlines()
    if any(path.startswith(EVERYWHERE) or path == "requirements.txt" for path in changed):
        return everywhere
    start = PLACES.relative_to(ROOT).as_posix() + "/"
    slugs = {path.removeprefix(start).split("/")[0] for path in changed if path.startswith(start)}
    listed = (DATA / "places.geojson").relative_to(ROOT).as_posix()
    if listed in changed:
        slugs |= _relisted(_git("show", f"{since}:{listed}"), (ROOT / listed).read_text(encoding="utf-8"))
    return [slug for slug in everywhere if slug in slugs]


def _relisted(before, after):
    """Places whose line in the list is new or different."""
    before, after = ({f["id"]: f for f in json.loads(text)["features"]} for text in (before, after))
    return {slug for slug, feature in after.items() if before.get(slug) != feature}


def _git(*words):
    return subprocess.run(["git", *words], cwd=ROOT, check=True, capture_output=True, text=True).stdout.strip()


def _json(value):
    return json.dumps(value, separators=(",", ":")).encode()

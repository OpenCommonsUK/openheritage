"""Builds the places that changed and puts them on Cloudflare R2, where the map reads them.

Every file keeps one address, and only files that have changed are sent. Copies are kept for up to an hour, so after a change
some of a place's files could be old and some new. To stop them being mixed, `latest.json` holds a version for each kind of
file, and the map adds it to the addresses it asks for, as in `photo/thumbs.json?v=3b9eb46468804a59`. R2 takes no notice of
that, but a new version is never answered with an old copy. `latest.json` is written last.

    place/<slug>/latest.json      which folder each kind is in, and its version
    place/<slug>/model/           what `build` makes
    place/<slug>/landscape/       the ground, trees and water
    place/<slug>/photo/           the photographs
    places.geojson                the list of every place
    organisations.json            who looks after them
    renamed.json                  the ids that places used to have, and what they are now
    schema/<name>.json            what each published file can hold, which it links to
    schema/repository/<name>.json what the files in git can hold, which the others use
    published.json                the commit that was last published
"""

import gzip
import hashlib
import json
import os
import subprocess
from concurrent.futures import ThreadPoolExecutor

from .build import BUILD, build
from .downloads import SITE, every_organisation, every_place, renamed, write_plants, write_walks
from .place import DATA, PLACES, ROOT, Place, places
from .schema import SCHEMAS
from .shapes import Problem

ENDPOINT = "https://211195b9bf606f797a6d2dbc0bf41791.r2.cloudflarestorage.com"
BUCKET = "openheritage-builds"
LAST = "published.json"
NEW = "new"

HOUR = "public, max-age=3600"
BRIEFLY = "public, max-age=60"
KINDS = {
    ".json": "application/json",
    ".geojson": "application/geo+json",
    ".glb": "model/gltf-binary",
    ".webp": "image/webp",
    ".png": "image/png",
    ".pbf": "application/vnd.openstreetmap.data+protobuf",
}
SQUEEZED = (".glb", ".geojson")  # Cloudflare squeezes JSON as it goes out, but not models, and plants are 40 MB before
# Made by pipeline/landscape, because they need the laser survey. Beside each is its folder in build/<slug>/.
BY_HAND = {"landscape": "landscape", "photo": "photos"}
# A change to any of these can change any place
EVERYWHERE = ("pipeline/", "schemas/", "data/models/shared/", "data/organisations.json", "data/sources.json")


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
        """Every name that begins this way, with its tag, which R2 makes from what is in the file."""
        pages = self.client.get_paginator("list_objects_v2").paginate(Bucket=BUCKET, Prefix=start)
        return {item["Key"]: item["ETag"].strip('"') for page in pages for item in page.get("Contents", [])}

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
        body = squeezed(name, body)
        extra = {} if tag is None else {"IfNoneMatch": "*"} if tag == NEW else {"IfMatch": tag}
        if name.endswith(SQUEEZED):
            extra["ContentEncoding"] = "gzip"
        self.client.put_object(Bucket=BUCKET, Key=name, Body=body, ContentType=kind, CacheControl=cache, **extra)


def squeezed(name, body):
    """A file as it is stored. The same contents always come out the same."""
    return gzip.compress(body, mtime=0) if name.endswith(SQUEEZED) else body


def publish(bucket, slugs=None):
    """Build and send these places, or every place that changed since the last time. Returns what is now current."""
    commit = _git("rev-parse", "HEAD")
    if chosen := slugs is None:
        last, _ = bucket.read(LAST)
        slugs = changed_places((last or {}).get("commit"))
    current = {}
    send_schemas(bucket)
    for slug in slugs:
        build(slug)
        current[slug] = send(bucket, slug, "model", models(slug))
    send_list(bucket)
    if chosen:  # only now, so that a run that failed halfway is made up for by the next one
        bucket.write(LAST, _json({"commit": commit}), "no-store")
    return current


def publish_by_hand(bucket, slug):
    """Send the landscape and photographs that are in build/. Only a run that is asked for makes these, not every merge."""
    for folder in BY_HAND.values():
        if not (BUILD / slug / folder).is_dir():
            raise Problem(f"build/{slug}/ has no {folder} folder, so there is nothing to send")
    send_schemas(bucket)
    place = Place(PLACES / slug)
    write_plants(BUILD / slug / "landscape", place)
    write_walks(BUILD / slug / "landscape", place)
    for kind, folder in BY_HAND.items():
        latest = send(bucket, slug, kind, files(BUILD / slug / folder))
    send_list(bucket)
    return latest


def send_schemas(bucket):
    """Send the schemas first, so that nothing links to one that isn't there. Each goes to the address in its `$id`."""
    for path in sorted(SCHEMAS.glob("*.schema.json")):
        body = path.read_bytes()
        bucket.write(json.loads(body)["$id"].removeprefix(f"{SITE}/"), body, HOUR)


def send_list(bucket):
    """Send the lists of places and organisations, with links to the places that have everything the map needs."""
    latest = {slug: bucket.read(f"place/{slug}/latest.json")[0] or {} for slug in places()}
    shown = {slug for slug, kinds in latest.items() if {"model", *BY_HAND} <= set(kinds)}
    bucket.write("places.geojson", every_place(shown), BRIEFLY)
    bucket.write("organisations.json", every_organisation(), BRIEFLY)
    bucket.write("renamed.json", renamed(), BRIEFLY)


def models(slug):
    """What `build` made, without the folders that are sent by hand."""
    return {
        name: path for name, path in files(BUILD / slug).items() if name.split("/")[0] not in (*BY_HAND.values(), "latest.json")
    }


def files(folder):
    return {path.relative_to(folder).as_posix(): path for path in sorted(folder.rglob("*")) if path.is_file()}


def send(bucket, slug, kind, found):
    """Send the files in one folder that are new or different, then tell the map there is a new version."""
    place = f"place/{slug}"
    there = bucket.names(f"{place}/{kind}/")
    tags = {name: hashlib.md5(squeezed(name, path.read_bytes())).hexdigest() for name, path in found.items()}
    wanted = [name for name, tag in tags.items() if there.get(f"{place}/{kind}/{name}") != tag]
    with ThreadPoolExecutor(16) as pool:
        list(pool.map(lambda name: bucket.write(f"{place}/{kind}/{name}", found[name].read_bytes(), HOUR), wanted))
    before, tag = bucket.read(f"{place}/latest.json")
    before = before or {}
    latest = {**before, kind: kind, "versions": {**before.get("versions", {}), kind: version(tags)}}
    if latest != before:
        bucket.write(f"{place}/latest.json", _json(latest), BRIEFLY, tag or NEW)
    print(f"{slug}: {kind} {latest['versions'][kind]}, {len(wanted)} of {len(found)} files sent")
    return latest


def version(tags):
    """A short name that is different whenever anything in the folder is."""
    return hashlib.sha256("".join(f"{name}\0{tag}\n" for name, tag in tags.items()).encode()).hexdigest()[:16]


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

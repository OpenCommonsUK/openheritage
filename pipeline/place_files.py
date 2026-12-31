"""One small file for each place, with all that its page says from the lists.

The lists have thousands of places in megabytes of JSON. When the site had to read them to show one place, whoever asked for
it waited. These are at place/<slug>/page.json, for places with and without a model. site/worker/place-file.js says what is in
them, and the site uses the lists for any that isn't there.
"""

import hashlib
import json
import subprocess
import tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from .place import ROOT
from .shapes import Problem

NAME = "place-files.json"  # the version of each file that has been sent, by place
MAKER = ROOT / "site" / "worker" / "place-files.mjs"


def made(lists):
    """The file of each place, by its id, from the lists by name as they are published."""
    with tempfile.TemporaryDirectory() as folder:
        for name, body in lists.items():
            (Path(folder) / name).write_bytes(body)
        done = subprocess.run(["node", str(MAKER), folder], capture_output=True, timeout=300)
    if done.returncode:
        raise Problem(f"The files of the places weren't made. {done.stderr.decode(errors='replace')[-1000:]}")
    return {json.loads(line)["place"]["id"]: line for line in done.stdout.splitlines()}


def forget(bucket, slugs):
    """Delete the files of places that aren't in the list any more, so that nobody is shown one. Do this before the list is sent."""
    before = bucket.read(NAME)[0] or {}
    for slug in sorted(before.keys() - set(slugs)):
        bucket.delete(address(slug))


def send(bucket, lists, cache):
    """Send the files that are new or different, and say how many."""
    before = bucket.read(NAME)[0] or {}
    files = made(lists)
    versions = {slug: hashlib.sha256(body).hexdigest()[:12] for slug, body in files.items()}
    if versions == before:
        return 0
    same = {slug: version for slug, version in versions.items() if before.get(slug) == version}
    # First without those that are about to change, so that they are all sent again if this is cut off
    bucket.write(NAME, _packed(same), cache)
    changed = [slug for slug in versions if slug not in same]
    with ThreadPoolExecutor(16) as pool:
        list(pool.map(lambda slug: bucket.write(address(slug), files[slug], cache), changed))
    bucket.write(NAME, _packed(versions), cache)
    return len(changed)


def address(slug):
    return f"place/{slug}/page.json"


def _packed(versions):
    return json.dumps(versions, separators=(",", ":")).encode()

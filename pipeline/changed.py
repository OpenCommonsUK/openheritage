"""Says what each place is made from, so that only what a change affects is built, checked and published.

A fingerprint is a short name that is different whenever anything behind it is. publish.py keeps the fingerprints that a
place was made from beside it on the public map, so a place is out of date when the ones worked out from the files here are
different. That stays true however many merges there were in between, and whichever of their runs failed. Each place has:

    model       its models and data files. They are quick to build, so the code that builds them counts
    landscape   its ground, trees and water. They take a long time, so only what somebody wrote about the place counts
    photo       its photographs, in the same way
    checked     all that the check reads, to see which places a pull request could break

The code that makes landscapes and photographs has fingerprints of its own, from `tools`. When that changes, no place is
made again by itself, but publishing says which were made by older code.
"""

import hashlib
import json
import re
import subprocess
import sys
import tempfile
from functools import cache
from pathlib import Path

from .place import PLACES, ROOT, SHARED, Place, history_corrections, organisations, places, shared_sources
from .scene import TOWN
from .uses import code, files_in, named, shared, words

HERE = Path(__file__).parent
LANDSCAPE = HERE / "landscape"
NOT_MADE_WITH = {"compare.py", "measure.py", "photos.py"}  # in LANDSCAPE, but no landscape is made with these
MADE_WITH = (HERE / "geo.py", HERE / "scene.py", HERE / "survey_shapes.py", ROOT / "requirements-landscape.txt")
# In place.json, and nothing to do with the ground, trees or water
NOT_IN_LANDSCAPE = {"$schema", "format", "view", "guide", "materials", "photos"}
MAP = ("site/public/index.html", "site/public/lib")  # what the map of every place starts from. `map_code` finds the rest
OPENS = ("pipeline/opens.py", "pipeline/camera.py")  # what opens it to see that it is still drawn
SITE_FILE = re.compile(r"[\w-]+\.(?:js|css)\b")
PLANTS = "data/models/shared/plants"
SAMPLE = 5  # places to open when something that every map is drawn with is different
SHARE = 600  # seconds of work that are worth a computer of their own, which does four places at once
MOST_SHARES = 10


# Fingerprints


def model(slug, grown=()):
    """What a place's models and data files are made from: everything that `build` reads, and the code it uses.

    `grown` names the plants in its landscape, which only publish.py knows.
    """
    place = Place(PLACES / slug)
    known, used = shared_sources(), [source["name"] for source in _sources(place)]
    return fingerprint(
        code("build.py"),
        _libraries(),
        [path for path in files_in(place.folder) if path.suffix != ".md"],
        sorted(shared(slug, grown)),
        place.facts,
        [organisations().get(name) for name in place.facts["properties"]["organisations"]],
        [known.get(name) for name in used],
        history_corrections(slug),
    )


def _libraries():
    """The versions of what the build uses. The programs that only run the tests are left out."""
    lines = (ROOT / "requirements.txt").read_text(encoding="utf-8").splitlines()
    return sorted(line for line in lines if line and not line.startswith(("#", "pytest")))


def landscape(slug):
    """What somebody wrote that a place's ground, trees and water come from. The words about its buildings aren't in it."""
    place = Place(PLACES / slug)
    settings = {name: value for name, value in place.settings.items() if name not in NOT_IN_LANDSCAPE}
    gardens = files_in(place.folder / "gardens")
    mapped = {thing["id"]: thing["properties"].get("osm") for thing in place.guide}
    walks = []  # each has a file that says where it is and where its line is from
    if place.settings.get("walks"):
        walks = [place.facts["properties"]["name"], [s for s in place.package["sources"] if s["name"] == "openstreetmap"]]
    return fingerprint(
        settings,
        place.facts["properties"]["country"],
        gardens,
        [mapped.get(path.stem) for path in gardens],
        [path for name in ("buildings", "barriers", "rocks", "woods") if (path := place.folder / f"{name}.geojson").exists()],
        [_footprint(building) for building in place.buildings],
        [building.shape for building in place.buildings if building.shape and not building.former],
        *([place.ground_photo] if place.ground_photo else []),
        *([path] if (path := place.folder / "trees.csv").exists() else []),
        walks,
    )


def photo(slug):
    """Which photographs a place shows, and how large. What is said about them is with the models."""
    place = Place(PLACES / slug)
    rows = [(name, row["width"], row["height"]) for name, row in place.photos.items()]
    return fingerprint(rows, [(row["photo"], row["width"], row["height"]) for row in place.wildlife])


def checked(slug):
    """Everything that `check` and `build` read about a place."""
    files = [*code("check.py", "osm.py"), *schemas(), ROOT / "site/public/js/paint.js"]
    return fingerprint(_model(slug), files, files_in(PLACES / slug))


def _model(slug):
    try:
        return model(slug)
    except (ValueError, KeyError, TypeError, AttributeError, OSError) as error:  # a file is broken, which the check explains
        return repr(error)


def schemas():
    """The schemas that a place's files can be checked with. Others are for what we publish, or for lists about every place."""
    others = ("published-", *(f"{name}.schema" for name in ("contributors", "history", "organisations", "places", "sources")))
    return [path for path in sorted((ROOT / "schemas").rglob("*.json")) if not path.name.startswith(others)]


def landscape_code():
    """The files in pipeline/landscape that landscapes are made with."""
    return [path for path in sorted(LANDSCAPE.glob("*.py")) if path.name not in NOT_MADE_WITH]


@cache
def tools(kind, slug=None):
    """The code that makes landscapes, or photographs, and the plants that the code names, or the place if there is one."""
    if kind == "photo":
        return fingerprint([LANDSCAPE / "photos.py"])
    made_with = landscape_code()
    names = words(*made_with) | (words(*files_in(PLACES / slug)) if slug else set())
    return fingerprint(made_with, MADE_WITH, named("plants", names))


WRITTEN = {"landscape": landscape, "photo": photo}


def fingerprint(*parts):
    """One short name for files and facts. A file counts by its name and what is in it."""
    return hashlib.sha256(json.dumps(_plain(parts), sort_keys=True).encode()).hexdigest()[:16]


def _plain(value):
    if isinstance(value, Path):
        about = value.stat()
        return [value.relative_to(ROOT).as_posix(), _inside(value, about.st_size, about.st_mtime_ns)]
    if isinstance(value, (list, tuple)):
        return [_plain(each) for each in value]
    return value


@cache
def _inside(path, size, time):
    """What is in a file, as a short name. Many places share the same files, so each is read only once."""
    return hashlib.sha256(path.read_bytes()).hexdigest()


def _sources(place):
    return json.loads((place.folder / "datapackage.json").read_text(encoding="utf-8"))["sources"]


def _footprint(building):
    """What the landscape uses of a building's file: where it stands and its ids."""
    drawn = {key: value for key, value in building.model.items() if key != "parts"}
    parts = [{key: part[key] for key in ("id", "osm", "where", "end_date") if key in part} for part in building.parts.values()]
    if building.former:
        drawn = parts = None
    return [building.id, building.ids, building.outlines, building.tags.get("ele"), building.feature["geometry"], drawn, parts]


# What a pull request changes


def fingerprints():
    """Everything that says what the check, and a try at making a landscape, would come out as."""
    return {
        "places": {slug: checked(slug) for slug in places()},
        "models": {slug: _model(slug) for slug in places()},
        "tools": {kind: tools(kind) for kind in WRITTEN},
    }


def map_code():
    """The files that the map is drawn with, from its page on: every script and style that one of them has the name of.

    So it leaves out those that only the other pages of the site use, such as page.css.
    """
    known = {path.name: path for folder in ("js", "css") for path in (ROOT / "site/public" / folder).iterdir()}
    found, waiting = set(), [ROOT / "site/public/index.html"]
    while waiting:
        for name in SITE_FILE.findall(waiting.pop().read_text(encoding="utf-8")):
            if name in known and known[name] not in found:
                found.add(known[name])
                waiting.append(known[name])
    return sorted(path.relative_to(ROOT).as_posix() for path in found)


def since(revision):
    """What to check again after the changes since a git revision, by working out its fingerprints too."""
    now = fingerprints()
    before = _at(revision)

    def different(*paths, only="ACDMRT"):
        return _git("diff", "--name-only", f"--diff-filter={only}", revision, "HEAD", "--", *paths).splitlines()

    files = different(PLACES.relative_to(ROOT).as_posix())
    own = {Path(name).relative_to(PLACES.relative_to(ROOT)).parts[0] for name in files} & set(places())
    slugs = [slug for slug, each in now["places"].items() if before["places"].get(slug) != each]
    site = bool(different(*MAP, *OPENS, *map_code()))
    models = [slug for slug, each in now["models"].items() if before.get("models", {}).get(slug) != each]
    every = site or different(PLANTS, only="CDMRT")  # any landscape can have a plant, but nothing draws one that is new
    return {
        "own": [slug for slug in slugs if slug in own],  # its own files are different, so its ids need looking up again
        "others": [slug for slug in slugs if slug not in own],  # something that it shares is different
        "tools": [kind for kind in WRITTEN if before["tools"].get(kind) != now["tools"][kind]],
        "models": models,  # the others are only checked, because they would be built just as they were
        "maps": sorted(own | set(varied(places() if every else models))),
        "site": site,
    }


def _at(revision):
    """The fingerprints at a revision, worked out by its own code. None match if it is from before there were any."""
    with tempfile.TemporaryDirectory() as folder:
        there = Path(folder) / "before"
        _git("worktree", "add", "--detach", str(there), revision)
        try:
            command = [sys.executable, "-m", "pipeline", "changed"]
            done = subprocess.run(command, cwd=there, capture_output=True, text=True)
        finally:
            _git("worktree", "remove", "--force", str(there))
    return json.loads(done.stdout) if done.returncode == 0 else {"places": {}, "tools": {}}


def smallest():
    """The place whose landscape is quickest to make, to try the code on."""

    def area(slug):
        west, south, east, north = Place(PLACES / slug).settings["extent"]
        return (east - west) * (north - south)

    return min(places(), key=area, default="")


def varied(slugs, most=SAMPLE):
    """The place with the most to draw, and a few that add every other kind of thing the map can draw, or as many as fit."""
    left = {slug: _kinds(slug) for slug in sorted(slugs)}
    chosen, seen, best = [], set(), max(left, key=seconds, default=None)
    while best and len(chosen) < most:
        chosen.append(best)
        seen |= left.pop(best)
        more = [slug for slug in left if left[slug] - seen]
        best = max(more, key=lambda slug: (len(left[slug] - seen), -seconds(slug)), default=None)
    return sorted(chosen)


def _kinds(slug):
    """The kinds of thing that a place has, which are drawn in different ways."""
    place = Place(PLACES / slug)
    try:
        has = {
            "sea": "sea" in place.settings,
            "water": place.settings.get("water"),
            "walks": place.settings.get("walks"),
            "gardens": files_in(place.folder / "gardens"),
            "former buildings": any(building.former for building in place.buildings),
            "scans": any(building.scan for building in place.buildings),
            "rooms": any(building.rooms for building in place.buildings),
            "paving": any(building.lies_on_ground for building in place.buildings),
            "in a slope": any(building.holds_ground for building in place.buildings),
            "measured buildings": place.surveyed,
            "a town": place.walls > TOWN,
            "wildlife": place.wildlife,
            **{name: getattr(place, name) for name in ("barriers", "furniture", "rocks", "woods")},
        }
    except (ValueError, KeyError, TypeError, AttributeError, OSError):  # a file is broken, which the check explains
        return set()
    return {f"on {place.settings.get('crs')}", *(kind for kind, there in has.items() if there)}


def in_turn(slugs, most=MOST_SHARES):
    """These places in as many groups as there can be, for work that takes about as long for each."""
    return [slugs[first::most] for first in range(min(most, len(slugs)))]


def _git(*words):
    return subprocess.run(["git", *words], cwd=ROOT, check=True, capture_output=True, text=True).stdout.strip()


# Sharing out the work


def seconds(slug):
    """About how long a place takes to check and build, going by how long each kind of file took in all of them.

    What people drew by hand takes longest. A model from another program is large, but there is nothing to work out.
    """
    each = {".glb": 8, ".geojson": 170, ".scad": 170}  # seconds for a megabyte
    files = [path for path in files_in(PLACES / slug) if path.suffix in each]
    return 7 + sum(path.stat().st_size / 1e6 * (25 if path.name == "buildings.geojson" else each[path.suffix]) for path in files)


def shares(slugs, most=MOST_SHARES):
    """These places in groups that take about as long as each other, for different computers to do side by side."""
    if not slugs:
        return []
    count = min(most, len(slugs), 1 + int(sum(map(seconds, slugs)) // SHARE))
    groups = [[0, []] for _ in range(count)]
    for slug in sorted(slugs, key=lambda slug: (-seconds(slug), slug)):
        least = min(groups, key=lambda group: group[0])
        least[0] += seconds(slug)
        least[1].append(slug)
    return [sorted(group) for _, group in groups]

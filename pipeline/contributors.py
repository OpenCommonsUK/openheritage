"""Says who has added places to the site or changed it, for openheritage.uk/contributors.

It is worked out from the start each time the lists are sent, so nobody keeps it. GitHub knows who sent each pull request, and
git knows which of them added a place. A change is a pull request that was merged into main, whatever is in it, and it counts
for whoever sent it, also if an agent did the work. Only what GitHub shows everyone is used: a name there and its picture.
"""

import io
import json

from . import history
from .downloads import LICENCE, SITE, attribution, renamed, schema_link
from .place import PLACES, ROOT, place_list, places
from .shapes import Problem

NAME = "contributors.json"
FILES = "https://files.openheritage.uk"
PAGE = 100  # pull requests in one answer, which is the most that GitHub gives
SIZE = 96  # pixels, twice what the page shows
AGENTS = {"claude"}  # GitHub says that these are people. It knows its other bots


def contributors():
    """The list as it is published, and the pictures that go with it, by name."""
    merged = {pull["number"]: pull for pull in _merged()}
    places_of = {}
    for slug, number in _added().items():
        places_of.setdefault(number, []).append(slug)
    people, pictures = {}, {}
    for number, pull in sorted(merged.items(), key=lambda each: each[1]["merged_at"], reverse=True):
        who = pull["user"]
        if not who or who["type"] != "User" or who["login"].lower() in AGENTS:
            continue
        if who["login"] not in people:
            latest = pull["merged_at"][:10]
            about = {"name": who["login"], "url": who["html_url"], "places_added": [], "changes": 0, "latest": latest}
            people[who["login"]] = about
            if picture := _picture(who["avatar_url"]):
                name = f"contributor/{who['login'].lower()}.webp"
                pictures[name] = picture
                about["picture"] = f"{FILES}/{name}"
        person = people[who["login"]]
        person["changes"] += 1
        person["places_added"] += [_place(slug) for slug in places_of.get(number, [])]
    score = lambda person: (len(person["places_added"]), person["changes"])
    ranked = sorted(people.values(), key=score, reverse=True)
    scores = [score(person) for person in ranked]
    # Two people who have done the same have the same rank
    return published([{"rank": scores.index(score(person)) + 1, **person} for person in ranked]), pictures


def published(people):
    """The list, with what every one of our files says about itself."""
    whole = {
        **schema_link("contributors"),
        "url": f"{SITE}/contributors",
        "json_url": f"{SITE}/{NAME}",
        **LICENCE,
        "attribution": attribution(f"{SITE}/sources"),
        "contributors": people,
    }
    return json.dumps(whole, ensure_ascii=False, separators=(",", ":")).encode()


def _merged():
    """Every pull request that was merged into main."""
    page, found = 1, []
    while True:
        some = history._ask(f"pulls?state=closed&base=main&sort=created&direction=asc&per_page={PAGE}&page={page}")
        found += [pull for pull in some if pull["merged_at"]]
        if len(some) < PAGE:
            return found
        page += 1


def _added():
    """The number of the pull request that added each place that there is, by the place's id."""
    if history._git("rev-parse", "--is-shallow-repository") == "true":
        raise Problem("Knowing who added each place needs all of git's history. Get the rest with: git fetch --unshallow")
    now, there, added = json.loads(renamed()), set(places()), {}
    folder = PLACES.relative_to(ROOT).as_posix()
    options = (
        "--first-parent",
        "--diff-merges=first-parent",
        "--find-renames",
        "--diff-filter=A",
        "--name-only",
        "--format=%x00%s",
    )
    for commit in history._git("log", *options, "--", folder).split("\0")[1:]:
        title, *paths = commit.splitlines()
        number = next((int(number) for match in history.MERGED.finditer(title) for number in match.groups() if number), None)
        for path in paths:
            slug, _, rest = path.removeprefix(f"{folder}/").partition("/")
            slug = now.get(slug, slug)
            if number and rest == "place.json" and slug in there:
                added[slug] = number  # they come newest first, so a place that was taken out for a while keeps its first
    return added


def _place(slug):
    address = f"{SITE}/place/{slug}"
    return {"id": slug, "name": place_list()[slug]["properties"]["name"], "url": address, "json_url": f"{address}.json"}


def _picture(address):
    """A small copy of somebody's picture, so that GitHub isn't told who looks at the page. Nothing if it can't be had."""
    from PIL import Image

    try:
        with Image.open(io.BytesIO(history._get(address)), formats=("JPEG", "PNG", "WEBP", "GIF")) as image:
            small = image.convert("RGBA").resize((SIZE, SIZE), Image.Resampling.LANCZOS)
    except (OSError, ValueError) as error:
        print(f"{address} isn't on the contributors page. {error!r}", flush=True)
        return None
    kept = io.BytesIO()
    small.save(kept, "WEBP", quality=82, method=6)
    return kept.getvalue()

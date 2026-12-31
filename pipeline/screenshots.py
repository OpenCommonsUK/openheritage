"""Takes a screenshot of a whole place, one of each building drawn for it and one from each viewpoint, to show in a pull request."""

import re
from functools import partial

from .aside import aside
from .beside import _from_there
from .build import BUILD
from .camera import cut, pictures
from .place import PLACES, Place, is_viewpoint
from .shapes import Problem

SCREENSHOTS = BUILD / "screenshots"
WINDOW = 1280, 800  # smaller than for `beside`, because a place can have fifty buildings
SIZE = 1200, 675
WORDS = "pull-request.md"
OVERVIEW = "overview"
MESSAGE = "Screenshots for the pull request [skip ci]"


def screenshots(slug, names=()):
    """Take the pictures, or only those of the buildings named, and write the lines that show them all in a pull request.

    Returns where the lines are, and the pictures that were taken.
    """
    from PIL import Image

    place = Place(PLACES / slug)
    drawn = _drawn(place) | _viewpoints(place)
    if unknown := [name for name in names if name not in drawn]:
        raise Problem(f"There is no {', '.join(unknown)} drawn in {slug}. It has: {', '.join(sorted(drawn))}")
    folder = SCREENSHOTS / slug
    folder.mkdir(parents=True, exist_ok=True)
    wanted = [*names] if names and (folder / f"{OVERVIEW}.jpg").exists() else [OVERVIEW, *(names or drawn)]
    shots = [{} if name == OVERVIEW else drawn[name][1]() for name in wanted]
    taken = []
    for name, picture in zip(wanted, pictures(slug, shots, window=WINDOW), strict=True):
        taken.append(folder / f"{name}.jpg")
        cut(picture, *SIZE).resize(SIZE, Image.Resampling.LANCZOS).save(taken[-1], quality=82, optimize=True)
    here = [name for name in (OVERVIEW, *drawn) if (folder / f"{name}.jpg").exists()]
    titles = [f"The whole of {place.facts['properties']['name']}" if n == OVERVIEW else drawn[n][0] for n in here]
    (folder / WORDS).write_text(words(titles, [f"{name}.jpg" for name in here]), encoding="utf-8")
    return folder / WORDS, taken


def _drawn(place):
    """The name of each building, and what works out the shot that shows it."""
    found = [each for each in place.buildings if each.model and not each.former]
    return {each.slug: (each.tags["name"], partial(_shot, place, each)) for each in found}


def _viewpoints(place):
    found = {each["id"]: each["properties"] for each in place.guide if is_viewpoint(each["properties"])}
    return {name: (tags["name"], partial(dict, view=tags["view"])) for name, tags in found.items()}


def _shot(place, building):
    """A building that fills the picture, from a little above, on the side that its `view` shows. Without one, from the south."""
    from .review import middle

    _, reach, _ = middle(place, building)
    return {**_from_there(place, building, {}, WINDOW, building.tags.get("view")), "up": max(1.6, reach)}


def words(titles, addresses):
    """The pictures in Markdown: the whole place first, and then two buildings side by side in each row."""
    overview, *each = [
        f"![{_plain(title)}]({address})<br>{_plain(title)}" for title, address in zip(titles, addresses, strict=True)
    ]
    out = [overview, ""]
    if each:
        out += ["| Each building and viewpoint | |", "| --- | --- |"]
        out += [f"| {' | '.join((each[i : i + 2] + [''])[:2])} |" for i in range(0, len(each), 2)]
    return "\n".join(out).rstrip() + "\n"


def _plain(title):
    return re.sub(r"([\\\[\]|<>*_`])", r"\\\1", title)


def send(slug):
    """Put the pictures on GitHub, where a pull request can show them, without leaving them in the branch.

    A picture can only be dropped into a pull request in a web browser, so this puts them `aside`.
    """
    page = SCREENSHOTS / slug / WORDS
    if not page.exists():
        raise Problem(f"Take the pictures first, and look at them: python3 -m pipeline screenshots {slug}")
    text = page.read_text(encoding="utf-8")
    names = re.findall(r"\]\((?:https://[^)]*/)?([a-z0-9-]+\.jpg)\)", text)
    commit, repository = aside({name: page.parent / name for name in names}, MESSAGE)
    for name in names:
        text = re.sub(
            rf"\]\((?:https://[^)]*/)?{re.escape(name)}\)", f"](https://raw.githubusercontent.com/{repository}/{commit}/{name})", text
        )
    page.write_text(text, encoding="utf-8")
    return page

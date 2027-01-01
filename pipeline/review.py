"""Makes one page that helps somebody review a change to a place, with what needs looking at first.

For each building that changed, it says how closely the shape matches the laser survey, shows the model from where a
photographer stood beside the photograph, and lists what is guessed. The survey looks from above, so it can't tell a
building that faces the wrong way from one that doesn't. The pictures can.

The page is one file without any scripts. Beside it, `review.json` has the same findings as numbers and names of files,
for review_comment.py. Everything in it can come from a stranger, so nothing here is trusted: text is escaped, and
review_comment.py takes only what it knows.
"""

import base64
import html
import io
import json
import math
import re
import subprocess
import time
from concurrent.futures import ThreadPoolExecutor
from dataclasses import dataclass, field
from types import SimpleNamespace

import numpy as np

from .build import BUILD
from .markdown import as_html
from .place import PLACES, ROOT, SLUG, Place, places
from .preview import changed_buildings, find_browser, picture, preview
from .review_comment import WHY, comment, is_code
from .shapes import Problem

REVIEW = BUILD / "review"
PICTURES = 3  # photographs beside each building
EYE = 1.6  # metres from the ground to a camera
NEAREST, FURTHEST = 12, 400  # metres. A position on Commons is often ten metres out, which matters most close by
APART = 50  # degrees between photographs, so that they show different sides
PHOTO_TIME = 480  # seconds to spend on downloads in all, because Wikimedia lets nobody hurry
GROUND = 150  # metres round the buildings to get heights for
SQUARE = 500  # metres. The area is made of squares this wide, so that a small change needs no new download
WIDTH = 640  # pixels across a picture in the page
OPEN = re.compile(r"https://[^\s\"<>]+")
BASES = (
    ("guess", "Guessed"),
    ("typical", "Taken as usual for its kind"),
    ("photographs", "From photographs"),
    ("recorded", "Written down somewhere"),
    ("measured", "Measured"),
)
NEEDS_NONE = {
    "name",
    "group",
    "building",
    "osm",
    "openmap_local",
    "listing",
    "wikidata",
    "ele",
    "how",
    "evidence",
    "events",
    "photos",
    "view",
    "ground_view",
}
KINDS = (
    ("photos.csv", "the photographs"),
    ("wildlife.csv", "the wildlife"),
    ("trees.csv", "the list of trees"),
    ("gardens/", "a garden"),
    ("rocks.geojson", "the rocks"),
    ("woods.geojson", "the woods"),
    ("buildings.geojson", "the buildings measured by laser"),
    ("barriers.geojson", "the walls and hedges measured by laser"),
    ("furniture.geojson", "benches, gates and signs"),
    ("place.json", "the settings of the place"),
    ("datapackage.json", "the sources"),
)


@dataclass
class Shot:
    """A photograph, and the model from the same spot if anybody knows where that was."""

    row: dict
    away: float | None = None  # metres from the camera to the building
    side: str = ""  # where the camera was, such as north-east
    photo: str = ""  # both pictures, as addresses that hold them
    model: str = ""


@dataclass
class Seen:
    """What was found out about one building."""

    building: object
    survey: object = None  # what compare.py says, or None if there is no survey
    shots: list = field(default_factory=list)
    sides: str = ""  # the picture from four sides
    problem: str = ""  # why it couldn't be drawn

    @property
    def status(self):
        if self.problem:
            return "failed"
        if self.survey is None:
            return "none"
        if self.survey.bare:
            return "bare"
        return "unknown" if not self.survey.told else "good" if self.survey.good else "bad"

    @property
    def paired(self):
        return [shot for shot in self.shots if shot.photo and shot.model]

    @property
    def why(self):
        """What a person has to look at, as keys of WHY."""
        tags, found = self.building.tags, []
        if self.problem:
            return ["failed"]
        if self.building.former:  # nothing can check these but old pictures and what was written
            return [] if self.building.guessed else ["neat"]
        if self.survey and self.survey.backwards:
            found.append("backwards")
        elif self.status == "bad":
            found.append("wrong")
        elif self.status == "bare":
            found.append("bare")
        elif self.status == "good" and self.survey.symmetrical:
            found.append("facing")
        if not self.shots:
            found.append("unseen")
        elif self.status in ("none", "unknown"):
            found.append("by_eye")
        if self.status == "none":
            if tags.get("evidence", {}).get("heights", {}).get("basis") == "measured":
                found.append("claims")
            if not self.building.guessed:
                found.append("neat")
        return found


@dataclass
class Report:
    place: Place
    survey: str = "read"  # or "none" if there isn't one, or "failed" if it couldn't be fetched
    seen: list = field(default_factory=list)
    guide: list = field(default_factory=list)  # changed things in the guide
    gone: list = field(default_factory=list)  # names of building files that were taken away
    other: list = field(default_factory=list)  # what else changed, in words
    missing: int = 0  # photographs that wouldn't download


def review(base):
    """Write the page and its findings for everything that has changed since a git revision. Returns the page and a summary."""
    names = _git("diff", "--name-only", f"{base}...HEAD").splitlines()
    wanted = {}
    for slug, name in changed_buildings(base):
        wanted.setdefault(slug, []).append(name)
    for name in names:
        parts = name.split("/")
        if name.startswith("data/models/places/") and len(parts) > 4 and parts[3] in places():
            wanted.setdefault(parts[3], [])
    REVIEW.mkdir(parents=True, exist_ok=True)
    until = time.monotonic() + PHOTO_TIME
    reports = [_place(slug, wanted[slug], names, base, until) for slug in sorted(wanted)]
    code = [name for name in names if is_code(name)]
    facts = _facts(reports)
    (REVIEW / "review.json").write_text(json.dumps(facts, indent=1), encoding="utf-8")
    page = REVIEW / "report.html"
    page.write_text(_page(reports, facts, code), encoding="utf-8")
    summary = comment(facts, code=bool(code))
    (REVIEW / "summary.md").write_text(summary, encoding="utf-8")
    return page, summary


def _place(slug, wanted, names, base, until):
    print(f"{slug}: {len(wanted)} buildings", flush=True)
    place = Place(PLACES / slug)
    here = f"data/models/places/{slug}/"
    changed = [name.removeprefix(here) for name in names if name.startswith(here)]
    report = Report(place)
    report.gone = sorted(
        {name.rsplit(".", 1)[0] for name in changed if name.startswith(("buildings/", "former/")) and name.endswith(".geojson")}
        - {f"{'former' if b.former else 'buildings'}/{b.slug}" for b in place.buildings}
    )
    report.other = [words for start, words in KINDS if any(name.startswith(start) for name in changed)]
    if "guide.geojson" in changed:
        report.guide = _changed_guide(place, base)
    buildings = [b for b in place.buildings if b.id in wanted and b.model]
    if not buildings:
        return report
    heights, report.survey = _heights(place, [b for b in buildings if not b.former])
    browser = find_browser()
    with ThreadPoolExecutor(3) as pool:  # each spends its time waiting for OpenSCAD and a browser
        report.seen = list(pool.map(lambda each: _building(place, each, heights, report.survey == "read", browser), buildings))
    order = [*WHY, None]
    report.seen.sort(key=lambda each: order.index(next(iter(each.why), None)))  # what needs looking at comes first
    report.missing = _add_photographs(place, report.seen, until)
    return report


def _changed_guide(place, base):
    try:
        before = json.loads(_git("show", f"{base}:data/models/places/{place.slug}/guide.geojson"))["features"]
    except (subprocess.CalledProcessError, ValueError, KeyError):
        before = []
    return [each for each in place.guide if each not in before]


# The survey


def _heights(place, buildings):
    """The heights around some buildings, and whether there is a survey of them: read, none or failed."""
    from .landscape import DOWNLOADS, fetch
    from .landscape.measure import Heights

    if not buildings:
        return None, "none"
    job = _near(place, buildings, DOWNLOADS)
    if place.grid.crs == "EPSG:27700" and job.country == "England" and "laser" not in job.settings:
        return None, "none"
    try:
        fetch.survey(job, points=False)
        heights = Heights(job)
    except Exception as error:  # so many services, each with its own way to fail, and the rest is still worth having
        print(f"  the survey couldn't be read: {type(error).__name__}: {error}", flush=True)
        return None, "failed"
    return (heights, "read") if heights.measured else (None, "none")


def _near(place, buildings, downloads):
    """What fetch.py needs to know to get only the heights near these buildings."""
    at = np.array([place.grid.to_grid(b.anchor) for b in buildings])
    whole, core = np.array(place.settings["extent"]), np.array(place.settings.get("core", place.settings["extent"]))
    low = np.maximum(np.floor((at.min(0) - GROUND) / SQUARE) * SQUARE, whole[:2])
    high = np.minimum(np.ceil((at.max(0) + GROUND) / SQUARE) * SQUARE, whole[2:])
    if (low >= high).any():
        raise Problem("The buildings are outside the area in place.json")
    area = tuple(int(edge) for edge in (*low, *high))
    settings = {**place.settings, "extent": area}
    fine = tuple(int(edge) for edge in (*np.maximum(low, core[:2]), *np.minimum(high, core[2:])))
    if fine[0] >= fine[2] or fine[1] >= fine[3]:  # none of them is in the core, so there is no finer survey to get
        fine = area
        settings["laser"] = {name: year for name, year in settings.get("laser", {}).items() if name != "fine"}
        if not settings["laser"]:
            del settings["laser"]
    folder = downloads / "review" / f"{place.slug}-{'-'.join(map(str, area))}"
    folder.mkdir(parents=True, exist_ok=True)
    country = place.facts["properties"]["country"]
    return SimpleNamespace(
        place=place, settings=settings, extent=area, core=fine, country=country, grid=place.grid, downloads=folder
    )


# Pictures


def _building(place, building, heights, surveyed, browser):
    from .landscape import compare

    seen = Seen(building)
    try:
        if surveyed and not building.former:
            seen.survey = compare.building(place, building, heights)
        centre, reach, _ = middle(place, building)
        seen.shots, spots = _choose(place, building, centre, reach, heights)
        page = preview(place, building, seen_from=spots)
        if browser:
            seen.sides = _webp(picture(page, browser), 2 * WIDTH)
            for number, shot in enumerate(shot for shot in seen.shots if shot.away is not None):
                shot.model = _webp(picture(page, browser, number, _size(shot.row)))
    except (Problem, RuntimeError, subprocess.SubprocessError) as problem:
        seen.problem = str(problem)
    print(f"  {building.id}: {seen.status}", flush=True)
    return seen


def middle(place, building):
    """The middle of a building on the grid, how far it reaches from there, and the heights of its bottom and top."""
    from .scene import Scene

    scene = Scene(place)
    for osm in building.outlines if building.on_top else ():
        if osm in place.surveyed:
            scene.surveyed(osm)
    scene.building(building, building.shown)
    corners = scene.mesh.arrays()[0].reshape(-1, 3)
    if not len(corners):
        raise Problem("The shape is empty")
    low, high = corners.min(0), corners.max(0)
    return (low + high)[:2] / 2 + scene.origin, float(np.linalg.norm(high - low) / 2), (float(low[2]), float(high[2]))


def _choose(place, building, middle, reach, heights):
    """The photographs that say most about a building, and where each of their cameras stood.

    The best are taken from a few times as far away as the building is wide, and from different sides.
    """
    listed = [place.photos[name] for name in building.tags.get("photos", []) if name in place.photos]
    placed = []
    for row in listed:
        if not row.get("longitude") or not row.get("latitude") or building.former:
            continue
        x, y = place.grid.to_grid((float(row["longitude"]), float(row["latitude"])))
        east, north = x - middle[0], y - middle[1]
        away = math.hypot(east, north)
        if max(NEAREST, reach) <= away <= FURTHEST:
            placed.append(
                (abs(math.log(away / max(3 * reach, 25))), away, math.degrees(math.atan2(east, north)) % 360, row, (x, y))
            )
    placed.sort(key=lambda each: each[0])
    chosen = []
    for each in placed:
        if len(chosen) < PICTURES and all(abs((each[2] - other[2] + 180) % 360 - 180) >= APART for other in chosen):
            chosen.append(each)
    if len(chosen) < 2:  # two from one side are still better than one
        chosen += [each for each in placed if each not in chosen][: 2 - len(chosen)]
    shots = [Shot(row, away, _compass(bearing)) for _, away, bearing, row, _ in chosen]
    if not shots:  # nobody knows where they were taken, so they go beside the picture from four sides
        shots = [Shot(row) for row in listed[:PICTURES]]
    return shots, [(x, y, _eye(place, building, heights, x, y)) for *_, (x, y) in chosen]


def _eye(place, building, heights, x, y):
    """How high a camera was, as far as anybody can tell."""
    from shapely.geometry import Point, box

    ground = building.tags["ele"]
    if heights is not None:
        west, south, east, north = heights.levels[-1][2]
        if west < x < east and south < y < north:
            ground = float(heights.around(box(*Point(x, y).buffer(2).bounds))([x], [y])[0][0])
    return ground + EYE


def _compass(bearing):
    names = ("north", "north-east", "east", "south-east", "south", "south-west", "west", "north-west")
    return names[round(bearing / 45) % 8]


def _size(row):
    """The size to draw the model at, so that it has the shape of the photograph."""
    width, height = int(row["width"]), int(row["height"])
    scale = 960 / max(width, height)
    return max(round(width * scale), 320), max(round(height * scale), 320)


def _add_photographs(place, seen, until):
    """Get each photograph that was chosen, from openheritage.uk if it is there and from Wikimedia Commons if not.

    Returns how many are missing. There is a limit to the time, because a report without a photograph links to it.
    """
    from .landscape import photos

    wanted = {shot.row["id"] for each in seen for shot in each.shots if re.fullmatch(r"commons-\d+", shot.row["id"])}
    folder, job = REVIEW / "photos", SimpleNamespace(place=place)
    folder.mkdir(parents=True, exist_ok=True)
    left = []
    for name in sorted(wanted):
        path = folder / f"{name}.webp"
        if not path.exists():
            data = photos._published(job, name)
            path.write_bytes(data) if data else left.append(name)
    try:
        rows = {name: place.photos[name] for name in left}
        for name, data in photos.from_commons(rows, patience=until - time.monotonic(), longest=60) if rows else ():
            (folder / f"{name}.webp").write_bytes(data)
    except (OSError, ValueError) as error:
        print(f"  Wikimedia Commons didn't answer: {error}", flush=True)
    for shot in (shot for each in seen for shot in each.shots):
        path = folder / f"{shot.row['id']}.webp"
        if shot.row["id"] in wanted and path.exists():
            try:
                shot.photo = _webp(path)
            except OSError:  # not a picture
                path.unlink()
    return len({shot.row["id"] for each in seen for shot in each.shots if not shot.photo})


def _webp(path, width=WIDTH):
    """A picture as an address that holds the whole of it."""
    from PIL import Image

    file = io.BytesIO()
    with Image.open(path) as opened:
        opened = opened.convert("RGB")
        opened.thumbnail((width, width))
        opened.save(file, "WEBP", quality=78)
    return "data:image/webp;base64," + base64.b64encode(file.getvalue()).decode()


# What was found


def _facts(reports):
    """The findings as numbers, words that review_comment.py knows, and names of files."""
    first = [
        {"why": why, "place": report.place.slug, "name": each.building.id}
        for why in WHY
        for report in reports
        for each in report.seen
        if why in each.why
    ]
    first += [
        {"why": "gone", "place": report.place.slug, "name": name.split("/")[1]}
        for report in reports
        for name in report.gone
        if SLUG.fullmatch(name.split("/")[1])
    ]
    return {
        "first": first,
        "places": [
            {
                "id": report.place.slug,
                "survey": report.survey,
                "missing": report.missing,
                "guide": len(report.guide),
                "buildings": [
                    {
                        "name": each.building.id,
                        "status": each.status,
                        "near": round(100 * each.survey.near) if each.survey and each.survey.told else None,
                        "former": each.building.former,
                        "pairs": len(each.paired),
                        "guesses": len(each.building.guessed),
                    }
                    for each in report.seen
                ],
            }
            for report in reports
        ],
    }


# The page

STYLE = """
body { font: 16px/1.5 system-ui, sans-serif; color: #1d2520; background: #fff; max-width: 1100px; margin: 0 auto; padding: 16px }
h1 { font-size: 1.6rem } h2 { margin-top: 2.5rem } h3 { margin: 2.5rem 0 .25rem; padding-top: 1rem; border-top: 1px solid #ccd3ce }
.first { background: #fff6dd; border-left: 4px solid #c98a00; padding: 4px 18px }
.pair { display: grid; grid-template-columns: 1fr 1fr; gap: 8px; margin: 12px 0 } .pair img { width: 100%; display: block }
figure { margin: 0 } figcaption { font-size: .85rem; color: #4c5750 } .sides { max-width: 100% }
.good { color: #1b6e3c } .bad, .failed { color: #a61b1b } .unknown, .bare { color: #7a5600 }
dt { font-weight: 600 } dd { margin: 0 0 6px } ul { padding-left: 1.2em } a { color: #1a5a96 }
@media (max-width: 600px) { .pair { grid-template-columns: 1fr } }
"""


def _page(reports, facts, code):
    names = {(report.place.slug, each.building.id): each.building.tags["name"] for report in reports for each in report.seen}
    title = " and ".join(report.place.facts["properties"]["name"] for report in reports) or "No place has changed"
    out = [
        '<!doctype html><html lang="en-GB"><meta charset="utf-8"><meta name="viewport" content="width=device-width">',
        "<meta http-equiv=\"Content-Security-Policy\" content=\"default-src 'none'; img-src data:; style-src 'unsafe-inline'\">",
        f"<title>Review: {_text(title)}</title><style>{STYLE}</style><h1>Review: {_text(title)}</h1>",
        '<div class="first"><h2 style="margin-top:.5rem">Look at these first</h2><ul>',
    ]
    if code:
        out.append(f"<li>{WHY['code']}: {', '.join(map(_text, code[:12]))}{' and more' if len(code) > 12 else ''}</li>")
    for why, words in WHY.items():
        links = [
            f'<a href="#{_text(each["place"])}-{_text(each["name"])}">{_text(names[each["place"], each["name"]])}</a>'
            if (each["place"], each["name"]) in names
            else _text(each["name"])
            for each in facts["first"]
            if each["why"] == why
        ]
        if links:
            out.append(f"<li>{words}: {', '.join(links)}</li>")
    if not facts["first"] and not code:
        out.append("<li>Nothing stands out. Look through the pictures below</li>")
    out.append("</ul></div>")
    for report in reports:
        out += _place_page(report)
    return "\n".join(out)


def _place_page(report):
    yield f"<h2>{_text(report.place.facts['properties']['name'])}</h2>"
    if any(not each.building.former for each in report.seen):
        if report.survey == "none":
            yield "<p><strong>There is no laser survey of these buildings</strong>, so only photographs can check them.</p>"
        if report.survey == "failed":
            yield "<p><strong>The laser survey couldn't be fetched this time.</strong> Run the report again to compare with it.</p>"
    if report.missing:
        yield f"<p>Photographs that couldn't be fetched in time: {report.missing}. Each has a link instead.</p>"
    for each in report.seen:
        yield from _building_page(report, each)
    if report.guide:
        yield "<h3>In the guide</h3><dl>"
        for feature in report.guide:
            tags = feature["properties"]
            how = f"<p>{as_html(report.place, tags['how'])}</p>" if "how" in tags else ""
            yield f"<dt>{_text(tags['name'])}</dt><dd>{_text(tags['description'])}{how}{_known(report.place, tags)}</dd>"
        yield "</dl>"
    if report.other:
        yield f"<p>Also changed, and not checked here: {', '.join(report.other)}.</p>"
    if report.gone:
        yield f"<p>Taken away: {', '.join(map(_text, report.gone))}.</p>"


def _building_page(report, each):
    building, tags = each.building, each.building.tags
    yield f'<h3 id="{_text(report.place.slug)}-{_text(building.id)}">{_text(tags["name"])}</h3>'
    if each.problem:
        yield f'<p class="failed">It couldn\'t be drawn: {_text(each.problem)}</p>'
        return
    if building.former:
        yield "<p>This building has gone, so no survey can check it.</p>"
    elif each.survey:
        yield f'<p class="{each.status}">{_text(each.survey)}</p>'
    for shot in each.shots:
        if shot.away is None:
            continue
        seen = f"The model from about the same spot, {shot.away:.0f} m to the {shot.side}, without trees or hills"
        yield f'<div class="pair">{_photo(shot)}<figure><img src="{shot.model}" alt=""><figcaption>{seen}</figcaption></figure></div>'
    if loose := [shot for shot in each.shots if shot.away is None]:
        yield "<p>Nobody has said where these were taken, so find the side that each one shows in the pictures below.</p>"
        yield f'<div class="pair">{"".join(map(_photo, loose))}</div>'
    if not each.shots:
        yield "<p><strong>No photograph of it is listed</strong>, so there is nothing to hold beside the model.</p>"
    if each.sides:
        yield f'<figure><img class="sides" src="{each.sides}" alt=""><figcaption>Front, back, corner and above</figcaption></figure>'
    yield f"<p>{as_html(report.place, tags['how'])}</p>{_known(report.place, tags)}"
    for part in building.parts.values():
        if part.get("evidence"):
            yield f"<p>{_text(part['name'])}:</p>{_known(report.place, part)}"


def _photo(shot):
    row = shot.row
    image = f'<img src="{shot.photo}" alt="">' if shot.photo else "<p>The photograph couldn't be fetched.</p>"
    title = _text(row["title"])
    if OPEN.fullmatch(row["source"]):
        title = f'<a href="{_text(row["source"])}">{title}</a>'
    year = f", {_text(row['year'])}" if row["year"] else ""
    return f"<figure>{image}<figcaption>{title}, by {_text(row['creator'])}{year}, {_text(row['license'])}</figcaption></figure>"


def _known(place, tags):
    """How each thing is known, beginning with the guesses, and what nothing is said about."""
    lines = []
    for basis, words in BASES:
        found = [
            _text(what.replace("_", " ").replace(":", " "))
            + (f" ({as_html(place, evidence['note'].rstrip('.'))})" if evidence.get("note") else "")
            for what, evidence in tags.get("evidence", {}).items()
            if evidence["basis"] == basis
        ]
        if found:
            lines.append(f"<li><strong>{words}:</strong> {'; '.join(found)}</li>")
    if bare := [
        what for what in tags if what not in NEEDS_NONE | {"id", "where", "end"} and what not in tags.get("evidence", {})
    ]:
        lines.append(f"<li><strong>No evidence given:</strong> {_text(', '.join(bare))}</li>")
    return f"<ul>{''.join(lines)}</ul>" if lines else ""


def _text(value):
    return html.escape(str(value), quote=True)


def _git(*command):
    return subprocess.run(["git", *command], capture_output=True, text=True, check=True, cwd=ROOT).stdout

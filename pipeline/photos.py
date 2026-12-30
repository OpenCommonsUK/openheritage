"""Chooses photographs of a place from Wikimedia Commons, and writes them in its photos.csv. Nothing is downloaded.

The ones that openheritage.uk has already come first, because there are copies of them, which take no time to fetch. It has two
sets. data/photos.csv lists those that the pages show, and somebody has looked at each. The other is for whoever draws a place.
It has those and up to about 60 more, chosen by a program. files.openheritage.uk/place/<place>/photo/photos.csv lists them.
A place with enough of those needs no others.

Wikimedia lets nobody fetch more than a few pictures a minute, so the others are chosen first, from what is known about each
one: where it was taken, how large it is, what it is called and what it shows. QLever, a public copy of that at the
University of Freiburg, answers for a whole place at once. Wikimedia itself is only asked about the few that are chosen,
for their licences and the names to credit.
"""

import collections
import csv
import html
import io
import json
import math
import re
import time
import urllib.error
import urllib.parse
import urllib.request
from datetime import date

from .identifiers import as_tags
from .list_photos import PHOTOS
from .place import DATA, place_list, read, rows
from .shapes import Problem
from .tidy import text_of

# How many to choose. A place can have its own number, as `photos.most` in its place.json.
USUAL = 12
MANY = 40
WELL_KNOWN = 400  # a place that this many photographs are named after gets MANY

LARGEST = 960  # pixels along the longer side of our copy, as in landscape/photos.py
SMALLEST = 640  # a photograph smaller than this isn't worth showing
NEAR = (300, 1000, 3000)  # metres to look within. The next is only tried if there weren't enough
AT_ONCE = 50  # files that Wikimedia describes in one answer
SAME_SPOT = 10  # metres

QLEVER = "https://qlever.dev/api/wikimedia-commons"
COMMONS = "https://commons.wikimedia.org/w/api.php"
FILES = "https://files.openheritage.uk"
STOCK = FILES + "/place/{}/photo/photos.csv"  # all that we have of a place, for whoever draws it
AGENT = "openheritage-photos/1.0 (https://openheritage.uk)"  # Wikimedia is stricter with a program that gives no contact
CUT_OFF = (urllib.error.URLError, TimeoutError, ConnectionError)
LONGEST_WAIT = 300  # seconds

COLUMNS = ("id", "title", "creator", "year", "license", "source", "width", "height", "longitude", "latitude")
EXAMPLE = DATA / "models/places/clumber-park/datapackage.json"  # the one that describes the columns
SOURCE = {"name": "wikimedia-commons", "used_for": "Photographs, and what buildings look like"}

# What the camera, the site or the file says, and not the photographer.
NOT_A_TITLE = re.compile(r"\s*(-\s*geograph(\.org\.uk)?\s*-\s*\d+|\(geograph\s*\d+\)|-\s*geograph-\d+|-\s*panoramio)", re.I)
# Few of these help anyone draw the outside or show a visitor the place, so others go first.
LESS_USEFUL = re.compile(
    r"\b(interior|inside|indoors|ceiling|floor|staircase|stairs|corridor|hearth|fireplace|pulpit|font|altar|organ|pews?|nave"
    r"|chancel|aisle|vestry|kitchen|stained|glass|roll of honour|plaque|memorial|monument to|graves?|gravestones?|headstones?"
    r"|tomb of|sign|signs|notice|board|map|plan|postcard|poster|book|cars?|bus|locomotive|bentley|rolls|festival|concert|wedding"
    r"|re-?enactment|detail|close-?up|bench ?mark)\b",
    re.I,
)
COMMON_WORDS = {"the", "and", "with", "near", "from", "for"}
LICENCES = (
    (re.compile(r"cc[ -](by(?:-sa)?)[ -]([1-4]\.\d)\b.*", re.I), lambda m: f"CC-{m[1].upper()}-{m[2]}"),
    (re.compile(r"cc0\b.*|cc-zero", re.I), lambda m: "CC0-1.0"),
    (re.compile(r"ogl(?: v?|-uk-| )?([123])(?:\.0)?", re.I), lambda m: f"OGL-UK-{m[1]}.0"),
    (re.compile(r"public domain|pd\b.*|no restrictions", re.I), lambda m: "LicenseRef-public-domain"),
)

QUERY = """PREFIX wd: <http://www.wikidata.org/entity/> PREFIX wdt: <http://www.wikidata.org/prop/direct/>
PREFIX schema: <http://schema.org/> PREFIX geo: <http://www.opengis.net/ont/geosparql#>
PREFIX near: <https://qlever.cs.uni-freiburg.de/spatialSearch/>
SELECT ?file ?at ?width ?height ?address ?shows ?praised WHERE {
  { VALUES ?middle { "POINT(%(longitude)s %(latitude)s)"^^geo:wktLiteral }
    SERVICE near: {
      _:how near:algorithm near:s2 ; near:left ?middle ; near:right ?at ; near:maxDistance %(metres)d ; near:payload near:all .
      { ?file wdt:P1259 ?at . ?file schema:width ?width . ?file schema:height ?height . ?file schema:contentUrl ?address .
        OPTIONAL { ?file wdt:P6731 ?praised } }
    } }%(depicting)s
}"""
DEPICTING = """
  UNION
  { ?file wdt:P180 wd:%s . BIND(1 AS ?shows)
    ?file schema:width ?width . ?file schema:height ?height . ?file schema:contentUrl ?address .
    OPTIONAL { ?file wdt:P1259 ?at } OPTIONAL { ?file wdt:P6731 ?praised } }"""


def choose(place, without=(), most=None):
    """Fill a place's photos.csv up to its number. Returns the rows added and how many there are now.

    What is listed already stays. Then come those that we have, and Wikimedia is only searched for what is still missing.
    That is nothing if our set for agents has the usual number or more, unless it is asked for more still. `without` are ids
    to take out, which are remembered and not chosen again.
    """
    if not place.folder.exists():
        raise Problem(f"There is no {place.slug} folder yet. Start the place first: python3 -m pipeline start {place.slug}")
    listed, settings = dict(place.photos), place.settings.get("photos", {})
    if unknown := [name for name in without if name not in listed]:
        raise Problem(f"{unknown[0]} isn't in this place's photos.csv")
    if used := _used(place, without):
        raise Problem(f"{used[0]} is named in {used[1]}. Take it out of there first")
    left_out = sorted({*settings.get("left_out", []), *without})
    listed = {name: row for name, row in listed.items() if name not in without}
    if without:  # before anything can go wrong online
        _remember(place, left_out)
        _write(place, listed)
    facts, most = place_list()[place.slug], most or settings.get("most")
    shown, stock = [row for row in rows(PHOTOS) if row["place"] == place.slug], _stock(place.slug)
    ours = {row["id"]: {name: row[name] for name in COLUMNS} for row in stock + shown}
    ours = [ours[name] for name in dict.fromkeys(row["id"] for row in shown + stock) if name not in {*listed, *left_out}]
    if stock:
        most = most or max(USUAL, len(listed) + len(ours))
    ours = ours[: max(0, (most or USUAL) - len(listed))]
    if ours:  # before anything can go wrong online
        listed |= {row["id"]: row for row in ours}
        _describe_table(place)
        _write(place, listed)
    if most and len(listed) >= most:
        return ours, len(listed), most
    found, known = _search(facts, most)
    most = most or (MANY if known >= WELL_KNOWN else USUAL)
    wanted = most - len(listed)
    if wanted <= 0:
        return ours, len(listed), most
    found, there = [photo for photo in found if photo["id"] not in {*listed, *left_out}], _known(listed, facts)
    shortlist = _spread(found, 2 * wanted + 8, there)
    added = [_row(photo) for photo in _spread(_described(shortlist), wanted, there)]
    if added:
        _describe_table(place)
        _write(place, listed | {row["id"]: row for row in added})
    return ours + added, len(listed) + len(added), most


def _stock(slug):
    """What the set for agents has of a place, or nothing if it isn't in it yet."""
    try:
        request = urllib.request.Request(STOCK.format(slug), headers={"User-Agent": AGENT})
        with urllib.request.urlopen(request, timeout=60) as answer:
            return list(csv.DictReader(io.StringIO(answer.read().decode())))
    except urllib.error.HTTPError as error:
        if error.code == 404:
            return []
        raise Problem(f"files.openheritage.uk answered {error.code}. Run this again later to carry on") from error
    except CUT_OFF as error:
        raise Problem(f"files.openheritage.uk can't be reached: {error}") from error


def _known(listed, facts):
    """What the photographs that a place has already show, so that others can be of its other sides."""
    name = words(facts["properties"]["name"])
    return [
        {"besides": words(row["title"]) - name, "creator": row["creator"]}
        | ({"at": _metres(facts, float(row["longitude"]), float(row["latitude"]))} if row["longitude"] else {})
        for row in listed.values()
    ]


def _search(facts, most):
    """Every photograph that is probably of a place, with a score, and how many there are."""
    shown = []
    for metres in NEAR:
        shown = _of_the_place(_candidates(facts, metres), facts, metres)
        if len(shown) >= (most or USUAL):
            break
    return shown, len(shown)


def _candidates(facts, metres):
    longitude, latitude = facts["geometry"]["coordinates"]
    item = as_tags(facts["properties"]).get("wikidata")
    query = QUERY % {
        "longitude": longitude,
        "latitude": latitude,
        "metres": metres,
        "depicting": DEPICTING % item if item else "",
    }
    answer = json.loads(_get(QLEVER, {"query": query}, "application/sparql-results+json"))
    found = {}
    for line in answer["results"]["bindings"]:
        value = {name: cell["value"] for name, cell in line.items()}
        number = value["file"].rpartition("/M")[2]
        name = urllib.parse.unquote(value["address"].partition("?")[0].rpartition("/")[2]).replace("_", " ")
        if not re.search(r"\.jpe?g$", name, re.I) or max(int(value["width"]), int(value["height"])) < SMALLEST:
            continue
        photo = found.setdefault(number, {"id": f"commons-{number}", "title": title_of(name), "shows": False, "praised": False})
        photo |= {"size": (int(value["width"]), int(value["height"]))}
        photo["shows"] |= "shows" in value
        photo["praised"] |= "praised" in value
        if at := re.fullmatch(r"POINT\((\S+) (\S+)\)", value.get("at", "")):
            photo["at"] = _metres(facts, float(at[1]), float(at[2]))
            photo["lonlat"] = float(at[1]), float(at[2])
    return list(found.values())


def _metres(facts, longitude, latitude):
    """How far east and north of the place a camera stood. Close enough over a few kilometres."""
    east, north = facts["geometry"]["coordinates"]
    return (longitude - east) * 111320 * math.cos(math.radians(north)), (latitude - north) * 110950


def title_of(name):
    """A file's name without its ending and what a website added to it."""
    title = NOT_A_TITLE.sub("", re.sub(r"\.\w+$", "", name))
    return " ".join(title.split()).strip(" -.,") or name


def words(text):
    return {word for word in re.findall(r"[^\W\d_]{3,}", re.sub(r"['’]", "", text).lower())} - COMMON_WORDS


def _of_the_place(photos, facts, metres):
    """The photographs that say they are of the place, with a score.

    Every photograph in a village has the village in its name. So a word counts for less the more of them have it, and what
    is left tells the church from the pub.
    """
    if not photos:
        return []
    names = [
        facts["properties"]["name"],
        *(name for given in facts["properties"].get("other_names", {}).values() for name in given),
    ]
    having = collections.Counter(word for photo in photos for word in words(photo["title"]))
    weights = {word: math.log((len(photos) + 1) / (having[word] + 0.5)) + 0.2 for name in names for word in words(name)}
    kept = []
    for photo in photos:
        said = words(photo["title"])
        named = max((_share(words(name), said, weights) for name in names), default=0)
        far = math.hypot(*photo["at"]) if "at" in photo else metres
        if named < (0.5 if far <= NEAR[0] else 0.9) and not photo["shows"]:  # another street has a church too
            continue
        size = min(max(photo["size"]), 3000) / 3000
        score = 2 * named + 0.8 * photo["shows"] + size + 0.5 * (1 - far / metres) + photo["praised"]
        score -= bool(LESS_USEFUL.search(photo["title"]))
        kept.append(photo | {"score": score, "besides": words(photo["title"]) - set(weights)})
    return kept


def _share(name, said, weights):
    """How much of a place's name is in a title, from 0 to 1. Words that no title has are left out."""
    whole = sum(weights[word] for word in name)
    return sum(weights[word] for word in name & said) / whole if whole else 0


def _spread(photos, count, there=()):
    """The best photographs that aren't alike, or like those that are there already: other sides, titles and photographers."""
    chosen, left = [], [dict(photo) for photo in photos]
    for photo in left:
        photo["score"] -= sum(_alike(photo, other) for other in there)
    while left and len(chosen) < count:
        best = max(left, key=lambda photo: (photo["score"], photo["id"]))
        left.remove(best)
        chosen.append(best)
        for photo in left:
            photo["score"] -= _alike(photo, best)
    return chosen


def _alike(one, other):
    first, second = one["besides"], other["besides"]
    alike = 0.6 * (len(first & second) / len(first | second) if first | second else 1)
    if "at" in one and "at" in other:
        alike += 0.5 * (math.dist(one["at"], other["at"]) < SAME_SPOT)
        alike += 0.3 * (_side(one["at"]) == _side(other["at"]))
    return alike + 0.3 * ("creator" in one and one["creator"] == other.get("creator"))


def _side(at):
    """Which of eight sides of the place it was taken from."""
    return round(math.atan2(*at) / (math.pi / 4)) % 8


def _described(photos):
    """The photographs with an open licence, and what Wikimedia says about each."""
    described = []
    for start in range(0, len(photos), AT_ONCE):
        some = photos[start : start + AT_ONCE]
        query = {
            "action": "query",
            "pageids": "|".join(photo["id"].partition("-")[2] for photo in some),
            "prop": "imageinfo",
            "iiprop": "url|size|extmetadata",
            "iiextmetadatafilter": "LicenseShortName|Artist|Attribution|DateTimeOriginal",
            "format": "json",
            "formatversion": "2",
        }
        pages = json.loads(_get(COMMONS, query))["query"]["pages"]
        pages = {f"commons-{page.get('pageid')}": page["imageinfo"][0] for page in pages if page.get("imageinfo")}
        for photo in some:
            if about := pages.get(photo["id"]):  # it may have been deleted since QLever's copy was made
                facts = {name: plain(value["value"]) for name, value in about.get("extmetadata", {}).items()}
                licence, creator = spdx(facts.get("LicenseShortName", "")), facts.get("Artist") or facts.get("Attribution")
                if licence and creator:
                    page = urllib.parse.unquote(about["descriptionurl"])
                    more = {"license": licence, "creator": creator, "year": _year(facts), "source": page}
                    described.append(photo | more | {"size": (about["width"], about["height"])})
    return described


def plain(text):
    """What is written in a scrap of HTML."""
    return " ".join(html.unescape(re.sub(r"<[^>]*>", " ", str(text))).split())


def spdx(name):
    """Wikimedia's name for a licence as an SPDX id, or None if we can't use it."""
    for pattern, written in LICENCES:
        if match := pattern.fullmatch(name.strip()):
            return written(match)
    return None


def _year(facts):
    years = re.findall(r"(?<!\d)1[5-9]\d\d(?!\d)|(?<!\d)20\d\d(?!\d)", facts.get("DateTimeOriginal", ""))
    return years[0] if years and int(years[0]) <= date.today().year else ""


def _row(photo):
    width, height = photo["size"]
    smaller = min(1, LARGEST / max(width, height))
    longitude, latitude = photo.get("lonlat", ("", ""))
    return {
        **{name: photo[name] for name in ("id", "title", "creator", "year", "license", "source")},
        "width": round(width * smaller),
        "height": round(height * smaller),
        "longitude": longitude and round(longitude, 6),
        "latitude": latitude and round(latitude, 6),
    }


def _used(place, without):
    """The first of these photographs that a building, garden or guide names, and the file it is in."""
    for path in sorted(place.folder.rglob("*.geojson")):
        text = path.read_text(encoding="utf-8")
        for name in without:
            if f'"{name}"' in text:
                return name, path.relative_to(place.folder)
    return None


def _remember(place, left_out):
    path = place.folder / "place.json"
    settings = read(path)
    settings["photos"] = settings.get("photos", {}) | {"left_out": left_out}
    path.write_text(text_of(path, settings), encoding="utf-8")


def _describe_table(place):
    """Add photos.csv and Wikimedia Commons to the place's datapackage.json, if they aren't in it."""
    path = place.folder / "datapackage.json"
    package = read(path)
    if not any(source["name"] == SOURCE["name"] for source in package["sources"]):
        package["sources"].append(SOURCE | {"accessed": date.today().isoformat()})
    if not any(resource.get("path") == "photos.csv" for resource in package["resources"]):
        package["resources"].append(next(one for one in read(EXAMPLE)["resources"] if one.get("path") == "photos.csv"))
    path.write_text(text_of(path, package), encoding="utf-8")


def _write(place, listed):
    file = io.StringIO()
    table = csv.DictWriter(file, COLUMNS, lineterminator="\n")
    table.writeheader()
    table.writerows(listed.values())
    (place.folder / "photos.csv").write_text(file.getvalue(), encoding="utf-8", newline="")


def _get(address, fields, kind="application/json", tries=12):
    """The answer to a question. Waits as long as a busy site asks us to."""
    data = urllib.parse.urlencode(fields).encode()
    for left in reversed(range(tries)):
        try:
            request = urllib.request.Request(address, data=data, headers={"User-Agent": AGENT, "Accept": kind})
            with urllib.request.urlopen(request, timeout=120) as answer:
                return answer.read()
        except urllib.error.HTTPError as error:
            asked = error.headers.get("Retry-After", "")
            wait = max(int(asked), 5) if asked.isdigit() else 30
            if error.code not in (429, 500, 502, 503) or not left or wait > LONGEST_WAIT:
                raise Problem(
                    f"{urllib.parse.urlsplit(address).netloc} answered {error.code}. Run this again later to carry on"
                ) from error
            time.sleep(wait + 1)
        except CUT_OFF as error:
            if not left:
                raise Problem(f"{urllib.parse.urlsplit(address).netloc} can't be reached: {error}") from error
            time.sleep(5)
    return None

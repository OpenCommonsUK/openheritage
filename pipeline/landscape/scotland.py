"""Scotland's laser surveys, from the Scottish Remote Sensing Portal, under the Open Government Licence.

They were flown for different bodies between 2011 and 2026, and none covers the whole country. Some there aren't used,
because their licence forbids commercial use: four of the seven sets flown for Historic Environment Scotland (hes_2010,
hes-2010s10, hes-2016-2017 and luing), and the points (but not the heights) of phase 2.
"""

import re
import xml.etree.ElementTree as xml
from concurrent.futures import ThreadPoolExecutor
from urllib.parse import urlencode

from .heights import Survey, square
from .web import ask

BUCKET = "https://srsp-open-data.s3.eu-west-2.amazonaws.com/"
CROWN = "Crown copyright Scottish Government"
# Folders, best first, with what the owners ask to be written beside their data. `{}` is dtm, dsm or laz.
SURVEYS = (
    ("national-2026", "national-lidar-programme/{}", "national-lidar-programme/laz", CROWN),
    ("coast-2026", "coastal/coastal-2025-2026/{}", "coastal/coastal-2025-2026/laz", f"{CROWN} (2026)"),
    (
        "orkney-2023",
        "orkney-islands-council-23/{}",
        "orkney-islands-council-23/laz",
        "Crown copyright Orkney Islands Council (2023)",
    ),
    (
        "historic-environment-orkney-2017",
        "hes/hes-2017sp3/{}",
        "hes/hes-2017sp3/laz",
        "© Historic Environment Scotland (2017)",
    ),
    ("hebrides-2019-25cm", "outer-hebrides/2019/{}/25cm", "outer-hebrides/2019/laz/16ppm", "© SEPA (2019)"),
    ("hebrides-2019", "outer-hebrides/2019/{}/50cm", "outer-hebrides/2019/laz/4ppm", "© SEPA (2019)"),
    ("phase-6", "phase-6/{}", "phase-6/laz", f"{CROWN}, SEPA and Fugro (2022)"),
    ("phase-5", "phase-5/{}", "phase-5/laz", f"{CROWN}, SEPA and Fugro (2021)"),
    ("phase-4", "phase-4/{}", "phase-4/laz", f"{CROWN}, SEPA and Fugro (2020)"),
    ("phase-3", "phase-3/{}", "phase-3/laz", f"{CROWN}, SEPA and Fugro (2020)"),
    # Every 25 cm, but with no points, so they come after the newer surveys that have some
    (
        "historic-environment-2017",
        "hes/hes-2017/{}",
        None,
        (
            "Contains Historic Environment Scotland data © Historic Environment Scotland - Scottish Charity No. SC045925 "
            "© Crown copyright and database right 2017"
        ),
    ),
    ("historic-environment-2016", "hes/hes-2016/{}", None, "© HES (2021)"),
    ("phase-2", "phase-2/{}", None, "Copyright Scottish Government and SEPA (2014)"),
    ("phase-1", "phase-1/{}", "phase-1/laz", f"{CROWN}, SEPA and Scottish Water (2012)"),
)
SHEET = re.compile(r"([A-Z]{2})(\d\d(?:\d\d)?)([NS][EW])?_")  # 10 km across, a quarter of that, or 1 km


def surveys(job):
    """Every survey with a file for the place, though the file may turn out to be empty there."""
    west, south, east, north = job.extent
    # The small sheets, such as NY2572, are named by kilometre, so they don't begin with their 10 km square, NY27.
    starts = {square(x, y) for x in _every(west, east, 10_000) for y in _every(south, north, 10_000)}
    starts |= {square(x, y, 1_000)[:4] for x in _every(west, east, 1_000) for y in _every(south, north, 10_000)}
    folders = {folder.format(kind) for _, folder, _, _ in SURVEYS for kind in ("dtm", "dsm")}
    folders |= {points for _, _, points, _ in SURVEYS if points}
    with ThreadPoolExecutor(12) as pool:
        files = dict(zip(folders, pool.map(lambda folder: _files(folder, starts, job.extent), folders)))
    found = []
    for name, folder, points, credit in SURVEYS:
        ground, surface = (["/vsicurl/" + each for each in files[folder.format(kind)]] for kind in ("dtm", "dsm"))
        if ground and surface:
            found.append(Survey(name, ground, surface, files.get(points, ()), credit))
    return found


def _every(start, end, step):
    """One number in each step from start to end."""
    return [*range(int(start), int(end), step), int(end) - 1]


def _files(folder, starts, extent):
    """The addresses of the files in a folder for the sheets that touch the place."""
    found = set()  # two of the starts can find the same file
    for name in starts:
        query = urlencode({"list-type": 2, "prefix": f"lidar/{folder}/27700/gridded/{name}"})
        for key in xml.fromstring(ask(f"{BUCKET}?{query}")).iter("{http://s3.amazonaws.com/doc/2006-03-01/}Key"):
            sheet = SHEET.match(key.text.rsplit("/")[-1])
            if sheet and key.text.endswith((".tif", ".laz")) and touches(box_of(sheet), extent):
                found.add(BUCKET + key.text)
    return sorted(found)


def box_of(sheet):
    """The west, south, east and north of a sheet, from its name."""
    letters = "ABCDEFGHJKLMNOPQRSTUVWXYZ"
    first, second = (letters.index(letter) for letter in sheet[1])
    west = (first % 5 * 5 + second % 5 - 10) * 100_000
    south = (19 - first // 5 * 5 - second // 5) * 100_000
    figures, quarter = sheet[2], sheet[3]
    half = len(figures) // 2
    size = 10_000 if half == 1 else 1_000
    west, south = west + int(figures[:half]) * size, south + int(figures[half:]) * size
    if quarter:
        size = 5_000
        west, south = west + size * (quarter[1] == "E"), south + size * (quarter[0] == "N")
    return west, south, west + size, south + size


def touches(box, other):
    return box[0] < other[2] and box[2] > other[0] and box[1] < other[3] and box[3] > other[1]

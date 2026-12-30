"""Makes a page that shows one building in 3D, and a picture of it from four sides."""

import base64
import json
import os
import re
import shutil
import subprocess
import tempfile
from pathlib import Path

import numpy as np

from .build import BUILD, notice
from .gltf import write_glb
from .markdown import as_html
from .place import PLACES, ROOT, Place, places
from .scene import Scene

SITE = ROOT / "site" / "public"
PREVIEWS = BUILD / "preview"
AROUND = 40  # metres
EXAMPLES = 3  # buildings to show for each changed shared thing
BROWSERS = ("google-chrome", "chromium", "chromium-browser", "chrome", "microsoft-edge")
BROWSER_PATHS = (
    "/opt/pw-browsers/chromium",
    "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome",
    "C:/Program Files/Google/Chrome/Application/chrome.exe",
)
PICTURE = (1500, 1100)


def preview(place, building, parts=None, seen_from=()):
    """Write the page for a building, or for some of its named parts, and return its path.

    `seen_from` lists places to stand, on the grid with their height, for `picture` to look at the building from.
    """
    scene = Scene(place)
    for osm in building.outlines:
        if osm in place.surveyed and not parts:
            scene.surveyed(osm)
    scene.building(building, parts)
    main = list(dict.fromkeys(scene.mesh.ids))
    triangles = len(scene.mesh.arrays()[0])
    if not building.former and not parts:
        _draw_neighbours(place, building, scene)

    PREVIEWS.mkdir(parents=True, exist_ok=True)
    glb = PREVIEWS / f"{place.slug}-{building.id}.glb"
    write_glb(glb, scene, list(dict.fromkeys(scene.mesh.ids)), notice=notice(place))
    tags = building.tags
    page = {
        "name": tags["name"],
        "how": as_html(place, tags["how"]),
        "guessed": [as_html(place, guess) for guess in building.guessed],
        "show": main,
        "ground": tags["ele"],
        "bearing": tags.get("view", {}).get("bearing", 0),
        "triangles": triangles,
        "seenFrom": [[east - scene.origin[0], up, scene.origin[1] - north] for east, north, up in seen_from],
        "glb": base64.b64encode(glb.read_bytes()).decode(),
    }
    path = glb.with_suffix(".html")
    path.write_text(_page(page), encoding="utf-8")
    return path


def _draw_neighbours(place, building, scene):
    here = np.array(place.grid.to_grid(building.anchor))
    for osm, parts in place.surveyed.items():
        corner = parts[0]["geometry"]["coordinates"]
        corner = corner if parts[0]["geometry"]["type"] == "Point" else corner[0][0]
        if osm not in building.outlines and np.hypot(*(np.array(place.grid.to_grid(corner)) - here)) < AROUND:
            scene.surveyed(osm)
    for other in place.buildings:
        if (
            other.model
            and other.slug != building.slug
            and not other.former
            and np.hypot(*(np.array(place.grid.to_grid(other.anchor)) - here)) < AROUND
        ):
            scene.building(other)
    scene.furniture(here, AROUND)


def _page(page):
    """Everything in one file, so that it opens without a web server."""
    three = _script("lib/three.js").replace("./three-core.js", "three-core")
    paint = _script("js/paint.js").replace("../lib/three.js", "three")
    imports = {"three": three, "three-core": _script("lib/three-core.js"), "paint": paint}
    addresses = {
        name: "data:text/javascript;base64," + base64.b64encode(text.encode()).decode() for name, text in imports.items()
    }
    model = json.dumps(page, ensure_ascii=False).replace("</", "<\\/")
    libraries = f'<script type="importmap">{json.dumps({"imports": addresses})}</script>\n'
    libraries += f'<script type="application/json" id="model">{model}</script>'
    html = _script("viewer/index.html").replace("<!-- libraries -->", libraries)
    return html.replace("/* viewer */", _script("viewer/viewer.js"))


def _script(name):
    return (SITE / name).read_text(encoding="utf-8")


def find_browser():
    """Chrome or Chromium, from the CHROME variable or the usual places."""
    choices = [os.environ.get("CHROME"), *map(shutil.which, BROWSERS), *BROWSER_PATHS]
    return next((c for c in choices if c and Path(c).exists()), None)


def picture(page, browser, seen_from=None, size=PICTURE):
    """A picture of a preview page from the front, the back, a corner and above, or from one of the places it lists."""
    path = page.with_suffix(".png") if seen_from is None else page.with_name(f"{page.stem}-from-{seen_from}.png")
    asked = "pictures" if seen_from is None else f"from-{seen_from}"
    path.unlink(missing_ok=True)
    with tempfile.TemporaryDirectory() as profile:
        command = [
            browser,
            "--headless",
            "--no-sandbox",
            "--hide-scrollbars",
            "--use-angle=swiftshader",
            "--enable-unsafe-swiftshader",
        ]
        command += [f"--user-data-dir={profile}", f"--window-size={size[0]},{size[1]}", "--virtual-time-budget=20000"]
        command += [f"--screenshot={path}", f"{page.as_uri()}#{asked}@{size[0]}x{size[1]}"]
        done = subprocess.run(command, capture_output=True, text=True, timeout=180)
    if not path.exists():
        raise RuntimeError(f"The browser couldn't take a picture:\n{done.stderr[-800:]}")
    return path


def changed_buildings(base):
    """(place, building) ids for what differs from the git revision `base`, and a few buildings that use a changed shared thing."""
    command = ["git", "diff", "--name-only", "--diff-filter=d", f"{base}...HEAD", "--", "data/models"]
    names = subprocess.run(command, capture_output=True, text=True, check=True, cwd=ROOT).stdout.split()
    building = re.compile(r"data/models/places/([^/]+)/(buildings|former)/([^/.]+)\.(geojson|scad|glb)")
    shared = re.compile(r"data/models/shared/(materials|parts)/([^/]+)/.+")
    found = {(m[1], ("former-" if m[2] == "former" else "") + m[3]) for m in map(building.fullmatch, names) if m}
    if any(name.startswith("data/models/shared/shapes/") for name in names):
        found.update(_users(".scad")[:EXAMPLES])
    for m in filter(None, map(shared.fullmatch, names)):
        found.update(_users(m[2])[:EXAMPLES])
    return sorted(found)


def _users(name):
    """Buildings that use a shared material or part, or all those with a kind of file."""
    every = ((slug, b) for slug in places() for b in Place(PLACES / slug).buildings)
    return [(slug, b.id) for slug, b in every if name in _words_of(b)]


def _words_of(building):
    """Every name that a building's files use."""
    words = set(re.findall(r'"([^"]*)"', json.dumps(building.model)))
    if building.shape and building.shape.suffix == ".scad":
        text = building.shape.read_text(encoding="utf-8")
        words |= {".scad", *re.findall(r'"([^"\n]*)"', text), *re.findall(r"<(.*)\.scad>", text)}
    return words

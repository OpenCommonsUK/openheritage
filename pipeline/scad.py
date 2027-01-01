"""Draws the shapes in a building's OpenSCAD file.

OpenSCAD files are programs, and anyone can send one, so they never run in an ordinary copy of OpenSCAD. They run in its
WebAssembly version, inside Node, with limits on what they can read, how long they take and how much memory they use.
Every building is drawn by the same version, so a file gives the same shape on every computer.

Each material and part gets a colour of its own while OpenSCAD works, and the colours say afterwards which is which.
"""

import hashlib
import json
import re
import shutil
import subprocess
import tempfile
import threading
import urllib.error
import urllib.request
import zipfile
from functools import cache
from io import BytesIO
from pathlib import Path
from uuid import uuid4

import numpy as np

from .place import ROOT, SHARED
from .schema import nearest
from .shapes import Problem

VERSION = "2026.12.27"
ADDRESS = "https://files.openscad.org/snapshots/OpenSCAD-2026.12.27-WebAssembly-web.zip"
FILES = {  # what the address holds, and the SHA-256 of each file
    "openscad.js": "ac38350e05912ceefb0d67b47374780bb8509ac8c00ba20dd0d8c4846662f3e1",
    "openscad.wasm": "2ebd4c165582155bbf33e3ec9e90a7368ba2c9fbe5603b44d2d9007de51ed313",
}
TOOLS = ROOT / "build" / "tools"
DOWNLOADING = threading.Lock()
DRAWN = ROOT / "build" / "shapes"  # what has been drawn already, so that it isn't drawn twice
RUNNER = Path(__file__).with_name("scad.mjs")
LIBRARY = SHARED / "shapes"

OLDEST_NODE = (22, 13)
LONGEST = 100  # seconds for one building
MOST_MEMORY = 2048  # megabytes
PAGE = 1 / 16  # megabytes in a page of WebAssembly memory

BUILDING = "/_building.scad"  # what the building's own file is called in there, which no shared file can be
MARK = 77  # the blue of every colour that is ours
UNPAINTED = (157, 203, 81)  # what OpenSCAD gives the sides of a hole when nothing else does

EMPTY = "top level object is empty"  # what OpenSCAD says when there is nothing to draw
IN_FILE = re.compile(r",? in file ([^,]*), line (\d+)")


class Shapes:
    """The triangles in one file: their corners, and the material and the part each belongs to."""

    def __init__(self, points, materials, parts):
        self.points, self.materials, self.parts = points, materials, parts

    def faces(self, library):
        """Each triangle as (corners, material, texture positions), ready for Mesh.face."""
        return list(zip(self.points, self.materials, self.uvs(library)))

    def uvs(self, library):
        """The texture positions of each triangle, or None where the mesh works them out."""
        return _stretched(self.points, self.materials, library)


def draw(path, library, parts=(), wanted=None):
    """Draw a building's file. `parts` are the names it can use, and `wanted` those to draw, or None for them all."""
    return _draw(path.read_text(encoding="utf-8"), library, parts, wanted)


def draw_part(name, library):
    """Draw a shared part, such as a bench. Its module has the name of its folder."""
    return _draw(f"use <{name}.scad>\n{name.replace('-', '_')}();\n", library)


def _draw(text, library, parts=(), wanted=None):
    names = list(library.materials)
    files = library_files() | {BUILDING: text}
    files["/materials.scad"] = _materials(names, parts, [""] if wanted == [] else wanted or [])
    mesh, says = _run(files, BUILDING)
    if found := _problems(says):
        raise Problem("; ".join(_with_hints(found, names)))
    _check_parts(says, parts)
    if mesh is None and any(EMPTY in line for line in says):
        if wanted is None:
            raise Problem("draws nothing")
        return Shapes(np.empty((0, 3, 3)), [], [])
    if mesh is None:
        raise Problem("couldn't be drawn. " + (says[-1] if says else "OpenSCAD didn't say why"))
    points, colours = _triangles(mesh)
    ours = colours[:, 2] == MARK
    if not ours.all():
        if (colours[~ours] == UNPAINTED).all(1).any():
            raise Problem(
                "has faces with no material. Put everything inside material(), and anything taken away with difference() too"
            )
        raise Problem("uses color(). Use material() instead, so that everything is made of something")
    parts = [*parts]
    if parts and not colours[:, 1].all():
        raise Problem("has shapes that aren't in a part(). When the building file lists parts, everything goes in one")
    return Shapes(points, [names[i] for i in colours[:, 0]], [parts[i - 1] if i else None for i in colours[:, 1]])


def _check_parts(says, parts):
    """The shape file and the building file have to name the same parts."""
    used = dict.fromkeys(re.findall(r'^ECHO: part = "(.*)"$', "\n".join(says), re.MULTILINE))
    for name in used:
        if name not in parts:
            hint = f" {nearest(name, parts)}" if parts else ""
            raise Problem(f"has a part called {name!r}, which isn't among the 'parts' in the building file.{hint}")
    for name in parts:
        if name not in used:
            raise Problem(f"has no part({json.dumps(name)}), which the building file lists")


def library_files():
    """The shape library and the shared parts, by the name a building's file uses for them."""
    files = {f"/{path.name}": path.read_text(encoding="utf-8") for path in sorted(LIBRARY.glob("*.scad"))}
    for path in sorted((SHARED / "parts").glob("*/part.scad")):
        files[f"/{path.parent.name}.scad"] = path.read_text(encoding="utf-8")
    return files


def shown_colour(material):
    """The red, green and blue of a material as a screen shows them, from 0 to 1. glTF gives the amounts of light."""
    colour = material["pbrMetallicRoughness"]["baseColorFactor"][:3]
    return [c * 12.92 if c <= 0.0031308 else 1.055 * c ** (1 / 2.4) - 0.055 for c in colour]


def materials_file(materials):
    """The materials.scad that is kept in the repository, so that files look right in the OpenSCAD app too."""
    lines = []
    for name, material in materials.items():
        lines.append(f"  [{json.dumps(name)}, {[round(c, 3) for c in shown_colour(material)]}],")
    return "\n".join(
        [
            "// The colour of each material. This file is written by `python3 -m pipeline tidy`.",
            "MATERIALS = [",
            *lines,
            "];",
            "PARTS = [];  // the build lists the building's parts here, and in DRAW those it wants",
            "DRAW = [];",
            "",
        ]
    )


def _materials(names, parts, wanted):
    colours = [[name, [number / 255, 0, MARK / 255]] for number, name in enumerate(names)]
    return f"MATERIALS = {json.dumps(colours)};\nPARTS = {json.dumps([*parts])};\nDRAW = {json.dumps([*wanted])};\n"


# Running OpenSCAD


def _run(files, main, format="off"):
    """Everything OpenSCAD made and said. The same files always give the same answer, so each is only drawn once."""
    question = json.dumps({"files": files, "main": main}, sort_keys=True)
    key = hashlib.sha256(f"{FILES} {format} {RUNNER.read_text(encoding='utf-8')} {question}".encode()).hexdigest()
    kept = DRAWN / f"{key}.json"
    if kept.exists():
        answer = json.loads(kept.read_text(encoding="utf-8"))
        return answer["mesh"], answer["says"]
    folder = openscad()
    command = [
        node(),
        "--permission",
        f"--allow-fs-read={RUNNER.resolve()}",
        f"--allow-fs-read={folder.resolve()}",
        f"--wasm-max-mem-pages={int(MOST_MEMORY / PAGE)}",
        str(RUNNER.resolve()),
        str(folder.resolve()),
        format,
    ]
    try:  # with no environment, so that it can't see any keys
        done = subprocess.run(command, input=question.encode(), capture_output=True, timeout=LONGEST, env={}, cwd=folder)
    except subprocess.TimeoutExpired:
        raise Problem(f"takes more than {LONGEST} seconds to draw. Use fewer sides, smaller loops or no minkowski()") from None
    try:  # it stops itself as soon as it has answered, so only a whole answer says that nothing went wrong
        answer = json.loads(done.stdout)
    except ValueError:
        if b"memory" in done.stderr:
            raise Problem(f"needs more than {MOST_MEMORY} MB of memory to draw. Use fewer sides or smaller loops") from None
        raise Problem(f"stopped OpenSCAD: {done.stderr.decode(errors='replace').strip()[-300:]}") from None
    DRAWN.mkdir(parents=True, exist_ok=True)
    part = kept.with_suffix(f".{uuid4().hex}.part")  # two buildings can draw the same neighbour at the same time
    part.write_text(json.dumps(answer), encoding="utf-8")
    part.replace(kept)
    return answer["mesh"], answer["says"]


@cache
def node():
    found = shutil.which("node")
    version = subprocess.run([found, "--version"], capture_output=True, text=True).stdout.strip() if found else ""
    if not version or tuple(map(int, version[1:].split(".")[:2])) < OLDEST_NODE:
        wanted = ".".join(map(str, OLDEST_NODE))
        raise Problem(f"needs Node.js {wanted} or newer to be drawn, from https://nodejs.org. {version or 'None'} was found")
    return found


def openscad():
    """The folder that holds OpenSCAD. Several buildings can be drawn at once, and only the first of them downloads it."""
    with DOWNLOADING:
        return _openscad()


@cache
def _openscad():
    """It is downloaded the first time, and checked every time."""
    folder = TOOLS / f"openscad-{VERSION}"
    if folder.exists():
        _check_download({name: (folder / _saved_as(name)).read_bytes() for name in FILES}, folder)
        return folder
    try:
        with urllib.request.urlopen(ADDRESS, timeout=60) as answer:
            data = answer.read()
    except (urllib.error.URLError, TimeoutError) as error:
        raise Problem(f"needs OpenSCAD, which couldn't be downloaded from {ADDRESS}: {error}") from None
    with zipfile.ZipFile(BytesIO(data)) as archive:
        files = {name: archive.read(name) for name in FILES}
    _check_download(files, ADDRESS)
    TOOLS.mkdir(parents=True, exist_ok=True)
    part = Path(tempfile.mkdtemp(prefix="openscad-", dir=TOOLS))
    for name, contents in files.items():
        (part / _saved_as(name)).write_bytes(contents)
    try:
        part.rename(folder)
    except OSError:  # another place that is being built at the same time was first
        shutil.rmtree(part)
        if not folder.exists():
            raise
    return folder


def _saved_as(name):
    return name.replace(".js", ".mjs")  # so that Node knows it is a module without looking for a package.json


def _check_download(files, place):
    for name, contents in files.items():
        if hashlib.sha256(contents).hexdigest() != FILES[name]:
            raise Problem(
                f"needs OpenSCAD, but {name} in {place} isn't the version that we use. Delete it if it is on your computer"
            )


def _problems(says):
    """What OpenSCAD complained about, in plain words with line numbers in the building's own file."""
    found = []
    for i, line in enumerate(says):
        if not line.startswith(("ERROR", "WARNING", "DEPRECATED")) or EMPTY in line:
            continue
        kind, _, words = line.partition(": ")
        number = _line(line)
        if kind == "ERROR" and number is None:  # it went wrong inside the library, so say where that was called from
            below = [_line(later) for later in says[i + 1 :] if later.startswith("TRACE")]
            number = next((n for n in below if n), None)
        words = IN_FILE.sub("", words).strip()
        if said := re.search(r"Assertion .* failed: \"(.*)\"$", words):
            words = said[1].replace('\\"', '"')
        if words == "Parser error: syntax error":
            words = "isn't valid OpenSCAD"
        if words:
            found.append((f"line {number}: " if number else "") + words)
    return list(dict.fromkeys(found))[:8]


def _with_hints(found, materials):
    unknown = re.compile(r'there is no material called "(.*)"')
    return [f"{words}. {nearest(said[1], materials)}" if (said := unknown.search(words)) else words for words in found]


def _line(text):
    where = IN_FILE.search(text)
    return int(where[2]) if where and Path(where[1]).name == BUILDING[1:] else None


# Reading what it made


def _triangles(mesh):
    """The corners and the colour of each triangle in an OFF file."""
    lines = [line for line in mesh.splitlines() if line and not line.startswith("#")]
    head = lines[0].split()
    if len(head) == 1:
        head, lines = [*head, *lines[1].split()], lines[1:]
    corners, faces = int(head[1]), int(head[2])
    points = np.array(" ".join(lines[1 : corners + 1]).split(), float).reshape(corners, -1 if corners else 3)[:, :3]
    said = " ".join(lines[corners + 1 : corners + faces + 1]).split()
    if len(said) == faces * 7 and {*said[::7]} == {"3"}:  # nearly always. All at once is many times faster
        numbers = np.array(said, int).reshape(-1, 7)
        return points[numbers[:, 1:4]], numbers[:, 4:]
    triangles, colours = [], []
    for line in lines[corners + 1 : corners + faces + 1]:
        numbers = [int(n) for n in line.split()]
        sides, face, colour = numbers[0], numbers[1 : numbers[0] + 1], numbers[numbers[0] + 1 : numbers[0] + 4]
        for i in range(1, sides - 1):
            triangles.append((face[0], face[i], face[i + 1]))
            colours.append(colour if len(colour) == 3 else UNPAINTED)
    return points[np.array(triangles, int).reshape(-1, 3)], np.array(colours, int).reshape(-1, 3)


def _stretched(points, materials, library):
    """Where each triangle is on its material's picture, for pictures that are stretched once over a window or a door.

    Triangles that touch and face the same way are one window. Other materials repeat, so they are left to the mesh.
    """
    uvs = [None] * len(points)
    pictures = {name for name, m in library.materials.items() if "metres_per_repeat" not in m.get("extras", {})}
    chosen = [i for i, name in enumerate(materials) if name in pictures]
    if not chosen:
        return uvs
    normals = np.cross(points[:, 1] - points[:, 0], points[:, 2] - points[:, 0])
    normals /= np.maximum(np.linalg.norm(normals, axis=1, keepdims=True), 1e-12)
    above = {i: i for i in chosen}

    def top(i):
        while above[i] != i:
            above[i] = above[above[i]]
            i = above[i]
        return i

    seen = {}
    for i in chosen:
        for corner in points[i]:
            key = materials[i], *np.round(corner, 3).tolist(), *(np.round(normals[i], 2) + 0.0).tolist()
            above[top(i)] = top(seen.setdefault(key, i))
    windows = {}
    for i in chosen:
        windows.setdefault(top(i), []).append(i)
    for window in windows.values():
        x, y, _ = normal = normals[window[0]]
        across = np.array([-y, x, 0]) / np.hypot(x, y) if np.hypot(x, y) > 1e-3 else np.array([1.0, 0, 0])
        flat = points[window] @ np.array([across, np.cross(normal, across)]).T
        low, high = flat.min((0, 1)), flat.max((0, 1))
        for i, uv in zip(window, (flat - low) / np.maximum(high - low, 1e-6)):
            uvs[i] = uv
    return uvs

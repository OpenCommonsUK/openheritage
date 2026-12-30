"""Says which files a place is drawn with: our own code, and the shared materials, plants and parts that it names."""

import ast
import re
from functools import cache
from pathlib import Path

from .place import PLACES, SHARED

HERE = Path(__file__).parent
WORD = re.compile(rb"[a-z0-9]+(?:-[a-z0-9]+)*")
MATERIALS_LIST = "materials.scad"  # names every material, so it says nothing about which are used


def files_in(folder):
    return [path for path in sorted(folder.rglob("*")) if path.is_file()]


@cache
def code(*roots):
    """The files behind these modules: themselves, and everything they import, however deep."""
    found, waiting = set(), [HERE / name for name in roots]
    while waiting:
        path = waiting.pop()
        if path not in found:
            found.add(path)
            waiting += _imported(path)
    if HERE / "scad.py" in found:
        found.add(HERE / "scad.mjs")
    return sorted(found)


def _imported(path):
    """Our own modules that a file names in an `import`, wherever in the file that is."""
    for line in ast.walk(ast.parse(path.read_text(encoding="utf-8"))):
        if isinstance(line, ast.ImportFrom) and line.level:
            folder = path.parents[line.level - 1].joinpath(*(line.module or "").split("."))
            for name in (folder, *(folder / each.name for each in line.names)):
                yield from (file for file in (name.with_suffix(".py"), name / "__init__.py") if file.is_file())


@cache
def words(*paths):
    """Every word in these files, where `brown-clay-tile` is one word."""
    return {word.decode() for path in paths for word in WORD.findall(path.read_bytes())}


def named(kind, names):
    """The files of the shared plants or materials that have one of these names."""
    return [path for folder in sorted((SHARED / kind).iterdir()) if folder.name in names for path in files_in(folder)]


def shared(slug, grown=()):
    """The files in data/models/shared that a place uses.

    A material, part or plant counts if its name is written anywhere in the place's files, in the code that draws or in
    another part that counts. So a new one leaves every other place alone, and a change to one reaches every place that uses
    it. Trees can also be plants that nobody named, because surveys and OpenStreetMap say what many are. Those are `grown`.
    """
    library = [path for path in sorted((SHARED / "shapes").glob("*.scad")) if path.name != MATERIALS_LIST]
    names = set(words(*(path for path in code("build.py") if path.suffix == ".py"), *library)) | words(*files_in(PLACES / slug))
    found = set(library)
    parts = {folder.name: files_in(folder) for folder in (SHARED / "parts").iterdir() if folder.is_dir()}
    while used := names & set(parts):
        for name in used:
            files = parts.pop(name)
            found.update(files)
            names |= words(*files)
    return found | {*named("materials", names), *named("plants", names | set(grown))}

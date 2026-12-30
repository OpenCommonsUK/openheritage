"""Builds what the map and other people download. Nothing here is kept in git."""

import base64
import json

import numpy as np

from .uses import shared
from .downloads import MEASURED, SITE, attribution, write_downloads
from .gltf import PICTURES, kind_of, write_glb
from .markdown import with_addresses
from .page import make_page, write_page
from .pages import write_pages
from .place import PLACES, ROOT, Place
from .scad import shown_colour
from .scene import Scene
from .shapes import Problem

BUILD = ROOT / "build"
CLOSE, SMALL = 2000, 16  # steps to the metre for things under 16 m from their middle, where a centimetre would spoil a carving
NEAR, FAR = (100, 25)  # steps to the metre for features under and over 325 m from their middle
HERE = {"model": ".", "landscape": "landscape", "photo": "photos"}  # where the map finds each kind. publish.py uses other folders
WRAPPED = 32000  # steps across the photograph of a scan
FINE, COARSE = 200, 50  # the same for texture positions, under and over 160


def build(slug):
    """Write one place's files, and say what was written."""
    place = Place(PLACES / slug)
    scene = Scene(place).everything()
    _check_named(slug, scene)
    folder = BUILD / slug
    folder.mkdir(parents=True, exist_ok=True)
    page = make_page(place, scene)
    written = [write_page(folder / "page.json", page), write_pages(folder / "pages.json", place, page)]
    written += write_pictures(folder, scene)
    written.append(write_map_model(folder / "built.json", scene))
    written += write_downloads(folder, place)
    extras = {
        b.id: {
            "name": b.tags["name"],
            "how": with_addresses(place, b.tags.get("how", MEASURED)),
            "guessed": [with_addresses(place, guess) for guess in b.guessed],
            **b.ids,
        }
        for b in place.buildings
    }
    scans = [b.id for b in place.buildings if b.scan]
    for building in place.buildings:
        if building.scan:
            extras[building.id]["copyright"] = scan_notice(place, building.scan)
    standing = [name for name in dict.fromkeys(scene.mesh.ids) if not name.startswith("former-") and name not in scans]
    former = [name for name in dict.fromkeys(scene.mesh.ids) if name.startswith("former-")]
    for file, wanted in (("buildings.glb", standing), ("former-buildings.glb", former)):
        if wanted:
            write_glb(folder / file, scene, wanted, extras, notice(place))
            written.append(folder / file)
    if scans:
        whose = " ".join(dict.fromkeys(extras[name]["copyright"] for name in scans))
        write_glb(folder / "scans.glb", scene, scans, extras, whose)
        written.append(folder / "scans.glb")
    (folder / "latest.json").write_text(json.dumps(HERE), encoding="utf-8")
    return written


def _check_named(slug, scene):
    """uses.py finds what a place uses by looking for its name, so a material can't be drawn without being named somewhere."""
    drawn = {scene.materials[i] for i in np.unique(scene.mesh.arrays()[2]) if i < len(scene.materials)}  # the rest are scans
    if missed := sorted(drawn - {path.parent.name for path in shared(slug)}):
        raise Problem(f"{slug} uses {', '.join(missed)}, but none of its files has that name written in full")


def notice(place):
    """The licence and credit that every copy of a model carries."""
    return f"Open Database License 1.0. {attribution(f'{SITE}/place/{place.slug}/sources')}"


def scan_notice(place, name):
    """The licence and credit of a scan, which stays under its own."""
    source = next(source for source in place.package["sources"] if source["name"] == name)
    return f"{source['license']}. {source['credit']}"


def write_pictures(folder, scene):
    """The photographs wrapped round scans, in the order that built.json names them."""
    for old in folder.glob("scan-*"):
        old.unlink()
    written = []
    for i, picture in enumerate(scene.mesh.pictures):
        written.append(folder / f"scan-{i}{PICTURES[kind_of(picture)]}")
        written[-1].write_bytes(picture)
    return written


def paint(material):
    """What the map draws a material with: a pattern in site/public/js/paint.js, or a plain colour such as "#4d8fb8"."""
    plain = "#" + "".join(f"{round(c * 255):02x}" for c in shown_colour(material))
    return material["extras"].get("paint", plain)


def write_map_model(path, scene):
    """The compact form the map loads: whole numbers, counted from the middle of each feature."""
    points, uvs, materials, features = scene.mesh.arrays()
    extras = [scene.place.library.materials[name]["extras"] for name in scene.materials]
    extras += [{}] * len(scene.mesh.pictures)
    repeats = np.array([e.get("metres_per_repeat", (1, 1)) for e in extras])[materials]
    uvs = uvs - (np.floor(uvs.min(1) / repeats) * repeats)[:, None]  # whole repeats taken off, so the numbers stay small
    small_points, small_uvs = np.zeros(points.shape, "<i2"), np.zeros(uvs.shape, "<i2")
    frames = []
    for mine in scene.mesh.by_feature():
        if not len(mine):
            frames.append([0, 0, 0, NEAR, FINE])
            continue
        corners = points[mine].reshape(-1, 3)
        middle = np.round((corners.min(0) + corners.max(0)) / 2, 2)
        far, wide = np.abs(corners - middle).max(), np.abs(uvs[mine]).max()
        steps = CLOSE if far < SMALL else NEAR if far < 325 else FAR
        fine = CLOSE if wide < SMALL else FINE if wide < 160 else COARSE
        if materials[mine[0]] >= len(scene.materials):
            fine = WRAPPED
        small_points[mine] = np.round((points[mine] - middle) * steps)
        small_uvs[mine] = np.round(uvs[mine] * fine)
        frames.append([*middle.tolist(), steps, fine])
    own = materials < len(scene.materials)
    used = np.unique(materials[own])  # the map paints every one that it is given, which takes memory
    materials = np.where(own, np.searchsorted(used, materials), len(used) + materials.astype(int) - len(scene.materials))
    model = {
        "origin": scene.origin,
        "mats": [paint(scene.place.library.materials[scene.materials[i]]) for i in used],
        "ids": scene.mesh.ids,
        "n": len(points),
        "org": frames,
        "pos": _packed(small_points),
        "uv": _packed(small_uvs),
        "mat": _packed(materials.astype("u1")),
        "fid": _packed(features),
        "info": scene.info,
    }
    if scene.mesh.normals:  # the map works out how a smooth surface faces, so it only needs to know which features have one
        model["rounded"] = sorted({scene.mesh.features[triangle] for triangle in scene.mesh.normals})
    if scene.mesh.pictures:  # materials with a number after those in `mats`
        model["pictures"] = [f"scan-{i}{PICTURES[kind_of(picture)]}" for i, picture in enumerate(scene.mesh.pictures)]
    path.write_text(json.dumps(model, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
    return path


def _packed(array):
    return base64.b64encode(array.tobytes()).decode()

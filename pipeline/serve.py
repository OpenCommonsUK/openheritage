"""Shows a place on the map, on this computer."""

import http.server
import json
import zipfile
from pathlib import Path
from urllib.parse import quote, unquote, urlsplit

from . import changed
from .build import BUILD, build
from .downloads import write_walks
from .place import PLACES, ROOT, Place
from .shapes import Problem

SITE = ROOT / "site" / "public"
PACK = ("landscape", "photos")  # what the buildings stand in: too big for git, and made by pipeline/landscape
PUBLISHED = {"landscape": "landscape", "photos": "photo"}  # what the public map calls the folders in PACK


class Handler(http.server.SimpleHTTPRequestHandler):
    """The site, with each place and the files that the map reads for it at /place/."""

    def translate_path(self, path):
        parts = [p for p in unquote(urlsplit(path).path).split("/") if p not in ("", ".", "..")]
        if parts[:1] != ["place"]:
            return str(SITE.joinpath(*parts))
        if len(parts) == 2 and parts[1].endswith(".json"):
            return str(BUILD / parts[1].removesuffix(".json") / "place.json")
        if (
            "." not in parts[-1]
            and (len(parts) in (2, 3) or parts[2:3] == ["walk"])
            and (BUILD / parts[1] / "latest.json").is_file()
        ):
            return str(SITE / "index.html")  # a place shows the map, and so does each thing in it, as on openheritage.uk
        # These two are where the site keeps the data for one thing or walk
        thing, walk = BUILD.joinpath(parts[1], "thing", parts[-1]), BUILD.joinpath(parts[1], "landscape", *parts[2:])
        if parts[-1].endswith(".json") and (len(parts) == 3 and thing.is_file() or parts[2:3] == ["walk"]):
            return str(thing if len(parts) == 3 else walk)
        return str(BUILD.joinpath(*parts[1:]))

    def do_GET(self):
        parts = [p for p in unquote(urlsplit(self.path).path).split("/") if p not in ("", ".", "..")]
        kind = parts[2] if parts[:1] == ["place"] and len(parts) > 3 else None
        if kind not in getattr(self.server, "borrowed", ()) or Path(self.translate_path(self.path)).is_file():
            return super().do_GET()
        try:
            data, what = public_file(parts[1], kind, "/".join(parts[3:]))
        except OSError as error:
            return self.send_error(getattr(error, "code", 502))
        self.send_response(200)
        self.send_header("Content-Type", what)
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def end_headers(self):
        self.send_header("Cache-Control", "no-store")  # so a reload shows the latest build
        super().end_headers()

    def log_request(self, *_):
        pass


def public_file(slug, kind, name):
    """A file of the public map's landscape or photographs, and which kind of file it is."""
    from .camera import FILES, from_the_web

    return from_the_web(f"{FILES}/place/{slug}/{PUBLISHED[kind]}/{quote(name)}")


def borrow(slug, missing):
    """Which of the missing folders the public map has, so that somebody who changes a building needn't make them."""
    from .camera import FILES, from_the_web

    try:
        latest = json.loads(from_the_web(f"{FILES}/place/{slug}/latest.json")[0])
    except OSError as error:
        if getattr(error, "code", None) != 404:
            print(f"• The public map can't be reached: {error}")
        return set()
    found = {kind for kind in missing if PUBLISHED[kind] in latest}
    if "landscape" in found:
        print(f"• The ground and trees of {slug} are from the public map, because they aren't in build/{slug}/")
        if latest.get("made", {}).get("landscape", {}).get("from") != changed.landscape(slug):
            print(
                "  So a change here to a garden, a wood, rocks or where something stands doesn't show in them. "
                f"To see it, make them with: python3 -m pipeline landscape {slug} --no-photos"
            )
    return found


def unpack(slug, pack):
    """Put a downloaded landscape beside the built models."""
    folder = BUILD / slug
    try:
        with zipfile.ZipFile(pack) as file:
            if stray := next((n for n in file.namelist() if Path(n).parts[0] not in PACK), None):
                raise Problem(f"{pack} has {stray} in it. A landscape holds only: {', '.join(PACK)}")
            file.extractall(folder)
    except (OSError, zipfile.BadZipFile) as error:
        raise Problem(f"{pack} can't be opened: {error}") from error
    name_photos(folder / "photos", Place(PLACES / slug))


def name_photos(folder, place):
    """Give photographs from before their ids said where they are from, such as 7.webp, the names they have now."""
    ids = {name.partition("-")[2]: name for name in [*place.photos, *(row["photo"] for row in place.wildlife)]}
    for path in folder.glob("*.webp"):
        if path.stem in ids:
            path.replace(path.with_stem(ids[path.stem]))
    thumbs = folder / "thumbs.json"
    if thumbs.exists():
        small = json.loads(thumbs.read_text(encoding="utf-8"))
        thumbs.write_text(json.dumps({ids.get(name, name): picture for name, picture in small.items()}), encoding="utf-8")


def server(slug, port, pack=None, handler=Handler, built=False):
    """Build a place, unless it is `built` already, and return a server that shows it. Several can show one that is built."""
    if pack:
        unpack(slug, pack)
    thumbs = BUILD / slug / "photos" / "thumbs.json"
    if (BUILD / slug / "landscape").is_dir() and not thumbs.exists():  # its photographs can come later
        thumbs.parent.mkdir(exist_ok=True)
        thumbs.write_text("{}", encoding="utf-8")
    missing = [name for name in PACK if not (BUILD / slug / name).is_dir()]
    borrowed = borrow(slug, missing) if missing else set()
    if missing := [name for name in missing if name not in borrowed]:
        raise Problem(
            f"The map needs the ground, trees and photographs of {slug}, and build/{slug}/ has no {' or '.join(missing)} folder. "
            f"Give a file that holds them with --landscape, or make them with: python3 -m pipeline landscape {slug}"
        )
    if not built:
        build(slug)
        if "landscape" not in borrowed:  # or there would be a folder with nothing but walks in it
            write_walks(BUILD / slug / "landscape", Place(PLACES / slug))
    serving = http.server.ThreadingHTTPServer(("127.0.0.1", port), handler)
    serving.borrowed = borrowed
    return serving

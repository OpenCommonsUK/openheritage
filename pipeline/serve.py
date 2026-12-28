"""Shows a place on the map, on this computer."""

import http.server
import zipfile
from pathlib import Path
from urllib.parse import unquote, urlsplit

from .build import BUILD, build
from .place import ROOT
from .shapes import Problem

SITE = ROOT / "site"
PACK = ("landscape", "photos")  # what the buildings stand in: too big for git, and not made here yet


class Handler(http.server.SimpleHTTPRequestHandler):
    """The site, with each place at /place/, and the files the map reads at /places/."""

    def translate_path(self, path):
        parts = [p for p in unquote(urlsplit(path).path).split("/") if p not in ("", ".", "..")]
        if parts[:1] == ["places"]:
            return str(BUILD.joinpath(*parts[1:]))
        if parts[:1] != ["place"]:
            return str(SITE.joinpath(*parts))
        if len(parts) == 2 and parts[1].endswith(".json"):
            return str(BUILD / parts[1].removesuffix(".json") / "place.json")
        if (
            "." not in parts[-1]
            and (len(parts) in (2, 3) or parts[2:3] == ["walk"])
            and (BUILD / parts[1] / "latest.json").is_file()
        ):
            return str(SITE)  # a place's own address shows the map, and so does each thing in it, as on openheritage.uk
        return str(BUILD.joinpath(*parts[1:]))

    def end_headers(self):
        self.send_header("Cache-Control", "no-store")  # so a reload shows the latest build
        super().end_headers()

    def log_request(self, *_):
        pass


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


def server(slug, port, pack=None):
    """Build a place, and return a server that shows it."""
    if pack:
        unpack(slug, pack)
    if missing := [name for name in PACK if not (BUILD / slug / name).is_dir()]:
        raise Problem(
            f"The map needs the ground, trees and photographs of {slug}, and build/{slug}/ has no {' or '.join(missing)} folder. "
            "Give the file that holds them with --landscape"
        )
    build(slug)
    return http.server.ThreadingHTTPServer(("127.0.0.1", port), Handler)

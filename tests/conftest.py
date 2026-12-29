"""Things that several tests use."""

import io
import threading
import zipfile
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

import pytest
from site_answers import publish_into

from pipeline.place import PLACES, Place
from pipeline.scene import Scene


def pytest_collection_modifyitems(items):
    """Side by side, the tests that need the same slow thing go to one core, so that it is only made once."""
    for item in items:
        slow = [name for name in ("clumber", "clumber_park") if name in item.fixturenames]
        if slow and item.config.pluginmanager.hasplugin("xdist"):
            item.add_marker(pytest.mark.xdist_group(slow[0]))


@pytest.fixture
def zipped():
    """A function that makes a zip, as bytes, from names and what is in them."""

    def make(files):
        whole = io.BytesIO()
        with zipfile.ZipFile(whole, "w", zipfile.ZIP_DEFLATED) as archive:
            for name, inside in files.items():
                archive.writestr(name, inside)
        return whole.getvalue()

    return make


@pytest.fixture
def on_the_web(monkeypatch):
    """A function that puts bytes on a web server of its own, which can send part of a file, and returns the address."""
    monkeypatch.setenv("no_proxy", "127.0.0.1")
    files = {}

    class Answer(BaseHTTPRequestHandler):
        def do_GET(self):
            data = files.get(self.path)
            if data is None:
                return self.send_error(404)
            start, end = self.headers["Range"].removeprefix("bytes=").split("-")
            part = data[int(start) : int(end) + 1]
            self.send_response(206)
            self.send_header("Content-Range", f"bytes {start}-{end}/{len(data)}")
            self.send_header("Content-Length", str(len(part)))
            self.end_headers()
            self.wfile.write(part)

        def log_message(self, *_):
            pass

    server = ThreadingHTTPServer(("127.0.0.1", 0), Answer)
    threading.Thread(target=server.serve_forever, daemon=True).start()

    def put(name, data):
        files[f"/{name}"] = data
        return f"http://127.0.0.1:{server.server_port}/{name}"

    yield put
    server.shutdown()
    server.server_close()


@pytest.fixture(scope="session")
def clumber_park():
    """Clumber Park, with nothing drawn yet."""
    return Place(PLACES / "clumber-park")


@pytest.fixture(scope="session")
def clumber(clumber_park):
    """Clumber Park, and a scene with everything in it. Drawing it takes half a minute, so every test shares it."""
    return clumber_park, Scene(clumber_park).everything()


@pytest.fixture(scope="session")
def published(tmp_path_factory, clumber_park):
    """Every file that is published, by its name. Working out what each building covers takes as long as drawing them."""
    return publish_into(tmp_path_factory.mktemp("published"), clumber_park)

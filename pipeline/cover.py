"""Takes the picture of a place that the front page shows, from the map on this computer."""

import io
import subprocess
import tempfile
import threading
from urllib.parse import urlsplit

from .build import BUILD
from .place import PICTURES
from .preview import find_browser
from .serve import SITE, Handler, server
from .shapes import Problem

SIZE = 800, 450
SHARPER = 2  # it is drawn this many times larger, and shrunk
WAIT = 240  # seconds for the map to load. A computer without a graphics card is slow
ASK = "picture"  # an address with this in it gets the map alone, which sends its picture back
SENDS = """<style>
  body > *:not(#stage), #stage > *:not(#map) { display: none !important }
  #stage { position: fixed !important; inset: 0 }
</style>
<script type="module">
  const wait = (ms) => new Promise((r) => setTimeout(r, ms));
  while (!window.heritage) await wait(200);
  await wait(1500); // for it to go to the thing in the address
  const { map } = window.heritage;
  for (const id of ['sel-fill', 'sel-line']) map.setLayoutProperty(id, 'visibility', 'none');
  map.jumpTo({ padding: { left: 0, top: 0, right: 0, bottom: 0 } });
  // The ground gets sharper in steps, so it has to have been ready for a while
  for (let ready = 0; ready < 12; ready++) {
    await wait(250);
    if (!map.areTilesLoaded()) ready = 0;
  }
  // What has been drawn can only be read before the browser shows it
  map.once('render', () => map.getCanvas().toBlob((body) => fetch(location.href, { method: 'POST', body })));
  map.triggerRepaint();
</script>
</head>"""


class Sends(Handler):
    """The map alone, for an address that asks for it, and what it sends back."""

    def do_GET(self):
        if urlsplit(self.path).query != ASK:
            return super().do_GET()
        lines = (SITE / "index.html").read_text(encoding="utf-8").splitlines()
        page = "\n".join(line for line in lines if "tally.js" not in line).replace("</head>", SENDS, 1).encode()
        self.send_response(200)
        self.send_header("Content-Type", "text/html; charset=utf-8")
        self.send_header("Content-Length", str(len(page)))
        self.end_headers()
        self.wfile.write(page)

    def do_POST(self):
        self.server.picture = self.rfile.read(int(self.headers["Content-Length"]))
        self.send_response(204)
        self.end_headers()
        self.server.arrived.set()


def things(slug):
    return sorted(path.stem for path in (BUILD / slug / "thing").glob("*.json"))


def cover(slug, thing=None):
    """Write the picture, seen as the map opens or as it shows one thing in the guide. Returns where it is."""
    from PIL import Image

    browser = find_browser()
    if not browser:
        raise Problem("Install Chrome or Chromium first, or set the CHROME variable to where it is")
    maps = server(slug, 0, handler=Sends)
    if thing and not (BUILD / slug / "thing" / f"{thing}.json").is_file():
        maps.server_close()
        raise Problem(f"There is no {thing} in {slug}. These are its things: {', '.join(things(slug))}")
    maps.arrived = threading.Event()
    threading.Thread(target=maps.serve_forever, daemon=True).start()
    address = f"http://127.0.0.1:{maps.server_port}/place/{slug}{f'/{thing}' if thing else ''}?{ASK}"
    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as folder:
        command = [browser, "--headless", "--no-sandbox", "--force-prefers-reduced-motion", "--remote-debugging-port=0"]
        command += ["--enable-unsafe-swiftshader", "--ignore-gpu-blocklist", f"--user-data-dir={folder}"]
        command += [f"--window-size={SIZE[0] * SHARPER},{SIZE[1] * SHARPER}", address]
        running = subprocess.Popen(command, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        try:
            if not maps.arrived.wait(WAIT):
                raise Problem(f"The map of {slug} didn't finish loading. Look at it with: python3 -m pipeline serve {slug}")
        finally:
            running.terminate()
            running.wait(20)
            maps.shutdown()
            maps.server_close()
    picture = Image.open(io.BytesIO(maps.picture)).convert("RGB")
    # The window can be a little less high than was asked for, so cut to shape
    wide, high = min(picture.width, picture.height * SIZE[0] // SIZE[1]), min(picture.height, picture.width * SIZE[1] // SIZE[0])
    left, top = (picture.width - wide) // 2, (picture.height - high) // 2
    PICTURES.mkdir(parents=True, exist_ok=True)
    path = PICTURES / f"{slug}.webp"
    picture = picture.crop((left, top, left + wide, top + high)).resize(SIZE, Image.Resampling.LANCZOS)
    picture.save(path, "WEBP", quality=82, method=6)
    return path

"""Takes pictures of the finished map, in a browser on this computer that nobody sees."""

import io
import json
import subprocess
import tempfile
import threading
from urllib.parse import parse_qs, urlsplit

from .preview import find_browser
from .serve import SITE, Handler, server
from .shapes import Problem

WINDOW = 1600, 900
WAIT = 240  # seconds for each picture. A computer without a graphics card is slow
ASK = "pictures"  # an address with this in it gets the map alone, which sends its pictures back
SENDS = """<style>
  body > *:not(#stage), #stage > *:not(#map) { display: none !important }
  #stage { position: fixed !important; inset: 0 }
</style>
<script type="module">
  const SHOTS = [];
  const EYE = 1.6; // metres from the ground to a camera
  const wait = (ms) => new Promise((r) => setTimeout(r, ms));
  while (!window.heritage) await wait(200);
  await wait(1500); // for it to go to the thing in the address
  const { map } = window.heritage;
  for (const id of ['sel-fill', 'sel-line']) map.setLayoutProperty(id, 'visibility', 'none');
  const settled = async () => {
    // The ground gets sharper in steps, so it has to have been ready for a while
    for (let ready = 0; ready < 12; ready++) {
      await wait(250);
      if (!map.areTilesLoaded()) ready = 0;
    }
  };
  const still = { padding: { left: 0, top: 0, right: 0, bottom: 0 } };
  for (const [i, shot] of SHOTS.entries()) {
    if (shot.view) map.jumpTo({ ...shot.view, ...still });
    else if (shot.eye) {
      map.setMaxZoom(26);
      map.setMaxPitch(179);
      map.setCenterClampedToGround(false); // or it looks at the ground below the thing
      map.setVerticalFieldOfView(shot.angle);
      const [x, y, high] = shot.at;
      map.jumpTo({ center: [x, y], zoom: 18, pitch: 0, ...still });
      await settled();
      // How much higher or lower the ground is there than where the thing stands
      const up = (map.queryTerrainElevation(shot.eye) ?? 0) - (map.queryTerrainElevation([x, y]) ?? 0);
      map.jumpTo({ ...map.calculateCameraOptionsFromTo(shot.eye, shot.ground + up + EYE, [x, y], high), ...still });
    } else map.jumpTo(still);
    await settled();
    // What has been drawn can only be read before the browser shows it
    const body = await new Promise((r) => {
      map.once('render', () => map.getCanvas().toBlob(r));
      map.triggerRepaint();
    });
    await fetch(`${location.pathname}?number=${i}`, { method: 'POST', body });
  }
</script>
</head>"""


class Sends(Handler):
    """The map alone, for an address that asks for it, and what it sends back."""

    def do_GET(self):
        if urlsplit(self.path).query != ASK:
            return super().do_GET()
        script = SENDS.replace("SHOTS = []", f"SHOTS = {json.dumps(self.server.shots)}")
        lines = (SITE / "index.html").read_text(encoding="utf-8").splitlines()
        page = "\n".join(line for line in lines if "tally.js" not in line).replace("</head>", script, 1).encode()
        self.send_response(200)
        self.send_header("Content-Type", "text/html; charset=utf-8")
        self.send_header("Content-Length", str(len(page)))
        self.end_headers()
        self.wfile.write(page)

    def do_POST(self):
        number = int(parse_qs(urlsplit(self.path).query)["number"][0])
        self.server.pictures[number] = self.rfile.read(int(self.headers["Content-Length"]))
        self.send_response(204)
        self.end_headers()
        self.server.arrived[number].set()

    def log_error(self, *_):
        pass


def pictures(slug, shots, thing=None):
    """Pictures of the map of a place, one for each shot, as wide and high as the window or nearly.

    A shot is empty for the map as it opens, or as it opens on `thing`. It can have a `view`, as in the guide, or an `eye`
    at a longitude and latitude, that looks `at` something with a height above the sea too. Then it needs the height of the
    `ground` where that stands, and the `angle` in degrees that the window shows from bottom to top.
    """
    from PIL import Image

    browser = find_browser()
    if not browser:
        raise Problem("Install Chrome or Chromium first, or set the CHROME variable to where it is")
    maps = server(slug, 0, handler=Sends)
    maps.shots, maps.pictures, maps.arrived = shots, {}, [threading.Event() for _ in shots]
    threading.Thread(target=maps.serve_forever, daemon=True).start()
    address = f"http://127.0.0.1:{maps.server_port}/place/{slug}{f'/{thing}' if thing else ''}?{ASK}"
    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as folder:
        command = [browser, "--headless", "--no-sandbox", "--force-prefers-reduced-motion", "--remote-debugging-port=0"]
        command += ["--enable-unsafe-swiftshader", "--ignore-gpu-blocklist", f"--user-data-dir={folder}"]
        command += [f"--window-size={WINDOW[0]},{WINDOW[1]}", address]
        running = subprocess.Popen(command, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        try:
            for number, arrived in enumerate(maps.arrived):
                if not arrived.wait(WAIT):
                    raise Problem(f"The map of {slug} didn't finish loading. Look at it with: python3 -m pipeline map {slug}")
                yield Image.open(io.BytesIO(maps.pictures[number])).convert("RGB")
        finally:
            running.terminate()
            running.wait(20)
            maps.shutdown()
            maps.server_close()


def cut(picture, wide, high):
    """The middle of a picture, in the shape that is wide by high. The window can be a little less high than was asked for."""
    width, height = min(picture.width, picture.height * wide // high), min(picture.height, picture.width * high // wide)
    left, top = (picture.width - width) // 2, (picture.height - height) // 2
    return picture.crop((left, top, left + width, top + height))

"""Getting things from the web: whole answers, files that are saved, and parts of a big zip without the rest of it."""

import http.client
import io
import shutil
import struct
import time
import urllib.error
import urllib.request
import zipfile
import zlib

AGENT = {"User-Agent": "openheritage-landscape/1.0"}
CUT_OFF = (urllib.error.URLError, http.client.HTTPException, TimeoutError, ConnectionError)


def ask(address, data=None, kind="application/json", tries=4, headers=None):
    """What an address answers, trying again after a pause if it fails."""
    request = urllib.request.Request(address, data=data, headers={**AGENT, "Content-Type": kind, **(headers or {})})
    for left in reversed(range(tries)):
        try:
            with urllib.request.urlopen(request, timeout=180) as answer:
                return answer.read()
        except CUT_OFF:
            if not left:
                raise
            time.sleep(10 * (tries - left))


def save(address, path, tries=4):
    """Downloads a file, unless it is here already. A download that is cut short never gets the file's own name."""
    if path.exists():
        return
    path.parent.mkdir(parents=True, exist_ok=True)
    part = path.with_name(path.name + ".part")
    for left in reversed(range(tries)):
        try:
            with urllib.request.urlopen(urllib.request.Request(address, headers=AGENT), timeout=300) as answer:
                size = int(answer.headers.get("Content-Length") or 0)
                with open(part, "wb") as file:
                    shutil.copyfileobj(answer, file, 1 << 20)
            if size and part.stat().st_size != size:
                raise ConnectionError(f"{address} stopped after {part.stat().st_size:,} of {size:,} bytes")
            part.rename(path)
            return
        except CUT_OFF:
            if not left:
                part.unlink(missing_ok=True)
                raise
            time.sleep(10 * (tries - left))


class FarZip:
    """A zip on the web, read without downloading the whole of it. Several threads can read one at the same time."""

    def __init__(self, address):
        far = _Far(address)
        self.address = far.address
        with zipfile.ZipFile(io.BufferedReader(far, 1 << 16)) as archive:
            self.inside = {each.filename: each for each in archive.infolist() if not each.is_dir()}

    def __iter__(self):
        return iter(self.inside)

    def read(self, name):
        about = self.inside[name]
        data = self._unpacked(about, about.compress_size)
        if zlib.crc32(data) != about.CRC:
            raise ConnectionError(f"{name} in {self.address} came back damaged")
        return data

    def start(self, name):
        """The first few hundred bytes of a file, or more."""
        return self._unpacked(self.inside[name], 600)

    def _unpacked(self, about, size):
        # Its own heading comes first, which has the name again and a few bytes more that the index doesn't count.
        first, room = about.header_offset, 30 + len(about.filename.encode()) + 200
        data = ask(self.address, headers={"Range": f"bytes={first}-{first + room + size - 1}"})
        begin = 30 + sum(struct.unpack_from("<HH", data, 26))
        data = data[begin : begin + size]
        return data if about.compress_type == zipfile.ZIP_STORED else zlib.decompressobj(-15).decompress(data)


class _Far(io.RawIOBase):
    """A file on the web, read a piece at a time."""

    def __init__(self, address):
        request = urllib.request.Request(address, headers={**AGENT, "Range": "bytes=0-0"})
        with urllib.request.urlopen(request, timeout=180) as answer:
            self.address = answer.url  # after any redirect, so that every piece doesn't have to be sent on again
            self.size = int(answer.headers["Content-Range"].split("/")[-1])
        self.at = 0

    def readable(self):
        return True

    def seekable(self):
        return True

    def tell(self):
        return self.at

    def seek(self, offset, whence=io.SEEK_SET):
        self.at = offset + {io.SEEK_SET: 0, io.SEEK_CUR: self.at, io.SEEK_END: self.size}[whence]
        return self.at

    def readinto(self, into):
        last = min(self.at + len(into), self.size) - 1
        if last < self.at:
            return 0
        piece = ask(self.address, headers={"Range": f"bytes={self.at}-{last}"})
        into[: len(piece)] = piece
        self.at += len(piece)
        return len(piece)

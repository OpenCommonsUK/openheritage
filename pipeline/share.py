"""The pictures that show where a link to a page is shared, in messages and on social media.

There is one for each place, and one for each thing in a model that has a photograph. A place with a model shows the picture
of it that the front page has, and anything else shows its first photograph, with who took it written along the bottom,
because the picture is seen without the page. site/worker/index.js uses the site's own picture for whatever has none.

They are JPEG because not every app shows WebP, and all one size. Some apps cut out the square in the middle, so a photograph
that is too tall to fill the picture is all shown, in the middle, over a blurred copy of itself.
"""

import hashlib
import io
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from .inside import drawn_in
from .place import PICTURES

NAME = "share.json"  # what each picture was made from and its credit, by the end of the page's address
SIZE = 1200, 630
WIDE = 1.45  # a photograph that is at least this many times as wide as it is high fills the picture, and loses a little
FONT = Path(__file__).parent / "fonts" / "inter.ttf"
LETTERS = 22  # pixels
DRAWN = "1"  # change this when the drawing changes, so that all of them are made again
NAMES = {"CC0-1.0": "CC0", "LicenseRef-public-domain": "public domain"}


def wanted(bucket, shown, photos):
    """Every picture there should be, as {page: (where to get it, its credit)}. A path is in git, and a name is in the bucket.

    `shown` are the places on the map, and `photos` the photographs of the places with no model, by place.
    """
    found = {slug: (_photo(slug, some[0]["id"]), credit(some[0]["creator"], some[0]["license"])) for slug, some in photos.items()}
    for slug in sorted(shown):
        page = bucket.read(f"place/{slug}/model/page.json")[0] or {}
        for thing in [*page.get("guide", []), *page.get("others", [])]:
            ours = [(name, page["photos"].get(name, {})) for name in map(str, thing.get("photos", []))]
            if first := next(((name, photo) for name, photo in ours if photo.get("width")), None):  # others are only linked to
                name, photo = first
                found[f"{slug}/{thing['id']}"] = _photo(slug, name), credit(photo["by"], photo["license"])
    for slug in sorted({*shown, *drawn_in(shown)}):
        if (path := PICTURES / f"{slug}.webp").exists():
            found[slug] = path, None
    return found


def send(bucket, shown, photos, write):
    """Make and send the pictures that are new or different. Returns the list of all that are there, or None if it is the same."""
    before = bucket.read(NAME)[0] or {}

    def one(each):
        page, (source, by) = each
        ours = isinstance(source, Path)
        body = source.read_bytes() if ours else None
        made = hashlib.sha256(repr((DRAWN, hashlib.sha256(body).hexdigest() if ours else source, by)).encode()).hexdigest()[:6]
        if before.get(page, {}).get("version", "")[:6] != made:  # older ones were longer
            if not (body := body or bucket.picture(source)):
                return page, None
            write(address(page), draw(body, by))
        return page, {"version": made} | ({"credit": by} if by else {})

    with ThreadPoolExecutor(16) as pool:
        there = dict(pool.map(one, wanted(bucket, shown, photos).items()))
    if missing := [page for page, about in there.items() if not about]:
        print(f"{len(missing)} pages have no picture for links to them, because the photograph isn't there: {missing[:5]}")
    there = {page: there[page] for page in sorted(there) if there[page]}
    return there if there != before else None


def address(page):
    """Such as place/conwy-castle/share.jpg, and place/conwy-castle/share/mussel-sculpture.jpg for a thing in it."""
    slug, _, thing = page.partition("/")
    return f"place/{slug}/share/{thing}.jpg" if thing else f"place/{slug}/share.jpg"


def credit(by, spdx):
    licence = NAMES.get(spdx) or (
        f"CC {spdx[3:].rsplit('-', 1)[0]} {spdx.rsplit('-', 1)[1]}" if spdx.startswith("CC-BY") else spdx
    )
    return f"Photo: {licence if by in ('', 'Unknown') else f'{by}, {licence}'}"


def draw(body, by=None):
    from PIL import Image, ImageFilter, ImageOps

    with Image.open(io.BytesIO(body)) as opened:
        picture = opened.convert("RGB")
    whole = ImageOps.fit(picture, SIZE, Image.Resampling.LANCZOS)
    if picture.width / picture.height < WIDE:
        whole = whole.filter(ImageFilter.GaussianBlur(30)).point(lambda value: value * 0.7)
        across = round(picture.width * SIZE[1] / picture.height)
        whole.paste(picture.resize((across, SIZE[1]), Image.Resampling.LANCZOS), ((SIZE[0] - across) // 2, 0))
    if by:
        whole = _signed(whole, by)
    packed = io.BytesIO()
    whole.save(packed, "JPEG", quality=82, optimize=True, progressive=True)
    return packed.getvalue()


def _signed(picture, words):
    """With the words in a dark box at the bottom, in the middle, where few apps cut them off."""
    from PIL import Image, ImageDraw, ImageFont

    font = ImageFont.truetype(FONT, LETTERS)
    middle, bottom = SIZE[0] / 2, SIZE[1] - 14
    left, _, right, _ = font.getbbox(words)
    half = min((right - left) / 2 + 14, middle)
    over = Image.new("RGBA", SIZE)
    pen = ImageDraw.Draw(over)
    pen.rounded_rectangle((middle - half, bottom - LETTERS - 16, middle + half, bottom), 8, (0, 0, 0, 150))
    pen.text((middle, bottom - LETTERS / 2 - 8), words, "white", font, anchor="mm")
    return Image.alpha_composite(picture.convert("RGBA"), over).convert("RGB")


def _photo(slug, name):
    return f"place/{slug}/photo/{name}.webp"

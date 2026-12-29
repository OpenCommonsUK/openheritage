"""The words that say how something is known: `how`, and the `note` of a guess. They are Markdown, and become HTML on the map.

Only links, *slanted* and **bold** words are read, because each text is a sentence or two in one paragraph. A link goes to
a photograph by its id in photos.csv, to a source by its name in datapackage.json, or to an address that begins https://.
"""

import html
import re

LINK = re.compile(r"\[([^\[\]]+)\]\(([^()\s]+)\)")
STRONG, SLANTED = re.compile(r"\*\*(?=\S)([^*]+)(?<=\S)\*\*"), re.compile(r"\*(?=\S)([^*]+)(?<=\S)\*")
ADDRESS = re.compile(r"https://[^\s\"<>()\[\]]+")
LEFT_OVER = re.compile(r"[\[\]<>`*]|^\s*(#|[-+] |\d+\. )|\n")


def address(place, target):
    """Where a link goes, or None if it is nowhere we know."""
    if ADDRESS.fullmatch(target):
        return target
    if target in place.photos:
        found = place.photos[target]["source"]
    else:
        found = next((source["path"] for source in place.package["sources"] if source["name"] == target), None)
    if found and found.startswith("https://"):
        return found.replace("(", "%28").replace(")", "%29").replace(" ", "%20")
    return None


def with_addresses(place, text):
    """The same Markdown, with every link's address in full, so that it can be read without the place's other files."""
    return LINK.sub(lambda m: f"[{m[1]}]({address(place, m[2]) or m[2]})", text)


def facts_with_addresses(place, tags):
    """The facts about something, or about a part of it, with every link's address in full."""
    tags = dict(tags)
    if "how" in tags:
        tags["how"] = with_addresses(place, tags["how"])
    if "evidence" in tags:
        tags["evidence"] = {
            what: {**known, "note": with_addresses(place, known["note"])} if "note" in known else known
            for what, known in tags["evidence"].items()
        }
    return tags


def as_html(place, text):
    """One paragraph's worth of HTML, without the paragraph. Everything that isn't ours is escaped."""
    links = []

    def keep(found):
        if not (to := address(place, found[2])):
            return found[1]
        links.append(f'<a href="{html.escape(to)}" target="_blank" rel="noopener">')
        return f"\0{len(links) - 1}\0{found[1]}\0/\0"  # so that a * in an address isn't read as Markdown

    text = html.escape(LINK.sub(keep, text.replace("\0", "")), quote=False)
    text = SLANTED.sub(r"<em>\1</em>", STRONG.sub(r"<strong>\1</strong>", text))
    return re.sub(r"\0(\d+)\0", lambda m: links[int(m[1])], text).replace("\0/\0", "</a>")


def faults(place, text):
    """What is wrong with a text, in words."""
    for _, target in LINK.findall(text):
        if not address(place, target):
            yield (
                f"links to {target!r}, which isn't a photograph in photos.csv, a source in datapackage.json or an address "
                "that begins https://"
            )
    if "![" in text:
        yield "has a picture in it, which isn't shown. Link to it instead, without the !"
    if left := LEFT_OVER.search(SLANTED.sub(r"\1", STRONG.sub(r"\1", LINK.sub(r"\1", text)))):
        yield (
            f"has {left[0].strip() or 'a new line'!r}, which isn't read. It is one paragraph of Markdown, with only links such as "
            "[a photograph](commons-13926973), *slanted* and **bold** words. In an address, write ( as %28 and ) as %29"
        )

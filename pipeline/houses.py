"""What an ordinary building looks like, where nobody has recorded it.

A survey says where a building stands and how high it is, but not its colour, or what its windows and doors are like. If all of
them were given the same ones, a town would look like one house many times over. So these are chosen for each, from what is
common in Britain. A choice goes by the building's id and by where it stands, so it is the same every time, and houses in one
street are more alike than those in another. None of it is known, and the downloads say so.
"""

from hashlib import sha256
from typing import NamedTuple

STREET = 70  # metres across a patch where most of the houses are built alike
ALIKE = 0.7  # how many of the houses in a patch are
BIG = 300, 12  # square metres, and metres to the far wall: a building that is more than this isn't a house

# (how many in a hundred, material) for what most buildings of a place are made of. None is what the place has itself, which
# counts for more where somebody chose it from photographs of the place.
CHOSEN = 3  # times as many
WALLS = {
    "brick": ((52, None), (12, "dark-red-brick"), (12, "old-red-brick"), (9, "orange-brick"), (7, "brown-brick"), (8, "white-render")),
    "render": ((34, None), (46, "white-render"), (4, "cream-render"), (4, "pale-pink-render"), (4, "pale-blue-render"), (8, "old-red-brick")),
    "stone": ((82, None), (9, "render"), (9, "white-render")),
    "granite": ((66, None), (24, "white-render"), (10, "render")),
}  # fmt: skip
ROOFS = {
    "slate": ((68, None), (28, "dark-slate"), (4, "weathered-slate")),
    "clay-tile": ((50, None), (18, "weathered-clay-tile"), (18, "brown-clay-tile"), (14, "dark-clay-tile")),
}
PAINTED = {"pale-pink-render", "pale-blue-render", "cream-render"}  # one house at a time, and never a whole street
DOORS = (28, "door"), (24, "navy-door"), (24, "red-door"), (24, "white-door")


class Windows(NamedTuple):
    """The windows of one building."""

    material: str = "sash-window"
    width: float = 1.02  # metres, at most
    share: float = 0.40  # of the wall between one window and the next, at most
    height: float = 1.62  # metres, at most
    bay: float = 3.2  # metres from one window to the next
    head: bool = True  # whether there is a lintel over each, or a surround
    ends: bool = True  # whether the end walls have any


SASH = Windows()
KINDS = (45, SASH), (35, Windows("casement-window", 1.25, 0.42, 1.2, 3.5)), (20, Windows("wide-window", 1.9, 0.5, 1.25, 4.2, head=False))
STRIP = Windows("wide-window", 3.0, 0.7, 1.35, 4.0, head=False)  # for an office, a school or a shop


class Look(NamedTuple):
    materials: dict  # the material to draw in place of each of ours
    door: str
    windows: Windows


def look(name, x, y, usual, size=(0, 0)):
    """How to draw the building with this id at this point on the grid.

    `usual` is the place's own kind of brick, stone or tile, where it has one. `size` is the area of its largest block, and how
    far apart that one's nearest walls are.
    """
    patch = f"{x // STREET:.0f} {y // STREET:.0f}"

    def pick(what, choices):
        """The same as most of the street, or its own."""
        if _chance(name, what, "alike") < ALIKE:
            street = _pick(_chance(patch, what), choices)
            if street not in PAINTED:
                return street
        return _pick(_chance(name, what), choices)

    def material(what, ours, choices):
        own = usual.get(ours, ours)
        if own != ours:
            choices = [(share * CHOSEN if other is None else share, other) for share, other in choices]
        return pick(what, choices) or own

    materials = {ours: material("walls", ours, choices) for ours, choices in WALLS.items()}
    materials |= {ours: material("roof", ours, choices) for ours, choices in ROOFS.items()}
    if materials["brick"] == "white-render":
        materials["brick-lintel"] = "white-render"
    big = size[0] > BIG[0] and size[1] > BIG[1]
    windows = STRIP if big else pick("windows", KINDS)._replace(ends=_chance(name, "ends") < 0.5)
    return Look(materials, _pick(_chance(name, "door"), DOORS), windows)


def _chance(*words):
    """A number from 0 to 1 that is always the same for the same words."""
    return int.from_bytes(sha256(" ".join(words).encode()).digest()[:6]) / 2**48


def _pick(chance, choices):
    left = chance * sum(share for share, _ in choices)
    for share, choice in choices:
        left -= share
        if left < 0:
            return choice
    return choices[-1][1]

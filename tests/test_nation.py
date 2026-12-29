"""The picture of the whole country, and the numbers that the map shares with what painted it."""

import json
import re

import numpy as np
import pytest

pytest.importorskip("rasterio")  # only somebody who makes landscapes has it

from pipeline import nation
from pipeline.landscape import country, tiles
from pipeline.place import ROOT

GROUND = (ROOT / "site/public/js/ground.js").read_text(encoding="utf-8")


def numbers(name):
    return [float(n) for n in re.search(rf"\b{name} = \[([^\]]+)\]", GROUND)[1].split(",")]


def test_every_tile_that_is_listed_is_there():
    names = json.loads((nation.PICTURES / "tiles.json").read_text(encoding="utf-8"))
    wanted = {"{}_{}_{}.webp".format(zoom, *(int(n) // 2 for n in at.split("_"))) for zoom, at in (n.split("/") for n in names)}
    assert wanted == {path.name for path in (nation.PICTURES / "tiles").iterdir()}


def test_the_map_knows_the_colours_of_a_places_sea():
    deep, shallow = (np.round(each.ravel() * 255) for each in (country.DEEP, country.SHALLOW))
    assert numbers("DEEP") == deep.tolist()
    assert numbers("PALER") == (shallow - deep).tolist()


def test_the_map_knows_how_far_the_surroundings_reach():
    assert f"const AROUND = {tiles.AROUND}," in GROUND


def test_the_sea_round_the_picture_is_the_same():
    for name in ("main.js", "ground.js"):
        assert nation.SEA in (ROOT / "site/public/js" / name).read_text(encoding="utf-8")


def test_a_rock_far_out_has_next_to_no_pale_sea_round_it():
    land = np.zeros((2048, 2048), bool)
    land[1000:1008, 1000:1008] = True
    alone = nation._sea(land)[:, 1024, 1024]
    land[600:1400, 200:1000] = True
    beside = nation._sea(land)[:, 1024, 1024]
    deep = nation.colour(nation.SEA).ravel()
    assert np.abs(alone - deep).max() < 0.02 < np.abs(beside - deep).max()

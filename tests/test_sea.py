"""The sea around a place on the coast: where it starts, and what is drawn there."""

from types import SimpleNamespace

import numpy as np
import pytest

from pipeline.landscape import tiles
from pipeline.landscape.grids import filled

ROUGH, SHORE, SCENE_END = 125, 135, 225  # columns of 20 m: the coast by the heights, the real one, and where the scene ends
SEA, LAND, SAND, ROCK, MUD = (110, 235, 280), (600, 900, 500), (300, 620, 520), (800, 800, 700), (1100, 900, 600)

SHADED = 30, 45  # a rock in the sea, as dark as water in every picture: its row and column of 20 m in the place


@pytest.fixture
def job(tmp_path, monkeypatch):
    """A straight shore with land in the west, in two satellite pictures that end before the surroundings do."""
    monkeypatch.setattr(tiles, "AROUND", 2000)
    monkeypatch.setattr(tiles, "COUNTRY", tmp_path)
    np.savez(tmp_path / "country.npz", heights=np.zeros((8, 8), "f4"))
    rough = np.zeros((250, 250), "f4")
    rough[:, ROUGH:] = 1
    monkeypatch.setattr(tiles, "_from_country", lambda *_: rough)
    picture = np.empty((3, 250, 250), "f4")
    picture[:] = np.array(SEA)[:, None, None]
    picture[:, :, :SHORE] = np.array(LAND)[:, None, None]
    picture[0, 5::10, SHORE + 2 :: 10] *= 1.25  # waves
    picture[2, 5::10, SHORE + 2 :: 10] *= 0.5
    picture[:, 60:62, SHORE + 5 : SHORE + 7] = np.array(ROCK)[:, None, None]
    picture[:, 150:170, SHORE:160] = np.array(SAND)[:, None, None]
    spring, summer = picture.copy(), picture.copy()
    spring[:, 200:220, 170:200] = np.array(SAND)[:, None, None]  # weed or mud, which is gone in the summer
    for colours in (spring, summer):
        colours[:, :, SCENE_END:] = 0
        colours[:, 100:120, SHORE : SHORE + 8] = np.array(MUD)[:, None, None]
    infrared = np.full((1, 250, 250), 120, "f4")
    infrared[:, :, :SHORE] = 3000
    infrared[:, 60:62, SHORE + 5 : SHORE + 7] = 2500
    infrared[:, 5::10, SHORE + 2 :: 10] = 700
    infrared[:, :, SCENE_END:] = 0
    pictures = {"spring-around": spring, "summer-around": summer, "spring-infrared": infrared, "summer-infrared": infrared}
    np.savez(tmp_path / "satellite.npz", **pictures)
    ground = np.full((1000, 1000), 1.5, "f4")  # waves
    ground[SHADED[0] * 20 : SHADED[0] * 20 + 20, SHADED[1] * 20 : SHADED[1] * 20 + 20] = 12
    np.savez(tmp_path / "laser.npz", ground=ground)
    grid = SimpleNamespace(crs=None)
    return SimpleNamespace(extent=(2000, 2000, 3000, 3000), grid=grid, downloads=tmp_path, work=tmp_path, settings={"sea": 0})


def test_the_satellite_says_where_the_shore_is(job):
    sea = tiles.coast(job)
    assert not sea[:, :SHORE].any(), "the heights put the sea 200 m too far in"
    assert not sea[60:62, SHORE + 5 : SHORE + 7].any(), "a rock is land"
    rock = 100 + SHADED[0], 100 + SHADED[1]
    assert not sea[rock], "the survey says that it stands 12 m high"
    sea[60:62, SHORE + 5 : SHORE + 7] = sea[rock] = True
    assert sea[:, SHORE:].all(), "waves and red mud are not land, and the sea goes on where the picture ends"


def test_a_place_inland_has_no_sea(job, monkeypatch):
    monkeypatch.setattr(tiles, "_from_country", lambda *_: np.zeros((250, 250), "f4"))
    sea = tiles.coast(job)
    assert not sea.any() and not tiles.offshore(job, sea)(np.array([2500.0]), np.array([2500.0])).any()


def test_the_sea_is_painted_except_over_sand(job):
    shown = tiles.offshore(job, tiles.coast(job))

    def at(row, column):
        return shown(np.array([column * 20.0 + 10]), np.array([5000 - row * 20.0 - 10]))[0]

    assert at(100, SHORE - 3) == 0 < at(100, SHORE + 2) < 1, "it starts at the shore, bit by bit"
    assert at(100, 180) == pytest.approx(1) and at(100, 235) == pytest.approx(1), "with no line where the scene ends"
    assert at(160, 150) < 0.05, "sand shows through shallow water"
    assert at(210, 185) == pytest.approx(1), "but only if it does in both pictures"


def test_a_scene_fades_before_its_edge():
    colours = np.full((3, 200, 200), 300, "f4")
    assert (tiles.covered(colours) == 1).all()
    colours[:, :, 150:] = 0
    shown = tiles.covered(colours)[100]
    assert (shown[150:] == 0).all() and shown[149] < 0.05 and (shown[:100] == 1).all() and (np.diff(shown) <= 0).all()


def test_the_sea_bed_is_under_the_sea_everywhere():
    ground = np.full((4, 25), 12.0)  # heights that put a cliff out at sea, where the satellite knows better
    known = np.zeros(ground.shape, bool)
    known[:, :10] = True
    bed = tiles._under_sea(ground, 100, -0.3, known)
    assert (bed[:, :10] < -0.3).all() and (bed[:, 10:] == 12).all()

    heights = np.zeros((16, 24), "f4")
    heights[:8, :8] = 80
    heights[8:, 7] = 8
    assert tiles._nation(heights, True).tolist() == [[80, -15, -15], [1, -15, -15]]
    assert tiles._nation(heights, False).tolist() == [[80, 0, 0], [1, 0, 0]]


def test_the_bed_that_was_made_up_goes_on_falling():
    ground = np.tile(np.r_[np.full(5, 10.0), -0.3 - np.linspace(0.5, 3, 5), np.full(590, -3.3)], (4, 1))
    bed = tiles._deeper(ground, 2, -0.3)
    assert (bed[:, :9] == ground[:, :9]).all(), "the shore stays as it was"
    assert (np.diff(bed[0, 9:]) <= 0).all() and bed.min() == pytest.approx(-15.3)


def test_waves_in_the_photograph_are_not_painted_on_the_shore():
    from pipeline.landscape.ground import _without_waves

    ground = np.tile(np.r_[np.full(40, 6.0), np.linspace(5, -1.3, 40), np.full(40, -3.3)], (30, 1))
    photo = np.empty((3, *ground.shape), "f4")
    photo[:] = np.array([0.5, 0.45, 0.35])[:, None, None]
    waterline = np.flatnonzero(ground[0] > 1)[-1]  # a wave was 1.3 m up the shore
    photo[:, :, waterline:] = np.array([0.1, 0.16, 0.24])[:, None, None]
    drawn = _without_waves(photo, ground, -0.3, 1)[:, 15]
    dry, shore, deep = drawn[:, waterline - 8], drawn[:, waterline + 4], drawn[:, 110]
    wide = np.where(ground < 1, 0.5, ground)  # a flat shore, all under a wave
    assert _without_waves(photo, wide, -0.3, 1)[:, 15, 115] == pytest.approx(np.array([0.5, 0.45, 0.35]) * 0.62, abs=0.02)
    assert dry == pytest.approx([0.5, 0.45, 0.35], abs=0.01) and deep == pytest.approx([0.1, 0.16, 0.24], abs=0.01)
    assert shore[0] > shore[2] and 0.4 < shore[0] / dry[0] < 0.8, "wet rock has the colour of the rock beside it, but darker"


def test_a_survey_that_stops_out_at_sea_goes_on_as_sea():
    """The usual height of Sidmouth is 60 m, and that stood in the sea as a wall."""
    survey = np.full((40, 2000), np.nan, "f4")
    survey[:, :500], survey[:, 500:1000] = 60, -2
    assert np.allclose(filled(survey)[:, 1000:], -2, atol=0.1)


@pytest.mark.parametrize("shore", [15, 125, 250], ids=["an island", "a coast", "inland"])
def test_the_sea_does_not_change_the_colour_of_the_country(shore):
    """Around Cromwell's Castle, which is nearly all sea, it turned the whole country red."""
    land = np.zeros((250, 250), bool)
    land[:, :shore] = land[:shore] = True
    satellite, country = (
        np.where(land, *(np.array(colour, "f4")[:, None, None] for colour in colours))
        for colours in (((0.40, 0.44, 0.32), (0.22, 0.26, 0.24)), ((0.38, 0.40, 0.30), (0.06, 0.17, 0.23)))
    )
    wanted = np.array([0.40 / 0.38, 0.44 / 0.40, 0.32 / 0.30]) ** 0.92
    assert tiles.likeness(satellite, country, land) == pytest.approx(wanted, rel=1e-3)


def test_without_enough_land_the_country_keeps_its_colours():
    land = np.zeros((250, 250), bool)
    land[100:104, 100:104] = True
    grey = np.full((3, 250, 250), 0.5, "f4")
    assert tiles.likeness(grey, grey * 0.5, land).tolist() == [1, 1, 1]

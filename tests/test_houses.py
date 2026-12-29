"""How ordinary buildings look, where nobody has recorded it."""

from collections import Counter

from pipeline import houses
from pipeline.place import Library
from pipeline.survey_shapes import USUAL

STREET = [(f"w{number}", 400_000 + number * 9.0, 300_000.0) for number in range(400)]


def test_a_building_always_looks_the_same_and_a_town_is_varied():
    looks = [houses.look(*house, {}) for house in STREET]
    assert looks == [houses.look(*house, {}) for house in STREET]
    for ours, choices in (houses.WALLS | houses.ROOFS).items():
        assert {each.materials[ours] for each in looks} >= {other for share, other in choices if share > 5 and other}
    assert len({each.door for each in looks}) == len(houses.DOORS) and len({each.windows.material for each in looks}) == 3


def test_what_a_place_says_it_is_made_of_is_the_most_common():
    usual = {"stone": "dark-stone", "brick": "old-brick", "clay-tile": "dark-clay-tile"}
    assert set(usual) == set(USUAL.values()), "a new kind needs choices of its own"
    looks = [houses.look(*house, usual).materials for house in STREET]
    for ours, own in usual.items():
        assert Counter(look[ours] for look in looks)[own] > len(looks) / 2


def test_a_big_building_has_the_windows_of_an_office_and_not_of_a_house():
    assert houses.look(*STREET[0], {}, (900, 25)).windows == houses.STRIP
    assert houses.look(*STREET[0], {}, (900, 9)).windows != houses.STRIP  # a long row of cottages


def test_everything_that_is_chosen_is_in_the_library():
    chosen = {name for table in (houses.WALLS, houses.ROOFS) for choices in table.values() for _, name in choices if name}
    chosen |= {door for _, door in houses.DOORS} | {houses.STRIP.material} | {windows.material for _, windows in houses.KINDS}
    assert chosen <= set(Library().materials)

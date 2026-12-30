"""The ids that kinds of plant have in other lists."""

from pipeline import check
from pipeline.place import SHARED, Library

PLANTS = Library().plants


def ids_of(plant):
    report = check.Report()
    check.check_plant_ids(SHARED / "plants/a/plant.json", plant, report)
    return report.problems


def test_ids_of_plants_say_which_name_they_are_for():
    one = {"scientificName": "Taxus baccata", "identifiers": [{"scheme": "col", "id": "5527N"}]}
    assert ids_of(one) == []
    two = {**one, "scientificName": "Quercus robur / petraea"}
    assert "Quercus robur, Quercus petraea" in ids_of(two)[0]
    assert ids_of({**two, "identifiers": [{"scheme": "col", "id": "4R5SK", "name": "Quercus petraea"}]}) == []
    assert "second col id" in ids_of({**one, "identifiers": one["identifiers"] * 2})[0]


def test_plants_with_the_same_name_have_the_same_ids():
    ids = {}
    for plant in PLANTS.values():
        if "scientificName" in plant:
            assert ids.setdefault(plant["scientificName"], plant["identifiers"]) == plant["identifiers"]

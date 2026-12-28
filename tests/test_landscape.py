"""The landscape: which steps are done again, and how a garden is planted."""

import json

import numpy as np
import pytest

from pipeline.check import Report, check_garden_files, check_plants
from pipeline.landscape import steps
from pipeline.place import PLACES, Place
from pipeline.shapes import Problem
from pipeline.upgrade import newest

GARDEN = PLACES / "clumber-park/gardens/walled-garden.geojson"


@pytest.fixture
def ran(tmp_path, monkeypatch):
    """The steps that were done, without doing them. `ran.change` changes a field of place.json."""
    from pipeline import landscape

    done = []
    settings = json.loads((PLACES / "clumber-park/place.json").read_text())
    for name, folder in {"BUILD": "", "DOWNLOADS": "downloads", "WORK": "work", "COUNTRY": "downloads/country"}.items():
        monkeypatch.setattr(landscape, name, tmp_path / folder)
        if hasattr(steps, name):
            monkeypatch.setattr(steps, name, tmp_path / folder)
    monkeypatch.setattr(steps, "find_spec", lambda name: True)
    monkeypatch.setattr(Place, "settings", settings)

    def pretend(name, slug):
        done.append(name)
        folder = tmp_path / ("downloads/clumber-park" if steps.STEPS[name].downloads else "work/clumber-park")
        made = folder / {"fetch": "osm.json", "satellite": "satellite.npz"}.get(name, f"{name}.npy")
        if not made.exists() or not steps.STEPS[name].downloads:
            made.write_text(name)
        return 1.5

    monkeypatch.setattr(steps, "_apart", pretend)

    class Ran:
        folder = tmp_path
        change = staticmethod(settings.update)

        def __call__(self, *wanted):
            done.clear()
            steps.run("clumber-park", wanted)
            return [name for name in done if not steps.STEPS[name].downloads]

    return Ran()


def test_a_second_run_has_nothing_to_make(ran):
    assert ran() == ["laser", "trees", "ground", "tiles", "features"]
    assert ran() == []


def test_only_what_depends_on_a_change_is_made_again(ran):
    ran()
    ran.change(walks=[])
    assert ran() == ["features"]
    ran.change(sun={"azimuth": 180, "altitude": 30})
    assert ran() == ["ground", "tiles"]


def test_a_new_download_or_a_lost_file_is_noticed(ran):
    ran()
    (ran.folder / "downloads/clumber-park/osm.json").write_text("a newer copy")
    assert ran() == ["laser", "trees", "ground", "tiles", "features"]
    (ran.folder / "work/clumber-park/trees.npy").unlink()
    assert "trees" in ran()


def test_a_step_can_be_asked_for(ran):
    with pytest.raises(Problem, match="trees needs fetch and satellite and laser first"):
        ran("trees")
    ran()
    assert ran("trees") == ["trees"]


def test_old_downloads_are_not_used_for_a_new_area(ran):
    ran()
    ran.change(extent=[460000, 372000, 466000, 378000])
    with pytest.raises(Problem, match="Delete them from build/downloads"):
        ran()


@pytest.mark.parametrize(
    "edit, words",
    [
        (lambda f: f["features"][0]["properties"].update(kind="edge"), "'edge' isn't one of the choices"),
        (lambda f: f["features"].pop(0), "needs one feature of the kind 'outline'"),
        (lambda f: _first(f, "row").pop("spacing"), "needs 'spacing': Metres from one plant to the next"),
        (lambda f: _first(f, "row").update(plant="triffid"), "'triffid' isn't in data/models/shared/plants"),
        (lambda f: _first(f, "bed", planting="herbaceous").pop("front"), "needs 'front'"),
        (lambda f: f.pop("how"), "needs 'how'"),
    ],
)
def test_mistakes_in_a_garden(tmp_path, edit, words):
    folder = tmp_path / "clumber-park"
    (folder / "gardens").mkdir(parents=True)
    (folder / "place.json").write_text((GARDEN.parent.parent / "place.json").read_text())
    garden = json.loads(GARDEN.read_text())
    edit(garden)
    (folder / "gardens/walled-garden.geojson").write_text(json.dumps(garden))
    report = Report()
    check_garden_files(folder, report)
    check_plants(Place(folder), report)
    assert words in "\n".join(report.problems)


def _first(garden, kind, **tags):
    properties = (feature["properties"] for feature in garden["features"])
    return next(p for p in properties if p["kind"] == kind and tags.items() <= p.items())


def test_every_kind_of_planting_is_known_to_both():
    pytest.importorskip("rasterio")
    from pipeline import schema
    from pipeline.landscape.gardens import PLANTINGS

    fields = schema.load("garden")["$defs"]["bed"]["properties"]["properties"]["properties"]
    assert fields["planting"]["enum"] == list(PLANTINGS)


def test_plants_stand_in_their_beds():
    pytest.importorskip("rasterio")
    from pipeline.landscape.gardens import Garden

    garden = Garden(GARDEN)
    garden.features = [f for f in garden.features if f["properties"]["kind"] != "orchard"]  # these need the laser survey
    plants = garden.planting(None, None)
    left, top, right, bottom = garden.box(garden.of_kind("outline")[0])
    places = np.array([plant[1:3] for plant in plants])
    assert len(plants) > 1000
    assert (places > (left - 1, top - 1)).all() and (places < (right + 1, bottom + 1)).all()
    assert garden.planting(None, None) == plants, "it has to come out the same every time"


def test_the_garden_format_is_upgraded_too():
    assert newest("garden") == json.loads(GARDEN.read_text())["format"]

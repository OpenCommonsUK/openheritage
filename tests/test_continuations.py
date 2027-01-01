"""Where mapped lines meet the satellite background."""

from types import SimpleNamespace

import numpy as np
import pytest
from shapely.geometry import box

from pipeline.landscape import tiles
from pipeline.shapes import Problem


def test_only_selected_crossings(monkeypatch):
    monkeypatch.setattr(tiles, "to_mercator", lambda grid, xy: xy)
    job = SimpleNamespace(settings={}, extent=(0, 0, 100, 100), grid=None)
    lines = {"w1": [(50, 50), (50, 500)], "w2": [(25, 50), (25, 500)], "w3": [(30, 30), (40, 40)]}
    osm = SimpleNamespace(ways=lines, tags={"w1": {"highway": "tertiary"}, "w2": {"waterway": "river"}, "w3": {}}, line=lines.get)
    assert tiles._continuations(job, osm) == []
    job.settings.update(extend_ways=["w1", "w2"], water=[{"osm": "w2", "width": 16}])
    road, river = tiles._continuations(job, osm)
    assert road[0].bounds == (47, 47, 53, 400)
    assert river[0].bounds == (17, 42, 33, 400)
    assert 60 < river[1].mean() < 120
    for name in ("w3", "w4"):
        job.settings["extend_ways"] = [name]
        with pytest.raises(Problem, match="extend_ways"):
            tiles._continuations(job, osm)


def test_fades_without_covering_sea_or_adjacent_grass():
    x, y = np.meshgrid(np.arange(400) + 0.5, 400 - np.arange(400) - 0.5)
    land = np.ones_like(x)
    land[200, :] = 0
    background = np.full((3, 400, 400), 190)
    shape = box(45, 50, 55, 410)
    result = tiles._continue(background, [(shape, 80)], 0, 400, 400, x, y, (0, 0, 100, 100), land)
    assert result[0, 300, 50] == pytest.approx(80)
    assert 80 < result[0, 150, 50] < 190
    assert result[0, 0, 50] == pytest.approx(190, abs=0.1)
    assert np.all(result[:, 200] == 190)
    assert np.all(result[:, :, 56:] == 190)


def test_only_the_selected_river_mouth_fades():
    from pipeline.landscape.features import _reflections

    job = SimpleNamespace(settings={"water": [{"osm": "w2", "width": 16}]}, extent=(0, 0, 100, 100))
    osm = SimpleNamespace(line=lambda name: [(50, 50), (50, 500)])
    points = np.array([[42, 100], [58, 100], [50, 85], [50, 50], [0, 100]])
    assert _reflections(job, osm, points) == {}
    job.settings["extend_ways"] = ["w2"]
    assert _reflections(job, osm, points)["reflection"] == [0, 0, 0.5, 1, 1]


def test_a_narrow_stream_is_painted_once_across_the_whole_slope(monkeypatch):
    monkeypatch.setattr(tiles, "to_mercator", lambda grid, xy: xy)
    job = SimpleNamespace(settings={"extend_ways": [{"stream": "w1", "width": 1.5}]}, extent=(0, 0, 100, 100), grid=None)
    osm = SimpleNamespace(ways=["w1"], tags={"w1": {"waterway": "stream"}}, line=lambda name: [(50, 20), (50, 500)])
    assert not tiles._continuations(job, osm)
    (stream,) = tiles._continuations(job, osm, streams=True)
    assert stream[0].bounds == (49.25, 19.25, 50.75, 400)
    job.settings["water"] = [{"osm": "w1", "width": 1.5}]
    with pytest.raises(Problem, match="leave it out"):
        tiles._continuations(job, osm, streams=True)

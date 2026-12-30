"""Doing the same work for many places at once."""

import os

import pytest

from pipeline import side_by_side as module
from pipeline.place import places
from pipeline.side_by_side import side_by_side

SOME = ["boarstall-tower", "clumber-park", "merkland-cross"]


def who(slug):
    return os.getpid()


def goes_wrong(slug):
    raise ValueError(slug)


@pytest.mark.parametrize("cores", [1, 2])
def test_every_place_is_done_once_and_an_error_is_not_lost(monkeypatch, cores):
    monkeypatch.setattr(module, "CORES", cores)
    assert set(SOME) <= set(places())
    done = list(side_by_side(who, SOME))
    assert sorted(slug for slug, _ in done) == SOME
    assert ({process for _, process in done} == {os.getpid()}) == (cores == 1)
    with pytest.raises(ValueError):
        list(side_by_side(goes_wrong, SOME))
    assert list(side_by_side(who, [])) == []

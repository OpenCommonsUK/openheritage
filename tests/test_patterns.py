"""The patterns that the site paints on walls."""

import subprocess
from pathlib import Path

import pytest


@pytest.mark.parametrize("name", ["roundrubble"])
def test_a_pattern_can_be_painted_wherever_it_comes_in_a_place(name):
    command = ["node", Path(__file__).with_name("patterns.mjs"), name, "120"]
    painted = subprocess.run(command, capture_output=True, text=True, timeout=120, check=False)
    assert painted.returncode == 0, painted.stderr


@pytest.mark.parametrize("name", ["darkwood", "larch", "sage", "timber"])
def test_no_light_comes_through_between_boards(name):
    command = ["node", Path(__file__).with_name("patterns.mjs"), name, "1", "solid"]
    painted = subprocess.run(command, capture_output=True, text=True, timeout=120, check=False)
    assert painted.returncode == 0, painted.stderr

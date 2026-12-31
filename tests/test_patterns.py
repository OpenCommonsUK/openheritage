"""The patterns that the site paints on walls."""

import json
import re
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


def test_the_weather_is_only_for_patterns_that_there_are():
    """A name that is wrong would leave its walls clean, and nothing would say so."""
    code = "import { AGED } from './site/public/js/weather.js'; console.log(JSON.stringify(AGED))"
    root = Path(__file__).parents[1]
    command = ["node", "--input-type=module", "-e", code]
    aged = json.loads(subprocess.run(command, cwd=root, capture_output=True, text=True, check=True).stdout)
    painted = re.findall(r"^  ([a-z]+): \[", (root / "site/public/js/paint.js").read_text(encoding="utf-8"), re.MULTILINE)
    assert "stone" in aged and not set(aged) - set(painted)
    assert len(aged) == len(set(aged))

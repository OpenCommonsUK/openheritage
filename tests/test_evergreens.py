"""The shapes of evergreens whose kind isn't recorded."""

import json
import subprocess
from pathlib import Path


def test_only_recorded_pines_and_tall_trees_among_them_look_like_pines():
    ran = subprocess.run(["node", Path(__file__).with_name("evergreens.mjs")], capture_output=True, text=True, timeout=60, check=False)
    assert ran.returncode == 0, ran.stderr
    # Each plant by its number: its square, form, variant, height and kind
    assert json.loads(ran.stdout) == {
        "0": [7, "evergreen", 2, 100, "conifer"],
        "1": [7, "pine", 2, 400, "scots-pine"],
        "2": [7, "pine", 2, 400, "conifer"],
        "3": [88, "evergreen", 1, 100, "conifer"],
        "4": [88, "fir", 1, 400, "conifer"],
        "5": [88, "round", 1, 400, "oak"],
    }

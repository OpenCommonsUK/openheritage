"""The looks of broadleaved trees whose kind isn't recorded."""

import json
import subprocess
from pathlib import Path


def test_only_trees_of_no_recorded_kind_get_a_look_and_none_is_lost():
    ran = subprocess.run(["node", Path(__file__).with_name("broadleaves.mjs")], capture_output=True, text=True, timeout=60, check=False)
    assert ran.returncode == 0, ran.stderr
    trees = json.loads(ran.stdout)
    assert len(trees) == 45 and all(trees)
    assert [tree["cell"] for tree in trees] == [7] * 5 + [9] * 40
    assert [tree["variant"] for tree in trees] == [1] * 5 + [2] * 40
    assert [tree["high"] for tree in trees] == [5] + [16] * 44  # the sizes went with the trees
    assert (trees[4]["kind"], trees[4]["look"], trees[4]["form"]) == ("oak", None, "round")
    unknown = [tree for tree in trees if tree["kind"] == "broadleaf"]
    assert len(unknown) == 44  # a click still says that nobody has recorded what they are
    assert all(tree["form"] == tree["look"] for tree in unknown)
    middle = trees[5 + 16 : 5 + 24]
    assert {tree["look"] for tree in middle} == {"wood"}  # trees close together have bare trunks and high crowns
    assert "wood" not in {tree["look"] for tree in trees[:4]}

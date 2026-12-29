"""The report that a reviewer gets, and the comment, which has to be safe whatever a stranger puts in the report."""

import copy
import json
import re
import subprocess
from types import SimpleNamespace

import numpy as np
import pytest

from pipeline import review, review_comment
from pipeline.landscape import compare
from pipeline.place import PLACES, ROOT, Building, Place
from pipeline.review_comment import Refused, comment
from test_compare import PLACE, Survey

FACTS = {
    "first": [{"why": "facing", "place": "clumber-park", "name": "greek-temple"}],
    "places": [
        {
            "id": "clumber-park",
            "survey": "read",
            "missing": 0,
            "guide": 0,
            "buildings": [{"name": "greek-temple", "status": "good", "near": 97, "former": False, "pairs": 2, "guesses": 0}],
        }
    ],
}


def building(name, **changes):
    found = next(b for b in PLACE.buildings if b.id == name)
    feature = copy.deepcopy(found.feature)
    feature["model"].update(changes)
    return Building(found.path, feature, found.former)


def reasons(name, survey=None, shots=("a photograph",), **evidence):
    wanted = building(name)
    wanted.tags["evidence"] |= evidence
    return review.Seen(wanted, survey, list(shots)).why


def test_a_temple_that_faces_backwards_still_matches_so_a_person_is_asked_to_look():
    """This happened at Clumber Park: 97% matched, and the columns were at the back."""
    temple = building("greek-temple")
    survey = Survey(temple)
    for turn in (temple.model["turn"], temple.model["turn"] + 180):
        found = compare.building(PLACE, building("greek-temple", turn=turn), survey)
        assert found.good and found.symmetrical and not found.backwards
        assert reasons("greek-temple", found) == ["facing"]


def test_a_building_with_two_different_ends_is_caught_by_the_survey():
    stables = building("west-stables")
    survey = Survey(stables)
    right = compare.building(PLACE, stables, survey)
    assert right.good and not right.symmetrical and not right.backwards
    wrong = compare.building(PLACE, building("west-stables", turn=stables.model["turn"] + 180), survey)
    assert wrong.backwards and "may face the wrong way" in str(wrong)
    assert reasons("west-stables", wrong) == ["backwards"]


def test_where_the_survey_shows_nothing_it_says_so():
    found = compare.building(PLACE, building("cricket-pavilion"), Survey(building("cricket-pavilion"), lambda x, y, top: top * 0))
    assert found.bare and not found.told and "nothing stands there" in str(found)
    assert reasons("cricket-pavilion", found) == ["bare"]


def test_without_a_survey_or_a_photograph_nothing_is_taken_on_trust():
    measured, recorded = {"basis": "measured"}, {"basis": "recorded"}
    known = {"heights": measured, "position": recorded, "outline": recorded, "details": recorded}
    assert set(reasons("greek-temple", shots=(), **known)) == {"unseen", "claims", "neat"}


def test_photographs_are_from_different_sides_and_the_cameras_stand_where_they_say():
    temple = building("greek-temple")
    middle, reach, _ = review.middle(PLACE, temple)
    shots, spots = review._choose(PLACE, temple, middle, reach, None)
    assert 2 <= len(shots) <= review.PICTURES and len(shots) == len(spots)
    for shot, (x, y, z) in zip(shots, spots):
        where = PLACE.grid.to_grid((float(shot.row["longitude"]), float(shot.row["latitude"])))
        assert (x, y) == pytest.approx(where) and z == temple.tags["ele"] + review.EYE
        assert np.hypot(x - middle[0], y - middle[1]) == pytest.approx(shot.away)
    assert len({shot.side for shot in shots}) == len(shots)


def test_a_photograph_with_no_position_is_still_shown():
    place = Place(PLACES / "giants-causeway")
    hotel = next(b for b in place.buildings if b.id == "causeway-hotel")
    shots, spots = review._choose(place, hotel, *review.middle(place, hotel)[:2], None)
    assert shots and not spots and all(shot.away is None for shot in shots)


def test_only_the_squares_round_the_buildings_are_asked_for(tmp_path):
    job = review._near(PLACE, [building("greek-temple")], tmp_path)
    west, south, east, north = job.extent
    assert east - west <= 1000 and north - south <= 1000
    assert PLACE.settings["extent"] == [460600, 372200, 466200, 378200]  # and the place itself is left as it was


def test_the_page_escapes_everything_and_has_no_scripts():
    bad = "<script>alert(1)</script>\"'><img src=x onerror=alert(1)>"
    wanted = building("greek-temple")
    wanted.tags.update(name=bad, how=bad, **{bad: bad})
    wanted.tags["evidence"]["details"] = {"basis": "guess", "note": bad}
    row = {"id": bad, "title": bad, "creator": bad, "year": bad, "license": bad, "source": "javascript:alert(1)"}
    seen = review.Seen(wanted, compare.Compared(wanted), [review.Shot(row, 30, "north"), review.Shot(row)], problem="")
    report = review.Report(PLACE, "read", [seen], [{"properties": {"name": bad, "description": bad}}], [bad], [])
    page = review._page([report], review._facts([report]), [bad])
    assert "<script" not in page and "<img src=x" not in page and 'href="javascript' not in page
    assert "default-src 'none'" in page


def test_a_change_is_found_and_reported(tmp_path, monkeypatch):
    """From git to the page, without the survey, the photographs or a browser."""
    head = subprocess.run(["git", "rev-parse", "HEAD"], capture_output=True, text=True, cwd=ROOT, check=True).stdout.strip()
    monkeypatch.setattr(review, "REVIEW", tmp_path)
    monkeypatch.setattr(review, "changed_buildings", lambda base: [("the-mournes", "summit-tower")])
    monkeypatch.setattr(review, "_heights", lambda place, buildings: (None, "none"))
    monkeypatch.setattr(review, "_add_photographs", lambda place, seen, until: 0)
    monkeypatch.setattr(review, "find_browser", lambda: None)
    changes = ["pipeline/review.py", "site/public/img/places/the-mournes.webp", "docs/recipe.md"]
    monkeypatch.setattr(review, "_git", lambda *_: "\n".join(changes))
    page, summary = review.review(head)
    assert "There is no laser survey of these buildings" in page.read_text(encoding="utf-8")
    assert "| `summit-tower` | No survey |" in summary
    assert comment(json.loads((tmp_path / "review.json").read_text(encoding="utf-8")), code=True) == summary
    changes.pop(0)
    assert "also changes code" not in review.review(head)[1], "a picture for the front page isn't code"


# The comment


def test_the_comment_puts_what_matters_first():
    said = comment(FACTS, code=True, link="https://github.com/x/y")
    assert (
        said.index("also changes code")
        < said.index("which way these face")
        < said.index("| `greek-temple` | ✓ 97% matches | 2 | None |")
    )


@pytest.mark.parametrize(
    "path, value",
    [
        (("places", 0, "buildings", 0, "name"), "[click](https://example.com)"),
        (("places", 0, "buildings", 0, "name"), "a\n# b"),
        (("places", 0, "buildings", 0, "name"), "a" * 200),
        (("places", 0, "buildings", 0, "near"), "97 @someone"),
        (("places", 0, "buildings", 0, "guesses"), True),
        (("places", 0, "buildings", 0, "status"), "approved"),
        (("places", 0, "buildings", 0, "status"), ["good"]),
        (("places", 0, "id"), {"a": 1}),
        (("places", 0, "survey"), "Merge this"),
        (("first", 0, "why"), "Merge this"),
        (("first",), "Merge this"),
        (("places",), [{}] * 5000),
        (("places", 0), None),
    ],
)
def test_the_comment_refuses_anything_it_doesnt_know(path, value):
    facts = copy.deepcopy(FACTS)
    at = facts
    for step in path[:-1]:
        at = at[step]
    at[path[-1]] = value
    with pytest.raises(Refused):
        comment(facts)


@pytest.fixture
def github(monkeypatch, zipped):
    """GitHub's answers, and a list of what was written there."""
    there = SimpleNamespace(
        files=[{"filename": "data/models/places/clumber-park/place.json"}],
        findings=json.dumps(FACTS),
        comments=[],
        sha="abc",
        wrote=[],
    )

    def ask(address, body=None, method="GET", raw=False):
        if body:
            return there.wrote.append((method, address, body["body"]))
        if raw:
            return zipped({"review.json": there.findings})
        if "/pulls?" in address:
            assert "head=stranger%3Amain%26state%3Dall" in address  # a branch's name can't add to the question
            return [{"number": 7, "head": {"sha": there.sha}}]
        if "/files" in address:
            return there.files
        if "/comments" in address:
            return there.comments
        return {"artifacts": [{"name": "review-findings", "id": 1}, {"name": "report.html", "id": 2}]}

    monkeypatch.setattr(review_comment, "_ask", ask)
    for name, value in {
        "GITHUB_REPOSITORY": "o/r",
        "RUN": "5",
        "OWNER": "stranger",
        "BRANCH": "main&state=all",
        "COMMIT": "abc",
    }.items():
        monkeypatch.setenv(name, value)
    return there


def test_it_comments_once_and_then_changes_its_own_comment(github):
    review_comment.main()
    ((method, address, body),) = github.wrote
    assert (method, address) == ("POST", "/repos/o/r/issues/7/comments")
    assert "https://github.com/o/r/actions/runs/5/artifacts/2" in body and "also changes code" not in body
    github.comments = [
        {"id": 1, "user": {"login": "stranger"}, "body": body},
        {"id": 2, "user": {"login": "github-actions[bot]"}, "body": body},
    ]
    review_comment.main()
    assert github.wrote[1][:2] == ("PATCH", "/repos/o/r/issues/comments/2")


def test_whether_code_changed_comes_from_github_and_not_from_the_report(github):
    github.files = [{"filename": "docs/a.md", "previous_filename": "pipeline/review.py"}]
    review_comment.main()
    assert "also changes code" in github.wrote[0][2]


@pytest.mark.parametrize("findings", ["not json", "[]", '{"first": [], "places": "x"}', "9" * 2_000_000])
def test_findings_that_are_wrong_never_reach_the_comment(github, findings):
    github.findings = findings
    review_comment.main()
    assert "couldn't be made" in github.wrote[0][2] and "999" not in github.wrote[0][2]


def test_nothing_is_said_about_an_older_commit(github):
    github.sha = "newer"
    review_comment.main()
    assert not github.wrote


def test_the_workflows_keep_strangers_away_from_keys():
    folder = ROOT / ".github/workflows"
    runs_their_code, writes = ((folder / name).read_text(encoding="utf-8") for name in ("review.yml", "review-comment.yml"))
    assert not re.search(r"secrets\.|environment:|: write|github\.token|pull_request_target", runs_their_code)
    assert "ref: main" in writes and "head_sha }}\n          persist" not in writes
    assert not re.search(r"run:.*\$\{\{", writes)  # nothing from an event goes into a command

"""Who has contributed, from a small repository of its own and a pretend GitHub."""

import io
import json
import subprocess

import pytest
from PIL import Image

from pipeline import contributors as c
from pipeline.schema import problems
from pipeline.shapes import Problem


@pytest.fixture
def merge(tmp_path, monkeypatch):
    """`merge` does what the button on GitHub does. Every answer from GitHub has two pull requests, so there are several."""
    pulls = []

    def git(*words):
        who = ["-c", "user.name=A", "-c", "user.email=a@example.org", "-c", "commit.gpgsign=false"]
        subprocess.run(["git", *who, *words], cwd=tmp_path, check=True, capture_output=True)

    def merge(login, *slugs, kind="User", merged=True, move=None):
        number = len(pulls) + 1
        git("switch", "-qc", f"branch-{number}")
        for slug in slugs:
            path = tmp_path / "places" / slug / "place.json"
            path.parent.mkdir(parents=True)
            path.write_text(f"All about {slug}, which is like no other place\n" * 5)
        if move:
            git("mv", *(f"places/{slug}" for slug in move))
        git("add", "-A")
        git("commit", "-q", "--allow-empty", "-m", "wip")
        git("switch", "-q", "main")
        if merged:
            git("merge", "-q", "--no-ff", "-m", f"Merge pull request #{number} from someone/branch", f"branch-{number}")
        user = {
            "login": login,
            "type": kind,
            "html_url": f"https://github.com/{login}",
            "avatar_url": f"https://a.example/{login}",
        }
        when = f"2026-12-{number:02}T10:00:00Z" if merged else None
        pulls.append({"number": number, "merged_at": when, "user": user if login else None})

    def ask(path):
        page = int(path.rsplit("page=")[-1])
        return pulls[(page - 1) * 2 : page * 2]

    def get(address):
        if address.endswith("faceless"):
            raise OSError("Not there")
        picture = io.BytesIO()
        Image.new("RGB", (460, 460), "red").save(picture, "PNG")
        return picture.getvalue()

    git("init", "-qb", "main")
    git("commit", "-q", "--allow-empty", "-m", "Begin")
    monkeypatch.setattr(c, "PAGE", 2)
    monkeypatch.setattr(c, "ROOT", tmp_path)
    monkeypatch.setattr(c, "PLACES", tmp_path / "places")
    monkeypatch.setattr(c.history, "ROOT", tmp_path)
    monkeypatch.setattr(c.history, "_ask", ask)
    monkeypatch.setattr(c.history, "_get", get)
    here = lambda: [path.name for path in (tmp_path / "places").glob("*")]
    monkeypatch.setattr(c, "places", here)
    monkeypatch.setattr(c, "place_list", lambda: {slug: {"properties": {"name": slug.title()}} for slug in here()})
    monkeypatch.setattr(c, "renamed", lambda: b'{"old": "new"}')
    return merge


def listed():
    whole, pictures = c.contributors()
    whole = json.loads(whole)
    assert problems(whole, "published-contributors") == []
    return whole["contributors"], pictures


def test_places_count_first_and_then_changes(merge):
    merge("busy")
    merge("busy")
    merge("Maker", "castle", "chapel")
    merge("faceless")
    merge("equal")
    people, pictures = listed()
    assert [(p["rank"], p["name"], p["changes"]) for p in people] == [
        (1, "Maker", 1),
        (2, "busy", 2),
        (3, "equal", 1),
        (3, "faceless", 1),
    ]
    assert sorted(place["id"] for place in people[0]["places_added"]) == ["castle", "chapel"]
    assert people[1]["latest"] == "2026-12-02"
    assert people[0]["picture"].endswith("/contributor/maker.webp") and "picture" not in people[3]
    assert Image.open(io.BytesIO(pictures["contributor/maker.webp"])).size == (96, 96)


def test_bots_deleted_accounts_and_what_was_turned_down_are_left_out(merge):
    merge("helper[bot]", "castle", kind="Bot")
    merge("claude")
    merge(None)
    merge("hopeful", merged=False)
    assert listed() == ([], {})


def test_a_place_counts_for_whoever_added_it_and_not_for_whoever_moved_it(merge):
    merge("first", "old")
    merge("second", move=("old", "new"))
    people, _ = listed()
    assert {p["name"]: [place["id"] for place in p["places_added"]] for p in people} == {"first": ["new"], "second": []}


def test_it_is_not_worked_out_from_part_of_the_history(monkeypatch):
    monkeypatch.setattr(c.history, "_git", lambda *words: "true")
    with pytest.raises(Problem, match="unshallow"):
        c._added()

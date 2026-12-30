"""The issues about places that are being made, from a pretend GitHub."""

from datetime import UTC, datetime

import pytest

from pipeline import making as m

NOW = datetime(2026, 12, 30, 12, tzinfo=UTC)
OLD, NEW = "2026-12-01T09:00:00Z", "2026-12-29T09:00:00Z"
FORM = (
    "### Which place?\n\n{}\n\n### What will you draw?\n\nThe <b>cross</b>, ::error::and https://openheritage.uk/place/avebury"
)


class GitHub:
    def __init__(self):
        self.issues, self.events, self.did = [], {}, []

    def add(self, title, body="", *labels, created=NEW, events=(), **more):
        number = len(self.issues) + 1
        labels = [{"name": name} for name in labels]
        self.issues.append(
            {
                "number": number,
                "title": title,
                "body": body,
                "labels": labels,
                "created_at": created,
                "user": {"login": "maker"},
                "author_association": "NONE",
            }
            | more
        )
        self.events[number] = list(events)

    def ask(self, path):
        page = int(path.rsplit("=", 1)[1])
        found = self.issues if path.startswith("issues?") else self.events[int(path.split("/")[1])]
        return found[(page - 1) * m.PAGE : page * m.PAGE]

    def change(self, path, value, method="POST"):
        self.did.append((method, path, value))


@pytest.fixture
def github(monkeypatch):
    pretend = GitHub()
    monkeypatch.setattr(m, "PAGE", 2)
    monkeypatch.setattr(m.history, "_ask", pretend.ask)
    monkeypatch.setattr(m, "_change", pretend.change)
    return pretend


def tidy(send=True):
    m.tidy(NOW, send)


def comment(when, kind="User"):
    return {"event": "commented", "created_at": when, "actor": {"type": kind}}


def pull(state, who="maker", where="OpenCommonsUK/openheritage"):
    about = {"pull_request": {}, "state": state, "closed_at": None if state == "open" else OLD, "user": {"login": who}}
    return {"event": "cross-referenced", "created_at": NEW, "source": {"issue": about | {"repository": {"full_name": where}}}}


def test_nothing_that_a_stranger_wrote_is_printed(github, capsys):
    github.add("Making <script> ::error::", FORM.format("https://openheritage.uk/place/merkland-cross"))
    tidy()
    assert capsys.readouterr().out == "Issue 1 is about making a place, so it is labelled making and model\n"


@pytest.mark.parametrize(
    ("title", "body", "place"),
    [
        ("Making merkland cross", None, "merkland-cross"),
        ("making: merkland-cross", "", "merkland-cross"),
        ("Making a cross", FORM.format("merkland cross"), "merkland-cross"),
        (
            "Making the cross",
            "It's https://openheritage.uk/place/merkland-cross and [again](https://openheritage.uk/place/merkland-cross)",
            "merkland-cross",
        ),
        ("Making the cross", "https://openheritage.uk/place/merkland-cross https://openheritage.uk/place/avebury", None),
        ("Making the cross", "https://openheritage.uk/place/nowhere-at-all", None),
        ("Making the roof steeper", "", None),
    ],
)
def test_the_place_is_only_taken_if_it_is_certain(title, body, place):
    assert m.place_of({"title": title, "body": body}) == place


def test_one_opened_without_the_form_is_labelled(github):
    github.add("Making Merkland Cross")
    github.add("Merkland Cross: what still looks wrong", "https://openheritage.uk/place/merkland-cross", "model")
    github.add("Making Avebury", pull_request={})
    tidy()
    assert github.did == [("POST", "issues/1/labels", {"labels": ["making", "model"]})]


def test_two_weeks_with_no_news_lets_a_place_go(github):
    github.add(
        "Making Merkland Cross",
        "",
        "making",
        "model",
        created=OLD,
        events=[comment(NEW, "Bot"), pull("open", "other"), pull("closed")],
    )
    tidy(send=False)
    assert github.did == []
    tidy()
    assert [(method, path) for method, path, _ in github.did] == [("POST", "issues/1/comments"), ("PATCH", "issues/1")]
    assert github.did[1][2] == {"state": "closed", "state_reason": "not_planned"}


@pytest.mark.parametrize("event", [comment(NEW), pull("open")])
def test_news_or_an_open_pull_request_keeps_it(github, event):
    github.add("Making Merkland Cross", "", "making", "model", created=OLD, events=[comment(OLD), comment(OLD), event])
    tidy()
    assert github.did == []


def test_a_pull_request_in_another_repository_does_not(github):
    github.add("Making Merkland Cross", "", "making", "model", created=OLD, events=[pull("open", where="maker/something")])
    tidy()
    assert ("PATCH", "issues/1") in [each[:2] for each in github.did]


def test_one_that_a_maintainer_opened_is_held(github):
    github.add("Making Merkland Cross", "", "making", "model", created=OLD, author_association="MEMBER")
    tidy()
    assert github.did == []


def test_one_with_only_one_of_the_labels_gets_the_other(github):
    github.add("Making Merkland Cross", "", "making")
    tidy()
    assert github.did == [("POST", "issues/1/labels", {"labels": ["model"]})]

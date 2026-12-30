"""Says which places somebody is making now, from the issues on GitHub that say so, for openheritage.uk.

Whoever makes a place opens an issue for it, such as "Making Kinwarton Dovecote". Such an issue

    has two labels         `making` and `model`, from the form, or from this if it was opened without the form, because only
                           maintainers can add labels
    holds the place        while there has been news of it in the last two weeks, or its maker has a pull request open for it
    is closed              by GitHub when a pull request that says `Closes #` and its number is merged, or by this if the news stops

One that a maintainer opened is held until it is closed, however long that takes.

Anybody can write an issue. So nothing in one is ever published or printed: only its number, its date and which place on our
own list it is about.
"""

import json
import os
import re
import unicodedata
import urllib.error
import urllib.request
from datetime import UTC, datetime, timedelta

from . import history
from .downloads import LICENCE, SITE, attribution, renamed, schema_link
from .place import place_list
from .shapes import Problem

NAME = "making.json"
MAKING = "making"
LABELS = {MAKING, "model"}
MAINTAINERS = {"OWNER", "MEMBER", "COLLABORATOR"}  # what GitHub says of whoever opened an issue
HELD = timedelta(days=14)
PAGE = 100  # things in one answer, which is the most that GitHub gives
TITLE = re.compile(r"\s*making\b[\s:]*(.*)", re.IGNORECASE | re.DOTALL)
LINK = re.compile(r"openheritage\.uk/place/([a-z0-9-]+)")
NEWS = {"commented", "reopened"}  # what happens to an issue that shows that somebody still cares about it
LAPSED = (
    "There has been no news here for two weeks, so this no longer holds the place, and somebody else can make it. "
    "If you are still making it, open another issue like this one, and it is yours again."
)


def tidy(now=None, send=False):
    """Label and close issues as they need, and return what is being made: one entry for each place, longest held first."""
    now = now or datetime.now(UTC)
    held = {}
    for issue in sorted(_every("issues?state=open"), key=lambda each: each["number"]):
        labels = {label["name"] for label in issue["labels"]}
        slug = place_of(issue)
        if "pull_request" in issue or (MAKING not in labels and not (slug and TITLE.match(issue["title"]))):
            continue
        number = issue["number"]
        if issue["author_association"] not in MAINTAINERS and now - _news(issue) > HELD:
            print(f"Issue {number} has had no news for two weeks, so it is closed")
            if send:
                _change(f"issues/{number}/comments", {"body": LAPSED})
                _change(f"issues/{number}", {"state": "closed", "state_reason": "not_planned"}, "PATCH")
            continue
        if missing := sorted(LABELS - labels):
            print(f"Issue {number} is about making a place, so it is labelled {' and '.join(missing)}")
            if send:
                _change(f"issues/{number}/labels", {"labels": missing})
        if not slug:
            print(f"Issue {number} doesn't say which place it is about, so the site doesn't show it")
        elif slug in held:
            print(f"Issue {number} is about {slug}, which issue {held[slug]['issue']} has already")
        else:
            address = f"{history.GITHUB}/issues/{number}"
            held[slug] = {**_place(slug), "issue": number, "issue_url": address, "since": issue["created_at"][:10]}
    return list(held.values())


def published(making):
    """The list, with what every one of our files says about itself."""
    whole = {
        **schema_link("making"),
        "url": f"{SITE}/contribute",
        "json_url": f"{SITE}/{NAME}",
        **LICENCE,
        "attribution": attribution(f"{SITE}/sources"),
        "making": making,
    }
    return json.dumps(whole, ensure_ascii=False, separators=(",", ":")).encode()


def place_of(issue):
    """The id of the place that an issue is about, or None if that isn't certain."""
    body = issue["body"] or ""
    title = TITLE.match(issue["title"])
    answer = re.search(r"^### Which place[^\n]*\n+([^\n]+)", body, re.MULTILINE)  # what the form asks first
    for words in (answer and answer[1], title and title[1]):
        if words and (found := _named(words)):
            return found
    linked = {slug for each in LINK.findall(body) if (slug := _known(each))}
    return linked.pop() if len(linked) == 1 else None


def _named(words):
    """The place that these words are the address, id or whole name of."""
    if link := LINK.search(words):
        return _known(link[1])
    if slug := _known(words.strip().lower()):
        return slug
    same = [slug for slug, place in place_list().items() if _plain(place["properties"]["name"]) == _plain(words)]
    return same[0] if len(same) == 1 else None  # several places can have one name


def _known(slug):
    slug = json.loads(renamed()).get(slug, slug)
    return slug if slug in place_list() else None


def _plain(words):
    """Without capitals, accents and punctuation."""
    letters = unicodedata.normalize("NFD", words.lower()).replace("'", "").replace("’", "")
    return " ".join(re.findall(r"[a-z0-9]+", "".join(each for each in letters if not unicodedata.combining(each))))


def _news(issue):
    """When there was last news of it, which is now if its maker has a pull request open that mentions it."""
    latest = issue["created_at"]
    for event in _every(f"issues/{issue['number']}/timeline"):
        if event.get("event") == "cross-referenced":
            pull = event["source"].get("issue") or {}
            here = (pull.get("repository") or {}).get("full_name", "").lower() == history.REPOSITORY.lower()
            if here and "pull_request" in pull and _who(pull) == _who(issue):
                if pull["state"] == "open":
                    return datetime.now(UTC)
                latest = max(latest, pull["closed_at"])
        elif event.get("event") in NEWS and (event.get("actor") or {}).get("type") != "Bot":
            latest = max(latest, event["created_at"])
    return datetime.fromisoformat(latest)


def _who(issue):
    return (issue["user"] or {}).get("login")


def _place(slug):
    address = f"{SITE}/place/{slug}"
    return {"id": slug, "name": place_list()[slug]["properties"]["name"], "url": address, "json_url": f"{address}.json"}


def _every(path):
    """Everything in a list on GitHub."""
    page, found = 1, []
    while True:
        some = history._ask(f"{path}{'&' if '?' in path else '?'}per_page={PAGE}&page={page}")
        found += some
        if len(some) < PAGE:
            return found
        page += 1


def _change(path, value, method="POST"):
    """Change something on GitHub, which needs a token that may write to issues."""
    headers = {
        "Authorization": f"Bearer {os.environ.get('GITHUB_TOKEN', '')}",
        "Accept": "application/vnd.github+json",
        "Content-Type": "application/json",
        "User-Agent": "openheritage-publish/1.0",
    }
    request = urllib.request.Request(f"{history.API}/{path}", json.dumps(value).encode(), headers, method=method)
    try:
        urllib.request.urlopen(request, timeout=60).close()
    except urllib.error.URLError as error:
        raise Problem(f"GitHub didn't change {path}: {error}") from error

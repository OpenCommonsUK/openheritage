"""Puts what `review` found into a comment on the pull request.

A report is made by code that a pull request can change, from files that a stranger can write, so it is made without any
key. This is the only part that can write to GitHub. It runs from `main`, never from the pull request, and it needs nothing
but Python. It reads the findings as data: known words, whole numbers and names of files that look like ours. Anything else
is refused, so nobody can put words, links or people's names into the comment.
"""

import io
import json
import os
import re
import urllib.error
import urllib.parse
import urllib.request
import zipfile

NAME = re.compile(r"[a-z0-9]+(-[a-z0-9]+)*")
LONGEST = 80  # letters in a name
MOST = 400  # buildings, or things to look at first
BIGGEST = 1_000_000  # bytes of findings
MARK = "<!-- openheritage-review -->"
API = "https://api.github.com"

# The code that makes the report. If a pull request changes any of it, the report can't be relied on.
CODE = ("pipeline/", ".github/", "requirements", "site/", "schemas/")
COVERS = "site/public/img/places/"  # a picture of each place for the front page, which every new place brings
# What somebody has to look at, and in which order
WHY = {
    "code": "This also changes code, so read that before you trust this report",
    "failed": "Couldn't be drawn",
    "backwards": "Fits the laser survey better facing the other way",
    "wrong": "Doesn't match the laser survey",
    "bare": "Nothing stands there in the laser survey, which may be older or not reach that far",
    "gone": "Taken away",
    "unseen": "No photograph is listed, so nothing shows whether these look right",
    "claims": "Says that its heights were measured, but there is no survey here",
    "facing": "The survey can't tell which way these face, so see that the model and the photograph show the same side",
    "by_eye": "No survey shows these well enough, so compare them with their photographs",
    "neat": "Has no guesses, and no survey to check it with",
}
STATUS = {
    "good": "✓ {near}% matches",
    "bad": "✗ {near}% matches",
    "bare": "Nothing there",
    "unknown": "Can't tell",
    "none": "No survey",
    "failed": "Couldn't be drawn",
}
SURVEYS = ("read", "none", "failed")


class Refused(Exception):
    """The findings aren't what `review` writes."""


def comment(facts, code=False, link=None):
    """The findings in Markdown."""
    facts = known(facts)
    out = [MARK, "### What the checks found", ""]
    if link:
        out += [f"**[Open the report]({link})** to see each model beside its photographs and what is guessed.", ""]
    first = [f"- {WHY['code']}."] if code else []
    for why, words in WHY.items():
        if names := [f"`{each['name']}`" for each in facts["first"] if each["why"] == why]:
            first.append(f"- {words}: {', '.join(names[:12])}{f' and {len(names) - 12} more' if len(names) > 12 else ''}.")
    out += ["**Look at these first**", "", *first, ""] if first else ["Nothing stands out.", ""]
    for place in facts["places"]:
        if len(facts["places"]) > 1:
            out += [f"#### `{place['id']}`", ""]
        standing = [each for each in place["buildings"] if not each["former"]]
        if standing and place["survey"] == "none":
            out += [f"There is no laser survey of these buildings in `{place['id']}`, so only photographs can check them.", ""]
        if standing and place["survey"] == "failed":
            out += [f"The laser survey of `{place['id']}` couldn't be fetched this time. Run the report again to use it.", ""]
        if place["missing"]:
            out += [f"Photographs that couldn't be fetched in time: {place['missing']}. The report links to them.", ""]
        if place["guide"]:
            out += [f"Things that changed in the guide of `{place['id']}`: {place['guide']}. The report lists them.", ""]
        if place["buildings"]:
            out += ["| Building | Laser survey | Pictures beside photographs | Guesses |", "| --- | --- | --- | --- |"]
            for each in place["buildings"]:
                survey = "Gone, so it can't be" if each["former"] else STATUS[each["status"]].format(near=each["near"])
                out.append(f"| `{each['name']}` | {survey} | {each['pairs'] or 'None'} | {each['guesses'] or 'None'} |")
            out.append("")
    return "\n".join(out).rstrip() + "\n"


def known(facts):
    """The findings with nothing in them but what `review` can write, or Refused."""
    try:
        first = [
            {"why": _one_of(each["why"], WHY), "place": _name(each["place"]), "name": _name(each["name"])}
            for each in _list(facts["first"])
        ]
        found = [
            {
                "id": _name(place["id"]),
                "survey": _one_of(place["survey"], SURVEYS),
                "missing": _number(place["missing"]),
                "guide": _number(place["guide"]),
                "buildings": [
                    {
                        "name": _name(each["name"]),
                        "status": _one_of(each["status"], STATUS),
                        "near": None if each["near"] is None else _number(each["near"]),
                        "former": each["former"] is True,
                        "pairs": _number(each["pairs"]),
                        "guesses": _number(each["guesses"]),
                    }
                    for each in _list(place["buildings"])
                ],
            }
            for place in _list(facts["places"])
        ]
    except (KeyError, TypeError, AttributeError) as error:
        raise Refused(f"The findings aren't laid out as expected: {error!r}") from None
    return {"first": first, "places": found}


def _list(value):
    if not isinstance(value, list) or len(value) > MOST:
        raise Refused("There should be a list of a sensible length")
    return value


def _name(value):
    if not isinstance(value, str) or len(value) > LONGEST or not NAME.fullmatch(value):
        raise Refused("There is a name that isn't the name of a file")
    return value


def _number(value):
    if type(value) is not int or not 0 <= value < 100_000:
        raise Refused("There is a number that isn't one")
    return value


def _one_of(value, words):
    if not isinstance(value, str) or value not in words:
        raise Refused("There is a word that isn't known")
    return value


# GitHub


def is_code(name):
    return name.startswith(CODE) and not name.startswith(COVERS)


def main():
    """Comment on the pull request that a finished run was for. The run is named by GitHub, and not by anything in it."""
    repository, run = os.environ["GITHUB_REPOSITORY"], int(os.environ["RUN"])
    here = f"/repos/{repository}"
    number = _pull_request(here, os.environ["OWNER"], os.environ["BRANCH"], os.environ["COMMIT"])
    if number is None:
        print("The pull request is closed, or has something newer in it")
        return
    changed = _every(f"{here}/pulls/{number}/files")
    code = any(is_code(each[kind]) for each in changed for kind in ("filename", "previous_filename") if kind in each)
    files = {each["name"]: each["id"] for each in _ask(f"{here}/actions/runs/{run}/artifacts?per_page=100")["artifacts"]}
    try:
        facts = _findings(_ask(f"{here}/actions/artifacts/{files['review-findings']}/zip", raw=True))
        link = f"https://github.com/{repository}/actions/runs/{run}/artifacts/{files['report.html']}"
        body = comment(facts, code, link)
    except (KeyError, ValueError, zipfile.BadZipFile, Refused) as error:
        print(f"No findings to show: {type(error).__name__}")
        page = f"https://github.com/{repository}/actions/runs/{run}"
        body = f"{MARK}\n### What the checks found\n\nThe report couldn't be made. [The run]({page}) says why.\n"
    before = next((each for each in _every(f"{here}/issues/{number}/comments") if _ours(each)), None)
    if before:
        _ask(f"{here}/issues/comments/{before['id']}", {"body": body}, "PATCH")
    else:
        _ask(f"{here}/issues/{number}/comments", {"body": body}, "POST")
    print(f"Commented on {number}")


def _ours(each):
    return each["user"]["login"] == "github-actions[bot]" and each["body"].startswith(MARK)


def _pull_request(here, owner, branch, commit):
    """The open pull request whose newest commit this is. GitHub leaves it out of the event when it comes from a fork."""
    query = urllib.parse.urlencode({"state": "open", "head": f"{owner}:{branch}", "per_page": 100})
    return next((each["number"] for each in _ask(f"{here}/pulls?{query}") if each["head"]["sha"] == commit), None)


def _findings(data):
    with zipfile.ZipFile(io.BytesIO(data)) as archive, archive.open("review.json") as file:
        text = file.read(BIGGEST + 1)
    if len(text) > BIGGEST:
        raise Refused("The findings are too long")
    return json.loads(text)


def _every(address):
    found = []
    for page in range(1, 31):
        some = _ask(f"{address}?per_page=100&page={page}")
        found += some
        if len(some) < 100:
            break
    return found


class _Onwards(urllib.request.HTTPRedirectHandler):
    """An artifact is kept somewhere else, which mustn't be given our key."""

    def redirect_request(self, request, file, code, message, headers, address):
        new = super().redirect_request(request, file, code, message, headers, address)
        new.remove_header("Authorization")
        return new


def _ask(address, body=None, method="GET", raw=False):
    headers = {
        "Authorization": f"Bearer {os.environ['GITHUB_TOKEN']}",
        "Accept": "application/vnd.github+json",
        "X-GitHub-Api-Version": "2022-11-28",
        "User-Agent": "openheritage-review",
    }
    data = None if body is None else json.dumps(body).encode()
    request = urllib.request.Request(API + address, data, headers, method=method)
    with urllib.request.build_opener(_Onwards).open(request, timeout=60) as answer:
        found = answer.read(BIGGEST * 20)
    return found if raw else json.loads(found)


if __name__ == "__main__":
    main()

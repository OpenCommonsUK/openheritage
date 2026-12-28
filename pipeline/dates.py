"""Says a date written in the Extended Date/Time Format (EDTF) in words."""

import re

MONTHS = "January February March April May June July August September October November December".split()


def in_words(date):
    """`1765~` becomes "About 1765", and `1886/1889` becomes "1886 to 1889"."""
    start, _, end = date.partition("/")
    words = _one(start).removeprefix("the ")
    if end == "..":
        words = f"from {words}"
    elif end:
        last = _one(end).removeprefix("the ")
        if words.endswith(" century") and last.endswith(" century"):
            words = words.removesuffix(" century")
        words = f"{words} to {last}"
    return words[:1].upper() + words[1:]


def _one(date):
    if date.startswith("["):
        return f"{_one(date[3:-1])} or earlier" if date.startswith("[..") else f"{_one(date[1:-3])} or later"
    plain, doubt = re.fullmatch(r"(.*?)([~?%]?)", date).groups()
    return {"": "", "~": "about ", "?": "perhaps ", "%": "perhaps about "}[doubt] + _plain(plain)


def _plain(date):
    year, month, day = (date.split("-") + ["", ""])[:3]
    if year.endswith("XX"):
        return f"the {_ordinal(int(year[:2]) + 1)} century"
    if year.endswith("X"):
        return f"the {year[:3]}0s"
    if month.isdigit() and 1 <= int(month) <= 12:
        year = f"{MONTHS[int(month) - 1]} {year}"
        if day.isdigit():
            year = f"{int(day)} {year}"
    return year


def _ordinal(number):
    ending = "th" if 10 <= number % 100 <= 20 else {1: "st", 2: "nd", 3: "rd"}.get(number % 10, "th")
    return f"{number}{ending}"

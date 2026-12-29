"""Says how things are known in Markdown, and sees that it becomes safe HTML with links that go somewhere."""

import json

import pytest

from pipeline.downloads import _known
from pipeline.markdown import address, as_html, faults, with_addresses
from pipeline.place import PLACES, Place, places

PHOTO, PRINT = "commons-179557514", "photochrom-print"


@pytest.fixture(scope="module")
def place():
    return Place(PLACES / "clumber-park")


def test_a_link_goes_to_a_photograph_a_source_or_an_address(place):
    print_page = "https://www.loc.gov/pictures/item/2017659764/"
    assert address(place, PRINT) == print_page
    assert address(place, PHOTO).startswith("https://commons.wikimedia.org/wiki/File:")
    assert address(place, "https://example.org/a") == "https://example.org/a"
    assert with_addresses(place, f"Red, as in [a print]({PRINT}).") == f"Red, as in [a print]({print_page})."
    assert as_html(place, f"Red, as in [a print]({PRINT}).") == (
        f'Red, as in <a href="{print_page}" target="_blank" rel="noopener">a print</a>.'
    )


def test_brackets_in_an_address_dont_end_the_link(place):
    photo = next(name for name, row in place.photos.items() if "(" in row["source"])
    whole = with_addresses(place, f"[A photograph]({photo}).")
    assert "%28" in whole and whole.count("(") == whole.count(")") == 1
    assert list(faults(place, whole)) == []


def test_words_can_be_slanted_or_bold(place):
    assert as_html(place, "**Not** *quite* 2 * 3") == "<strong>Not</strong> <em>quite</em> 2 * 3"


@pytest.mark.parametrize(
    "text",
    ["<script>alert(1)</script>", "[a](javascript:alert)", '[a](https://a.org/"onclick="b)', "[<img src=x>](https://a.org)", "\x00" "7\x00"],
)
def test_nothing_else_becomes_html(place, text):
    made = as_html(place, text)
    assert not any(bad in made for bad in ("<script", "<img", "javascript:alert\"", '"onclick'))


@pytest.mark.parametrize(
    "text, words",
    [
        ("[A photograph](commons-1).", "links to 'commons-1', which isn't a photograph in photos.csv"),
        ("[A page](http://example.org).", "an address that begins https://"),
        ("[A page](https://example.org/a_(b)).", "write ( as %28"),
        ("One.\n\nTwo.", "one paragraph"),
        ("<b>Bold</b>", "has '<', which isn't read"),
        ("![A photograph](commons-179557514)", "Link to it instead"),
    ],
)
def test_the_check_says_what_is_wrong(place, text, words):
    assert words in " ".join(faults(place, text))


def test_the_public_files_have_whole_addresses():
    for slug in places():
        place = Place(PLACES / slug)
        for building in place.buildings:
            known = json.dumps(_known(place, building.feature, building.guessed))
            assert "](commons-" not in known

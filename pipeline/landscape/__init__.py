"""Makes everything the buildings stand in: the ground, trees, water, paths and photographs.

It needs more packages than the rest of the pipeline (requirements-landscape.txt), and about 2.5 GB of downloads
for a place the size of Clumber Park. Only somebody publishing a place has to run it.
"""

from ..build import BUILD
from ..place import PLACES, Place, place_list
from ..shapes import Problem

DOWNLOADS = BUILD / "downloads"  # kept between runs, because they are slow to get
COUNTRY = DOWNLOADS / "country"  # the picture of the whole country, which every place shares
WORK = BUILD / "work"  # steps in between, which can be thrown away


class Job:
    """One place, with the folders its landscape is made in."""

    def __init__(self, slug):
        self.place = Place(PLACES / slug)
        self.settings = self.place.settings
        self.extent = tuple(self.settings["extent"])
        self.core = tuple(self.settings.get("core", self.extent))
        self.country = place_list()[slug]["properties"]["country"]
        self.origin, self.grid = self.settings["origin"], self.place.grid
        self.downloads = DOWNLOADS / slug
        self.work = WORK / slug
        self.out = BUILD / slug / "landscape"
        self.photos = BUILD / slug / "photos"
        for folder in (self.downloads, self.work, self.out, self.photos, COUNTRY):
            folder.mkdir(parents=True, exist_ok=True)

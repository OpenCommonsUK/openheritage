"""The laser survey of the whole of Wales, flown for the Welsh Government from 2020 to 2023, under the Open Government Licence.

It is published as heights at 1 metre. There are no points, so the brightness of the ground isn't known.
"""

import json
from urllib.parse import urlencode

from .heights import Survey
from .web import ask

SERVICE = "https://datamap.gov.wales/geoserver/ows"
TILES = "geonode:welsh_government_lidar_tile_catalogue_2020_2023"
LISTED = "inspire-wg:Cadw_ListedBuildings"
CREDIT = "Contains Welsh Government information, licensed under the Open Government Licence v3.0"


def surveys(job):
    tiles = [each["properties"] for each in _features(TILES, job)]
    ground, surface = (["/vsicurl/https://" + tile[link] for tile in tiles] for link in ("dtm_link", "dsm_link"))
    years = sorted({tile["year"] for tile in tiles})
    return [Survey(f"wales-{'-'.join(years)}", ground, surface, credit=CREDIT)] if tiles else []


def listed(job):
    return {"type": "FeatureCollection", "features": _features(LISTED, job)}


def _features(layer, job):
    """Everything on one layer of DataMapWales that touches the place."""
    box = ",".join(map(str, job.extent))
    query = {
        "service": "WFS",
        "version": "2.0.0",
        "request": "GetFeature",
        "typeNames": layer,
        "outputFormat": "application/json",
        "srsName": job.grid.crs,
        "bbox": f"{box},{job.grid.crs}",
    }
    return json.loads(ask(f"{SERVICE}?{urlencode(query)}"))["features"]

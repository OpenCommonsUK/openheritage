# Satellite pictures

We keep a copy of what the Sentinel-2 satellites saw of the whole United Kingdom, the Isle of Man and the Channel Islands, in spring, summer, autumn and winter. Anyone can use it, for this project or another, with no account.

A pixel is 10 m across. That shows fields, woods, water, moors and beaches, and how they change over the year. **It doesn't show a building**, a path or a single tree. For those, look for a [photograph from the air](aerial-photos.md) or a [laser survey](laser-surveys.md).

## Look at a place

Every place on our list has a picture with the four seasons side by side, 4 km across, north up, with the place in the ring and the day that each was taken:

`https://files.openheritage.uk/sources/sentinel-2/place/<slug>.jpg`, such as [Clumber Park's](https://files.openheritage.uk/sources/sentinel-2/place/clumber-park.jpg)

Look at it before you draw, and see:

- which woods keep their leaves in winter, and which are bare
- whether the grass is green, and what colour the moor, the sand or the bare rock is
- where the water is, and what stands round the place

A place that was added since the copy was made has none yet. Cut one out instead.

## Cut out any other area

`spring.vrt`, `summer.vrt`, `autumn.vrt` and `winter.vrt` each open the whole country as one picture. Programs that know GeoTIFF, such as GDAL, rasterio and QGIS, download only the part you ask for.

With GDAL, give the west, north, east and south in degrees. This is Clumber Park in summer:

```sh
gdal_translate -projwin_srs EPSG:4326 -projwin -1.10 53.29 -1.03 53.25 \
  /vsicurl/https://files.openheritage.uk/sources/sentinel-2/summer.vrt clumber.tif
```

With Python, after `pip install -r requirements-landscape.txt`, this makes a picture to look at:

```python
import numpy as np, rasterio
from PIL import Image
from rasterio.warp import transform_bounds
from rasterio.windows import from_bounds

west, south, east, north = -1.10, 53.25, -1.03, 53.29
with rasterio.open("https://files.openheritage.uk/sources/sentinel-2/summer.vrt") as summer:
    box = transform_bounds("EPSG:4326", summer.crs, west, south, east, north)
    red, green, blue, infrared = summer.read(window=from_bounds(*box, summer.transform)).astype("f4")
picture = (np.stack([red, green, blue], -1) / 2000).clip(0, 1) ** 0.56
Image.fromarray((picture * 255).astype("u1")).save("clumber.png")
```

- **The layers** are red, green, blue and infrared, in that order.
- **The numbers** are how much light the ground sends back, times 10,000. 0 means that there is nothing there: the sea far from land, or the Republic of Ireland.
- **How green something is**: `(infrared - red) / (infrared + red)`. Healthy grass and leaves are above about 0.6, and bare ground, stone and water are below 0.2.
- **The grid** is `EPSG:32630`, in metres.

## See which day it is from

Each square of about 100 km begins with one clear day. What was under cloud comes from other days, sometimes of another year, so two fields side by side can be months apart. `summer-dates.vrt` has the day for each spot, as a number such as 20260624. Ask it before you say what stood somewhere, or what has changed:

```sh
gdallocationinfo -valonly -wgs84 /vsicurl/https://files.openheritage.uk/sources/sentinel-2/summer-dates.vrt -1.065 53.27
```

The seasons are 25 April to 31 May, 10 June to 25 August, 8 October to 10 November, and 1 December to 20 February.

[index.json](https://files.openheritage.uk/sources/sentinel-2/index.json) lists the files of each square, with the satellite's own pictures that it is made of and how much of the land was never clear, in `cloudy`.

## What to watch for

- **Colours are only a guide.** Dry summers and thin haze change them. Set a colour from a photograph if there is one.
- **In the north and west, autumn and winter are patchwork.** Few days there are clear, so there can be edges, snow beside bare ground and scraps of cloud or its shadow.
- **Tides differ** from one patch of coast to the next.
- **The map doesn't use this copy.** The ground of a place comes from four of the satellite's own pictures, which `sentinel` in `place.json` names. To choose others, see [what a place needs](landscape.md#what-a-place-needs).

## Licence

The [terms of Copernicus](https://sentinels.copernicus.eu/documents/247904/690755/Sentinel_Data_Legal_Notice) let anyone use, change and share the pictures. Credit: "Contains modified Copernicus Sentinel data", with the year. In `datapackage.json`, use the source `sentinel-2`.

[publishing.md](publishing.md#satellite-pictures) says how the copy is made.

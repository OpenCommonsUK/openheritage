# Photographs from the air

The Environment Agency has photographed parts of England from straight above, sharp enough to show a pillar's base or a garden path. They have an open licence, so you can trace and measure them, which you can't do with Google's. Look for one before you draw a place in England.

They are best for the plan of a ruin, the shape of a roof, and where walls, paths, beds and trees stand. They show nothing of a wall's face, so you still need photographs from the ground.

- **Licence**: [Open Government Licence](https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/). Credit: "© Environment Agency copyright and/or database right 2022. All rights reserved."
- **How many places**: on 31 December 2026, 271 of our 1,756 places in England had one made in ordinary light, 203 of them at 25 cm to a pixel or finer. Only 66 had one that fine from 2015 or later.
- **Look and download by hand**: [environment.data.gov.uk/survey](https://environment.data.gov.uk/survey). No account is needed.

## Take ours first

We have a copy of one for each place in [data/aerial.csv](../data/aerial.csv), in a format that ordinary programs can read. If your place is there, this is all you need:

```sh
curl -fo above.tif https://files.openheritage.uk/place/whitby-abbey/aerial.tif
```

It is a [GeoTIFF](https://www.ogc.org/standards/geotiff/), so mapping programs put it in the right spot, and most others open it as a picture. North is up. The table says when it was taken, how many metres a pixel is, and where its south-west corner is on the British National Grid. It is a square with the place's pin in the middle, 400 metres across or more. Most are clear. Some are hazy, in deep winter shadow or black where the flight stopped, and `empty` says how much is black.

To see part of it as sharp as it is, cut that out by its pixels, as left, top, right and bottom:

```sh
python3 -c 'from PIL import Image; Image.open("above.tif").crop((1500, 1500, 3000, 3000)).save("above.jpg")'
```

The rest of this page is for a place that isn't in the table, or for another year, a wider piece or the infrared layer.

## See whether there is another

Ask the Agency's index about a spot, in metres on the British National Grid. This is Whitby Abbey:

```sh
E=490300 N=511200
curl -s "https://environment.data.gov.uk/spatialdata/survey-index-files/wfs?service=WFS&version=2.0.0&request=GetFeature&typeNames=dataset-9f0fa3fc-a860-4729-adc9-47fe53f658d0:Vertical_photography_index_catalogue&srsName=EPSG:27700&outputFormat=application/json&bbox=$E,$N,$((E+1)),$((N+1)),EPSG:27700" |
  python3 -c 'import json, sys; [print(p["sd_flown"][:10], p["type"], p["resolution"], p["filename"]) for p in (f["properties"] for f in json.load(sys.stdin)["features"])]'
```

Each line is a flight: its date, its kind, metres to a pixel and the file. If there are no lines, there is nothing, so stop here.

- `RGB` and `RGBN` are ordinary colour, and the ones to use. `RGBN` has infrared as a fourth layer.
- `IR` in front means that it was flown in a flood, often in poor light. Leave `NIR` and `NightTime`.
- Take the finest one, unless something there has changed since. Many are from 2006 to 2014.
- A line is no promise. Some flights stop inside the square that the index gives, so the place itself can be black. That was so for about one in five of ours. Some files are coarser than the index says, and `ecwread`, below, gives their real size. It can't open a few from 2020 and later, which are in a newer kind of ECW.

## Download it

Files come in zips, one for each square of 5 km. Send the place's longitude and latitude to get their addresses, take the one with the right kind, year and resolution, and add `?subscription-key=public` to download it:

```sh
curl -s https://environment.data.gov.uk/tiles/collections/survey/search -H "Content-Type: application/geo+json" \
  -d '{"type":"Polygon","coordinates":[[[-0.608,54.488],[-0.607,54.488],[-0.607,54.489],[-0.608,54.489],[-0.608,54.488]]]}' |
  python3 -c 'import json, sys; [print(t["uri"]) for t in json.load(sys.stdin)["results"] if "vertical" in t["label"]]'
```

A zip is often 100 to 600 MB, and it is sometimes sent with files missing or not at all. If the file you want isn't in it, wait a minute and ask again. Keep it in `build/`, which Git leaves out, and unpack only the file that the index named.

## Open it

The Agency's files are ECW, a closed format that most programs can't read, ours among them. If `gdalinfo --formats | grep ECW` finds something, `gdal_translate` can cut out the piece you want.

If not, an old library whose source is public can be built on Linux in about a minute. **If you are an agent, ask the person you work for first**, and leave these photographs out if they or your tools say no. The library has its own licence, in the `License.txt` that comes with it, so don't add it to this repository.

<details>
<summary>Build a small reader, <code>ecwread</code></summary>

```sh
mkdir -p build/ecw && cd build/ecw
FROM=https://api.opensuse.org/public/source/home:Le_Docteur/libecwj
for f in libecwj2-3.3.tar.bz2 libecwj2-3.3-wcharfix.patch libecwj2-3.3-NCSPhysicalMemorySize-Linux.patch; do curl -sfLO $FROM/$f; done
echo "29e956dcd082cd2b5be52391fa528490  libecwj2-3.3.tar.bz2" | md5sum -c - || exit 1
tar xjf libecwj2-3.3.tar.bz2 && cd libecwj2-3.3
patch -p1 < ../libecwj2-3.3-wcharfix.patch
patch -p0 < ../libecwj2-3.3-NCSPhysicalMemorySize-Linux.patch
sed -i '1i #include <limits.h>' Source/C/NCSUtil/malloc.c
sed -i 's/assign(&_buffer\[0\],ret);/assign(\&_buffer[0], ret < 0 ? 0 : ret);/' Source/C/NCSUtil/NCSString.cpp
CFLAGS="-O2 -w -std=gnu89 -fcommon" CXXFLAGS="-O2 -w -fpermissive -std=gnu++98" ./configure --disable-shared --enable-static > ../log.txt 2>&1
make -j4 >> ../log.txt 2>&1
cd ..
cat > ecwread.c <<'END'
/* ecwread in.ecw                              its corners and metres to a pixel
   ecwread in.ecw west south east north out.ppm  that piece of it, in metres on its own grid */
#include <stdio.h>
#include <stdlib.h>
#include "NCSECWClient.h"
#include "NCSErrors.h"
int main(int count, char **given) {
    NCSFileView *view;
    NCSFileViewFileInfo *file;
    UINT32 bands[3] = {0, 1, 2};
    NCSecwInit();
    if (count < 2 || NCScbmOpenFileView(given[1], &view, NULL)) return fprintf(stderr, "can't open it\n"), 1;
    NCScbmGetViewFileInfo(view, &file);
    double west = file->fOriginX, north = file->fOriginY, size = file->fCellIncrementX;
    double east = west + file->nSizeX * size, south = north - file->nSizeY * size;
    if (count < 7) return printf("west %.0f south %.0f east %.0f north %.0f, %g m\n", west, south, east, north, size), 0;
    double w = atof(given[2]), s = atof(given[3]), e = atof(given[4]), n = atof(given[5]);
    if (w < west) w = west;
    if (s < south) s = south;
    if (e > east) e = east;
    if (n > north) n = north;
    int across = (e - w) / size + 0.5, down = (n - s) / size + 0.5;
    int left = (w - west) / size + 0.5, top = (north - n) / size + 0.5;
    if (left + across > file->nSizeX) across = file->nSizeX - left;
    if (top + down > file->nSizeY) down = file->nSizeY - top;
    if (e <= w || n <= s || across < 1 || down < 1 || file->nBands < 3) return fprintf(stderr, "nothing there\n"), 1;
    if (NCScbmSetFileView(view, 3, bands, left, top, left + across - 1, top + down - 1, across, down)) return 1;
    unsigned char *row = malloc(across * 3);
    FILE *out = fopen(given[6], "wb");
    if (!row || !out) return 1;
    fprintf(out, "P6\n%d %d\n255\n", across, down);
    for (int y = 0; y < down; y++) {
        if (NCScbmReadViewLineRGB(view, row) != NCSECW_READ_OK) return fprintf(stderr, "stopped at line %d\n", y), 1;
        fwrite(row, 3, across, out);
    }
    fclose(out);
    printf("%d by %d pixels, from west %.1f and north %.1f\n", across, down, w, n);
    return 0;
}
END
gcc -std=gnu99 -w -DLINUX -DPOSIX -DLIBECWJ2 -Ilibecwj2-3.3/Source/include -c ecwread.c
g++ ecwread.o libecwj2-3.3/lib/libecwj2.a -lpthread -lm -o ecwread
```

</details>

Then cut out the piece you want, by its west, south, east and north in metres, and turn it into a picture:

```sh
build/ecw/ecwread Ortho_RGBN_P00051168_20120903_20120904_10cm_res.ecw 490240 511140 490360 511260 above.ppm
python3 -c 'from PIL import Image; Image.open("above.ppm").save("above.jpg")'
```

A file is usually 1 km across. A place on the edge of one goes on in the next, so ask for the same piece of both.

## Use it

- **Trace the foot of a wall, not its top.** The picture was straightened to the ground, so whatever is tall leans away from where the aeroplane was.
- **Hold it against the laser survey.** Where they disagree, find out which is newer.
- **Read the shadows.** They show the outline of a gable, and even the openings in a wall. In winter they also hide much of the ground.
- **Say when it was taken**, in `evidence`, and add it to the place's `datapackage.json`:

  ```json
  {
    "name": "environment-agency-aerial-photo",
    "title": "Vertical Aerial Photography, 3 September 2012, 10 cm",
    "path": "https://www.data.gov.uk/dataset/vertical-aerial-photography",
    "publisher": "Environment Agency",
    "license": "OGL-UK-3.0",
    "credit": "© Environment Agency copyright and/or database right 2022. All rights reserved.",
    "used_for": "The plan of the ruins",
    "accessed": "2026-12-31"
  }
  ```

## Photographs taken at an angle

The Agency also has 33,583 [oblique photographs](https://www.data.gov.uk/dataset/oblique-aerial-photography), from 2011 to 2022, under the same licence. Nearly all were taken from an aeroplane's window in floods and storms, and most that we looked at were murky or missed the building. Don't spend long on them. Two flights in good light are worth a look, and their numbers are in the files' names: `S13_186` along the coast of North Yorkshire, and `S11_190` in Norfolk and Suffolk.

The download search above lists them too, as `oblique`. Their zips can be over 1 GB.

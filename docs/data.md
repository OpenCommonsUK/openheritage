# Using the data

Everything on openheritage.uk can be downloaded, with no key and from any website. These addresses don't change:

| Address | What it holds |
| --- | --- |
| `/places.geojson` | Every place in the United Kingdom's list. Places that are on the map have a `json_url` |
| `/organisations.json` | The bodies that look after them, with their charity and company numbers |
| `/places/clumber-park.json` | One place, with links to all of its files |
| `/places/clumber-park/buildings.geojson` | Buildings that stand today |
| `/places/clumber-park/former-buildings.geojson` | Buildings that are no longer there, with what happened to them and what a visitor finds now |
| `/places/clumber-park/guide.geojson` | Gardens, avenues, lakes and views |
| `/places/clumber-park/plants.geojson` | Every tree and plant. It is large: 161,000 points for Clumber Park, 2 MB to download and 37 MB once opened |
| `/places/clumber-park/credits.json` | Sources and photographs, with their licences |
| `/places/clumber-park/buildings.glb`, `former-buildings.glb` | The 3D models, as glTF |

Add `.json` to a place's page to get its data.

## What to expect

- **Positions** are longitude then latitude. Heights are in metres, and `ele` is metres above sea level.
- **Outlines** come from OpenStreetMap or the laser survey. A building without one is a point.
- **`osm`, `listing` and `wikidata`** are its ids elsewhere, written as in [formats.md](formats.md).
- **`organisations`** says who looks after a place, as ids from `/organisations.json`. `operator` is the same as names.
- **`model`** is the name of the building's node in the `.glb` file.
- **`guessed`** lists what shouldn't be relied on, and `how` says where the rest comes from.
- **`known`**, on plants, says how sure we are. The top of the file explains each value. Only "recorded" means that somebody noted that tree or row.
- **`photos`** are ids from `credits.json`. The photographs have their own licences and aren't part of the data.

The shapes that a model is made from are left out, because their format may still change. They are in each building's file in this repository.

New fields may be added, but existing ones keep their names and meaning. The JSON Schemas are [published-place](../schemas/published-place.schema.json), [published-organisations](../schemas/published-organisations.schema.json), [published-features](../schemas/published-features.schema.json) and [published-credits](../schemas/published-credits.schema.json).

## Licence

The data is under the [Open Database License 1.0](https://opendatacommons.org/licenses/odbl/1-0/). Show the words in `attribution`, which each file carries, beside anything you make from it. If you publish an improved version of the data, use the same licence.

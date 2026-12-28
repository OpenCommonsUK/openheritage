# Using the data

Everything on openheritage.uk can be downloaded, with no key and from any website. These addresses don't change:

| Address | What it holds |
| --- | --- |
| `/places.geojson` | Every place in the United Kingdom's list. Places that are on the map have a `json_url` |
| `/organisations.json` | The bodies that look after them, with their charity and company numbers |
| `/place/clumber-park.json` | One place, with links to all of its files |
| `/place/clumber-park/buildings.geojson` | Buildings that stand today |
| `/place/clumber-park/former-buildings.geojson` | Buildings that are no longer there, with what happened to them and what a visitor finds now |
| `/place/clumber-park/guide.geojson` | Gardens, avenues, lakes and views |
| `/place/clumber-park/plants.geojson` | Every tree and plant. It is large: 161,000 points for Clumber Park, 2 MB to download and 37 MB once opened |
| `/place/clumber-park/credits.json` | Sources and photographs, with their licences |
| `/place/clumber-park/buildings.glb`, `former-buildings.glb` | The 3D models, as glTF |
| `/place/clumber-park/photo/commons-13926973.webp` | One photograph, by its id in `credits.json` |

Add `.json` to a place's page to get its data.

Each building and garden has a page too, such as `/place/clumber-park/chapel`. The last part is its `id` in the files above, with `former-` in front if it is no longer there. Walks are at addresses such as `/place/clumber-park/walk/history-walk`, and `/place/clumber-park/sources` says where everything came from. Anything else on the map can be linked to by its OpenStreetMap id, such as `/place/clumber-park/w135444349`.

Every page describes itself in [schema.org](https://schema.org) terms, as JSON-LD, for search engines and other programs.

## What to expect

- **Positions** are longitude then latitude. Heights are in metres, and `ele` is metres above sea level.
- **Outlines** of buildings with a model are the model seen from above. The rest come from OpenStreetMap or the laser survey. A building without one is a point.
- **`osm`, `listing` and `wikidata`** are its ids elsewhere, written as in [formats.md](formats.md).
- **`organisations`** says who looks after a place, as ids from `/organisations.json`. `operator` is the same as names.
- **`other_names`** holds a place's names in other languages, as a list for each with the usual one first: `cy` Welsh, `ga` Irish, `gd` Scottish Gaelic and `kw` Cornish. Most places have none.
- **`part_of`** is the id of the bigger place that a place stands inside. **`old_ids`** are ids it used to have, for matching data you downloaded earlier.
- **`websites`** are a place's pages on official websites, the main one for visitors first. Most places don't have theirs yet.
- **`model`** is the name of the building's node in the `.glb` file.
- **`evidence`** says how each thing about a building, garden or lake is known: `measured`, `recorded`, `photographs`, `typical` or `guess`, and from which sources in `credits.json`. `others` holds different answers from other sources.
- **`guessed`** lists what shouldn't be relied on. It is a summary of `evidence`, and `how` says the same in a sentence or two.
- **`events`** are what happened to a building after it was built, oldest first.
- **`known`**, on plants, says how sure we are. The top of the file explains each value. Only "recorded" means that somebody noted that tree or row.
- **`photos`** are ids from `credits.json`. They begin with where the photo is from, such as `commons` for Wikimedia Commons. The photographs have their own licences and aren't part of the data.

The shapes that a model is made from are left out. They are in the [OpenSCAD](openscad.md) file beside each building's file in this repository.

New fields may be added, but existing ones keep their names and meaning. The JSON Schemas are [published-place](../schemas/published-place.schema.json), [published-organisations](../schemas/published-organisations.schema.json), [published-features](../schemas/published-features.schema.json) and [published-credits](../schemas/published-credits.schema.json).

## Licence

The data is under the [Open Database License 1.0](https://opendatacommons.org/licenses/odbl/1-0/). Show the words in `attribution`, which each file carries, beside anything you make from it. If you publish an improved version of the data, use the same licence.

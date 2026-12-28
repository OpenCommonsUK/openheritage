# Using the data

Everything on openheritage.uk can be downloaded, with no key and from any website. These addresses don't change:

| Address | What it holds |
| --- | --- |
| `/places.geojson` | Every place in the United Kingdom's list. Places that have a 3D model have a `json_url` |
| `/organisations.json` | The bodies that look after them, with their charity and company numbers |
| `/sources.json` | Where the two lists above came from, with licences and credits |
| `/nation/wales.json` | The places in one nation |
| `/organisation/cadw.json` | One organisation, and the places it looks after |
| `/search.json?q=castle` | The places that a search finds, 100 at a time. `next` is the address of the next 100 |
| `/place/clumber-park.json` | One place, with links to all of its files |
| `/place/clumber-park/buildings.geojson` | Buildings that stand today |
| `/place/clumber-park/former-buildings.geojson` | Buildings that are no longer there, with what happened to them and what a visitor finds now |
| `/place/clumber-park/guide.geojson` | Gardens, avenues, lakes and views |
| `/place/clumber-park/plants.geojson` | Every tree and plant. It is large: 161,000 points for Clumber Park, 2 MB to download and 37 MB once opened |
| `/place/clumber-park/credits.json` | Sources and photographs, with their licences |
| `/place/clumber-park/buildings.glb`, `former-buildings.glb` | The 3D models, as glTF |
| `/place/clumber-park/chapel.json` | One building, garden or lake |
| `/place/clumber-park/walk/history-walk.json` | One walk, with its line |
| `/schema/place.json` | What one kind of file can hold, as a [JSON Schema](https://json-schema.org) |
| `/place/clumber-park/photo/commons-13926973.webp` | One photograph, by its id in `credits.json` |

Add `.json` to the address of any page to get its data. `/place/clumber-park.json` lists every page in the place. `/sitemap.xml` has the addresses of every page on the site.

A place that has no 3D model yet has a page and a `.json` too, with what the list says about it. Its `things`, `walks` and `files` are empty. In the lists for a nation, an organisation or a search, `has_model` says which places have one.

The data for one building, garden or walk is a GeoJSON feature, the same one as in the bigger files. It also has its `place`, its licence, and the `sources` and `photos` it names in full, so it can be used by itself.

Each building and garden has a page too, such as `/place/clumber-park/chapel`. The last part is its `id` in the files above, with `former-` in front if it is no longer there. Walks are at addresses such as `/place/clumber-park/walk/history-walk`, and `/place/clumber-park/sources` says where everything came from. Anything else on the map can be linked to by its OpenStreetMap id, such as `/place/clumber-park/w135444349`.

Every page describes itself in [schema.org](https://schema.org) terms, as JSON-LD, for search engines and other programs.

## What to expect

- **Positions** are longitude then latitude. Heights are in metres, and `ele` is metres above sea level.
- **Outlines** of buildings with a model are the model seen from above. The rest come from OpenStreetMap or the laser survey. A building without one is a point.
- **`osm`, `listing` and `wikidata`** are its ids elsewhere, written as in [formats.md](formats.md).
- **`organisations`** says who looks after a place, as ids from `/organisations.json`. `operator` is the same as names.
- **`other_names`** holds a place's names in other languages, as a list for each with the usual one first: `cy` Welsh, `ga` Irish, `gd` Scottish Gaelic and `kw` Cornish. Most places have none.
- **`part_of`** is the id of the bigger place that a place stands inside. **`old_ids`** are ids it used to have, for matching data you downloaded earlier. Addresses with an old id go on to the new one.
- **`websites`** are a place's own pages on the websites of the organisations that look after it, the main one for visitors first. About three in four places have one. Most of the Churches Conservation Trust's and the Landmark Trust's don't yet. One page can cover several places.
- **`url` and `json_url`** are the page and the data of anything that has a page of its own. Ordinary buildings don't.
- **`distance`**, on walks, is how far you walk in kilometres. `mapped_distance` is the length of the line, which is shorter if you go round more than once. The line has gaps where OpenStreetMap does.
- **`model`** is the name of the building's node in the `.glb` file.
- **`evidence`** says how each thing about a building, garden or lake is known: `measured`, `recorded`, `photographs`, `typical` or `guess`, and from which sources in `credits.json`. `others` holds different answers from other sources.
- **`guessed`** lists what shouldn't be relied on. It is a summary of `evidence`, and `how` says the same in a sentence or two.
- **`events`** are what happened to a building after it was built, oldest first.
- **`known`**, on plants, says how sure we are. The top of the file explains each value. Only "recorded" means that somebody noted that tree or row.
- **`photos`** are ids from `credits.json`. They begin with where the photo is from, such as `commons` for Wikimedia Commons. The photographs have their own licences and aren't part of the data.

The shapes that a model is made from are left out. They are in the [OpenSCAD](openscad.md) file beside each building's file in this repository.

New fields may be added, but existing ones keep their names and meaning.

## Schemas

Every JSON and GeoJSON file links to the [JSON Schema](https://json-schema.org) that it follows, which says what each field holds. The link is in two places:

- **`$schema`**, the first field in the file: `"$schema": "https://openheritage.uk/schema/place.json"`
- **the `Link` header**, for programs that look there: `Link: <https://openheritage.uk/schema/place.json>; rel="describedby"`

The photographs and `.glb` models don't have one.

| Schema | Files that follow it |
| --- | --- |
| [`/schema/places.json`](../schemas/published-places.schema.json) | `/places.geojson` |
| [`/schema/organisations.json`](../schemas/published-organisations.schema.json) | `/organisations.json` |
| [`/schema/sources.json`](../schemas/published-sources.schema.json) | `/sources.json` |
| [`/schema/nation.json`](../schemas/published-nation.schema.json) | `/nation/wales.json` |
| [`/schema/organisation.json`](../schemas/published-organisation.schema.json) | `/organisation/cadw.json` |
| [`/schema/search.json`](../schemas/published-search.schema.json) | `/search.json` |
| [`/schema/place.json`](../schemas/published-place.schema.json) | `/place/clumber-park.json` |
| [`/schema/features.json`](../schemas/published-features.schema.json) | A place's `buildings`, `former-buildings`, `guide` and `plants` |
| [`/schema/feature.json`](../schemas/published-feature.schema.json) | One building, garden, lake or walk |
| [`/schema/credits.json`](../schemas/published-credits.schema.json) | A place's `credits.json` |

In this repository they are the files in [schemas/](../schemas) that begin with `published-`. The others there describe the files in the repository, which are not quite the same as what is published. They are at addresses such as `/schema/repository/building.json`, because the published ones use parts of them. In `schemas/`, a `$ref` is relative to these addresses and not to the names of the files.

## Licence

The data is under the [Open Database License 1.0](https://opendatacommons.org/licenses/odbl/1-0/). Show the words in `attribution`, which each file carries, beside anything you make from it. If you publish an improved version of the data, use the same licence.

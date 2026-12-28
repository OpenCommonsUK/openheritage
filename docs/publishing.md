# Publishing

Finished models are never kept in git. When a change is merged, [a workflow](../.github/workflows/publish.yml) builds them and puts them on Cloudflare R2, at files.openheritage.uk, where the map reads them.

## What happens after a merge

1. The workflow looks at what has changed since the last time it finished. A change to one place builds that place. A change to `data/models/shared/`, `schemas/` or `pipeline/` could show up anywhere, so it builds every place.
2. Only files that came out different are sent. Every file keeps one address, such as `https://files.openheritage.uk/place/clumber-park/photo/thumbs.json`.
3. The [schemas](../schemas) are sent too, because every data file links to the one it follows.
4. `place/clumber-park/latest.json` gets a new version for that kind of file. The map reads it first, so visitors see the change within a minute or so.

Copies of files are kept in Cloudflare and in browsers for up to an hour. So that nobody gets some old files and some new ones, the map adds the version to the addresses it asks for, as in `thumbs.json?v=3b9eb46468804a59`. R2 takes no notice of it, but it means that a copy from before the change is never used. Anyone else can leave it off, and may get a file that is up to an hour old.

A map that somebody already has open could still mix the two until they reload it, because it fetches more of the ground as they move around.

If a run fails, the next one picks up everything it missed. To publish again without a merge, open the workflow on GitHub and press "Run workflow".

## Undo a change

Revert the pull request. The place is built again as it was before, and sent. To undo a change to the ground, trees or photographs, make them again too, as below. Files that are no longer made stay where they are until somebody deletes them.

## The ground, trees and photographs

These come from laser surveys and satellite pictures, take much longer to make and rarely change, so a merge doesn't make them again. After merging a change to a garden, a walk, a place's settings or `pipeline/landscape/`, open the [Publish workflow](../../../actions/workflows/publish.yml), press "Run workflow" and type the place's name, or several with spaces between. Up to 15 are made side by side, and one that fails doesn't stop the others. It downloads the source data, makes everything from the start and sends it, then deletes the downloads. Nobody has to upload anything.

The same can be done on any computer with the key to the bucket, set as in [Setting it up](#setting-it-up):

```sh
pip install -r requirements-landscape.txt
python3 -m pipeline landscape clumber-park
python3 -m pipeline publish clumber-park --landscape
```

They have folders and versions of their own, so publishing models never touches them. A place appears on the map once its models, landscape and photographs have all been sent.

### OpenStreetMap

The free servers that answer questions about OpenStreetMap are often too busy, and making many places would be unfair on them. So we keep a copy of the data around every place, cut into squares, in `sources/openstreetmap/` on files.openheritage.uk. The [OpenStreetMap workflow](../../../actions/workflows/openstreetmap.yml) makes it from Geofabrik's file of the United Kingdom. Run it every few months, or after adding places. A place that the copy doesn't cover still uses the free servers.

To use an edit that you have just made on OpenStreetMap, run the workflow a day later, delete `build/downloads/<place>/osm.json`, and make the place again.

## The site

[openheritage.uk](https://openheritage.uk) is a Cloudflare Worker. Cloudflare deploys it from `main` after each merge.

- **Files in `site/`** are served as they are.
- **[worker/index.js](../worker/index.js)** answers for everything else: the page of each place with a model, with its name and description filled in, and the [data files](data.md).
- **[worker/pages.js](../worker/pages.js)** makes the front page, the search, the map of every place, and a page for each nation, organisation and place without a model. They come from the published `places.geojson` and `organisations.json`, so a change to either list shows within about ten minutes of being published.
- **`site/img/places/`** can hold a picture of a place's model for the front page, 800 by 450 pixels, as `<slug>.webp`. A place without one is listed without a picture.
- **`site/img/share/`** can hold a picture for links to a place that are shared in messages and on social media, 1200 by 630 pixels, as `<slug>.jpg`. A place without one uses `openheritage.jpg`.
- **Scripts and styles** are at an address with a version in it, such as `/v/3b9eb4646880/js/main.js`, which browsers keep for a year. [worker/version.mjs](../worker/version.mjs) makes the version from what is in the files, so it only changes when one of them does. The Worker copies each version to `site/` in the bucket before it sends a page that asks for it. A deploy takes a few seconds to reach all of Cloudflare, and until then a location with the other version can still answer from there. So nobody gets some old files and some new ones. A version is about 1 MB, and any but the live one can be deleted after a day.
- **Safety headers**, such as the one that stops other sites from showing ours in a frame, are in `worker/index.js` and again in `site/_headers`, for the files that are served as they are. They turn off the camera, the microphone and the visitor's location. If the map ever needs one of those, change it in both.
- **[site/llms.txt](../site/llms.txt)** tells AI assistants what is here. Change it when an address on [the page about the data](https://openheritage.uk/data) changes. `/.well-known/security.txt` comes from the Worker and lasts a year from the last deploy.
- **files.openheritage.uk** is the `openheritage-builds` bucket itself. The map loads its big files from there, and Cloudflare keeps copies for an hour.

To run it on your computer, use `npm ci` and `npm run dev`. It has an empty bucket of its own, so for a working map use `python3 -m pipeline map` instead. For the front page and the other lists, put the published ones in that bucket first:

```sh
for list in places.geojson organisations.json; do
  curl -s --compressed "https://openheritage.uk/$list" -o "/tmp/$list"
  npx wrangler r2 object put --local "openheritage-builds/$list" --file "/tmp/$list"
done
```

`npm test` tests the Worker.

The "Suggest a fix" links go to the repository named by `REPOSITORY` in [site/js/frame.js](../site/js/frame.js).

## Who can make something go live

Everything that reaches `main` goes live, so only maintainers can put it there.

- **`main` has two sets of rules**, in Settings, then Rules. One needs a pull request, which only someone who can write here can merge, and lets repository admins past. It asks for no approval, because GitHub doesn't let people approve their own pull requests. If more people are given write access, set its required approvals to 1. The other stops everyone, admins too, from deleting `main` or rewriting its history.
- **A pull request from a fork** is checked without any secret, after a maintainer lets the check run. Nothing it makes is published.
- **Cloudflare** only builds `main`. Turning on its preview builds would run code from other branches with a Cloudflare key, so leave them off.

## Setting it up

The workflow needs a key that can write to the `openheritage-builds` bucket and nothing else.

1. In Cloudflare, open [R2 API tokens](https://dash.cloudflare.com/?to=/:account/r2/api-tokens) and create an account token. Choose "Object Read & Write", and apply it to `openheritage-builds` only.
2. On GitHub, open Settings, then Environments, and make one called `publish`. Limit its deployment branches to `main`.
3. Add two secrets to that environment: `R2_ACCESS_KEY_ID` and `R2_SECRET_ACCESS_KEY`. Don't add them to the repository's own secrets, because code on any branch here can read those.

Pull requests never get the key. They are built by [the check](../.github/workflows/check.yml), which has no secrets. The key can be used by anything merged into `main`, so changes to `.github/`, `pipeline/` and the `requirements` files always need a person to read them first.

To replace the key, make a new one, change the two secrets, then delete the old one in Cloudflare.

The bucket's address needs three things in Cloudflare: the custom domain `files.openheritage.uk`, a CORS policy that lets any site read it, and a cache rule for that domain that makes everything eligible for cache and keeps the time each file asks for.

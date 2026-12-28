# Publishing

Finished models are never kept in git. When a change is merged, [a workflow](../.github/workflows/publish.yml) builds them and puts them on Cloudflare R2, at files.openheritage.uk, where the map reads them.

## What happens after a merge

1. The workflow looks at what has changed since the last time it finished. A change to one place builds that place. A change to `data/models/shared/`, `schemas/` or `pipeline/` could show up anywhere, so it builds every place.
2. Each build goes in a folder named after its contents, such as `places/clumber-park/models/fe892a9f568d3c59/`. If nothing came out different, the folder is already there and nothing is sent.
3. `places/clumber-park/latest.json` is changed to point at the new folder. The map reads that file first, so visitors see the new version within a minute or so (the data files take up to an hour), and anyone already looking at the old one isn't interrupted.

If a run fails, the next one picks up everything it missed. To publish again without a merge, open the workflow on GitHub and press "Run workflow".

## Undo a change

Revert the pull request. The old build has the same name as before and is still there, so the map only has to be pointed back at it. Old builds are kept until somebody deletes them.

## The ground, trees and photographs

These come from laser surveys that are too big for the workflow, and they rarely change. Somebody makes them on their own computer, then:

1. attaches them to the [landscapes release](../../../releases/tag/landscapes) as `<place>.zip`, holding a `landscape` and a `photos` folder
2. opens the [Publish workflow](../../../actions/workflows/publish.yml), presses "Run workflow" and types the place's name

Publishing them also writes `photos/small/`, the little pictures on a place's sources page.

They have version folders of their own, so publishing models never touches them. A place appears on the map once its models, landscape and photographs have all been sent.

## The site

[openheritage.uk](https://openheritage.uk) is a Cloudflare Worker. Cloudflare deploys it from `main` after each merge.

- **Files in `site/`** are served as they are.
- **[worker/index.js](../worker/index.js)** answers for everything else: each place's page, with its name and description filled in, and the [data files](data.md), whose addresses stay the same while the version behind them changes.
- **files.openheritage.uk** is the `openheritage-builds` bucket itself. The map loads its big files from there, and they are kept in Cloudflare's cache for a year because a changed file always has a new name.

To run it on your computer, use `npm ci` and `npm run dev`. It has an empty bucket of its own, so for a working map use `python3 -m pipeline map` instead. `npm test` tests the Worker.

While this repository is private, the site doesn't link to it. To show the "Suggest a fix" links, set `REPOSITORY` in [site/js/frame.js](../site/js/frame.js).

## Setting it up

The workflow needs a key that can write to the `openheritage-builds` bucket and nothing else.

1. In Cloudflare, open [R2 API tokens](https://dash.cloudflare.com/?to=/:account/r2/api-tokens) and create an account token. Choose "Object Read & Write", and apply it to `openheritage-builds` only.
2. On GitHub, open Settings, then Environments, and make one called `publish`. Limit its deployment branches to `main`.
3. Add two secrets to that environment: `R2_ACCESS_KEY_ID` and `R2_SECRET_ACCESS_KEY`.

Pull requests never get the key. They are built by [the check](../.github/workflows/check.yml), which has no secrets. The key can be used by anything merged into `main`, so changes to `.github/`, `pipeline/` and the `requirements` files always need a person to read them first.

To replace the key, make a new one, change the two secrets, then delete the old one in Cloudflare.

The bucket's address needs three things in Cloudflare: the custom domain `files.openheritage.uk`, a CORS policy that lets any site read it, and a cache rule for that domain that makes everything eligible for cache and keeps the time each file asks for.

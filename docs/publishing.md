# Publishing

Finished models are never kept in git. When a change is merged, [a workflow](../.github/workflows/publish.yml) builds them and puts them on Cloudflare R2, where the map reads them.

## What happens after a merge

1. The workflow looks at what has changed since the last time it finished. A change to one place builds that place. A change to `data/models/shared/`, `schemas/` or `pipeline/` could show up anywhere, so it builds every place.
2. Each build goes in a folder named after its contents, such as `places/clumber-park/models/fe892a9f568d3c59/`. If nothing came out different, the folder is already there and nothing is sent.
3. `places/clumber-park/latest.json` is changed to point at the new folder. The map reads that file first, so visitors see the new version within a minute or so, and anyone already looking at the old one isn't interrupted.

If a run fails, the next one picks up everything it missed. To publish again without a merge, open the workflow on GitHub and press "Run workflow".

## Undo a change

Revert the pull request. The old build has the same name as before and is still there, so the map only has to be pointed back at it. Old builds are kept until somebody deletes them.

## The ground, trees and photographs

These come from laser surveys that are too big for the workflow, and they rarely change. Somebody with the key makes them on their own computer and sends them with `python3 -m pipeline publish <place> --landscape`. They have version folders of their own, so publishing models never touches them.

## Setting it up

The workflow needs a key that can write to the `openheritage-builds` bucket and nothing else.

1. In Cloudflare, open [R2 API tokens](https://dash.cloudflare.com/?to=/:account/r2/api-tokens) and create an account token. Choose "Object Read & Write", and apply it to `openheritage-builds` only.
2. On GitHub, open Settings, then Environments, and make one called `publish`. Limit its deployment branches to `main`.
3. Add two secrets to that environment: `R2_ACCESS_KEY_ID` and `R2_SECRET_ACCESS_KEY`.

Pull requests never get the key. They are built by [the check](../.github/workflows/check.yml), which has no secrets. The key can be used by anything merged into `main`, so changes to `.github/`, `pipeline/` and the `requirements` files always need a person to read them first.

To replace the key, make a new one, change the two secrets, then delete the old one in Cloudflare.

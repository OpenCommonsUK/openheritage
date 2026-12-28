# Reviewing a pull request

The check covers the format, licences, sizes and ids. These need a person.

1. **Does it look like the building?** Open the preview from the check's artifacts and compare it with a photograph.
2. **Is it honest?** `how` and `evidence` should match what the sources could really show. A neat model with no guesses and no survey deserves a question.
3. **Are the sources real and open?** Open one or two of them.
4. **Are the words fit to publish?** They should be in the contributor's own words, plain, and in British English.
5. **Does it agree with the survey?** For a place with a laser survey, the pull request should say what `compare` found, and explain every ✗.
6. **Is it one place?** Shared materials, parts, schemas and code should come separately.
7. **Could it mislead a visitor?** A building that has gone belongs in `former/`, and `today` should say so plainly.

## After merging a new place

Merging publishes its models, but not its ground, trees and photographs, and the map shows a place only when it has all of them.

1. Open the [Publish workflow](../../../actions/workflows/publish.yml), press "Run workflow" and type the place's slug. [publishing.md](publishing.md#the-ground-trees-and-photographs) says more.
2. When it has finished, open `openheritage.uk/place/<slug>` and look at the whole place, each thing in its guide and its sources.
3. Add its picture for the front page, and the one for links that people share, as [publishing.md](publishing.md#the-site) says. Contributors don't make these.

## Changes that affect everything

Pull requests that change `data/models/shared/`, `schemas/`, `pipeline/`, `site/`, `worker/` or `.github/` affect everything, so look at the previews of several buildings and read the code. Never run code from a pull request before reading it. OpenSCAD files are the exception, as long as `pipeline` runs them: it keeps them [away from the computer](formats.md#why-shapes-are-in-openscad). Don't open a stranger's in the OpenSCAD app without reading it. Once merged, code in `.github/`, `pipeline/` and the `requirements` files can use [the key that publishes](publishing.md). Code in `site/` and `worker/` is live on openheritage.uk as soon as it is merged.

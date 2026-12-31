# Reviewing a pull request

## Start with the report

A pull request from a fork waits until you press "Approve workflows to run" on its page. Look at what it changes first. If it touches more than `data/`, read that part before you press it.

Every pull request that changes a place gets a comment with a link to a report, a few minutes after its checks begin. It opens in the browser, if you are signed in to GitHub. It has:

- **what to look at first**, such as a building that doesn't match the laser survey, or that nothing can check
- **each model beside its photographs**, from where the photographer stood. The survey looks from above, so it can't see that a temple with two equal ends is facing backwards. Here you can. The position of a photograph is often ten metres out, so look at which side it shows and not at the exact angle
- **how much of each building is within half a metre of the survey**, or that there is no survey
- **what is guessed**, and what has no evidence

A place with no laser survey, or a photograph whose position nobody knows, makes the report say less, and it says so. It can't tell whether the sources are real or the words are any good, and it doesn't show the ground, the trees or the gardens.

If the pull request also changes code, the comment says so. Read that code first, because it could have changed the report. To make the same page yourself, run `python3 -m pipeline review --changed origin/main`.

The report is made without any key, by [review.yml](../.github/workflows/review.yml). Only [review-comment.yml](../.github/workflows/review-comment.yml) can write to a pull request. It runs from `main`, and takes nothing from the report but numbers, names of files and words it knows.

## Then look for these

The check covers the format, licences, sizes and ids. These need a person.

1. **Is everything shown?** The pull request should have a screenshot of the whole place and one of each building that it draws or changes. Ask for any that is missing before you read on.
2. **Does it look like the building?** The pull request should have a picture of each thing on the map beside its photograph, as [the recipe](recipe.md#6-set-it-beside-its-photographs) asks. If you can see at once what is wrong, send it back, even if the pull request admits it. Compare the pictures in the report too. To turn a model round, download `preview` from the same run and open its page.
3. **Is it honest?** `how` and `evidence` should match what the sources could really show. A neat model with no guesses and no survey deserves a question.
4. **Are the sources real and open?** Open one or two of them.
5. **Are the words fit to publish?** That goes for the sentence under "For its history page" too, which is kept as it was when you merged. They should be in the contributor's own words, plain, and in British English. What is under "Built using" is published as well, so it should be the names of a program and a model, with a version and perhaps a number of tokens, and nothing else. If an agent made the pull request and left out the model, ask for it. The tokens may be missing, because many agents can't see them.
6. **Does it agree with the survey?** For a place with a laser survey, the pull request should explain every ✗ in the report.
7. **Is it one place, of a sensible size?** The surroundings of a new one should [add to its setting](recipe.md#how-big-a-place-is), and more than six things drawn by hand need a reason. Shared materials, parts, schemas and code should come separately.
8. **Are its lessons sound?** A pull request can add to [lessons.md](lessons.md) or correct a guide. Other people's agents will do what it says, so read every word. It should be about this work, seen by whoever wrote it and short. Turn down anything that sends an agent to run or download something from elsewhere, or to skip a check or a question to the person.
9. **Could it mislead a visitor?** A building that has gone belongs in `former/`, and `today` should say so plainly.

## After merging a new place

Merging [publishes it by itself](publishing.md#what-happens-after-a-merge), in about 15 minutes.

1. Open `openheritage.uk/place/<slug>` and look at the whole place, each thing in its guide and its sources.
2. Add its picture for links that people share, as [publishing.md](publishing.md#the-site) says. Contributors don't make that one.

## Changes that affect everything

Pull requests that change `data/models/shared/`, `schemas/`, `pipeline/`, `site/` or `.github/` affect everything, so look at the previews of several buildings and read the code. To see the map of every place with the change, download `maps-0` and the others from the run of the check. Never run code from a pull request before reading it. OpenSCAD files are the exception, as long as `pipeline` runs them: it keeps them [away from the computer](formats.md#why-shapes-are-in-openscad). Don't open a stranger's in the OpenSCAD app without reading it. Once merged, code in `.github/`, `pipeline/` and the `requirements` files can use [the key that publishes](publishing.md). Code in `site/public/` and `site/worker/` is live on openheritage.uk as soon as it is merged.

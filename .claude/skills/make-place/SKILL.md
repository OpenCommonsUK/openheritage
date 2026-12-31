---
name: make-place
description: Make one small place in 3D from start to finish, in short passes. Only for a place in data/places.geojson that has no folder in data/models/places/ yet.
argument-hint: <slug>
disable-model-invocation: true
context: fork
agent: place-maker
model: sonnet
---

Make the place `$ARGUMENTS` in 3D. If that isn't one slug from `data/places.geojson`, or it has a folder in `data/models/places/` already, say so and stop.

You coordinate. Three helpers do the drawing, one after another, and each starts fresh. **Everything you read is read again at each step you take after it**, so:

- Send the output of long commands to `build/notes/<slug>/log.txt`, and print only its last lines.
- Don't read `docs/recipe.md` or `AGENTS.md` from end to end. This page has the steps. Look up a part of them if you are stuck.
- Look at one picture a step, and only if it can change what you do.
- Don't draw or correct a shape yourself.

Use `.venv/bin/python` if it is there, and `python3` if not. `python` below means that one.

## 1. Set up

1. If `git status` shows changes, stop and say so. Then `git fetch origin main` and `git switch -c <slug> origin/main`.
2. `mkdir -p build/notes/<slug>`. Find the place's line in `data/places.geojson` with `grep`.
3. Look for a 3D scan of the place with an open licence, as "Look for one first" and "See whether you can use it" in `docs/scans.md` say. A few searches are enough. Write what you found in `build/notes/<slug>/scans.md`. **If one can be used, stop and say so**, with its link, maker and licence, because the person may have to fetch it and there is less to draw. Search once for measured drawings too, as "Archaeologists' records" in `docs/sources.md` says, and note any that can be used in the same file. If there is no scan to use, or if that file was there before you began, go on.
4. `python -m pipeline basic <slug> --across 400 --walls <what most walls are> --roof <what most roofs are>`. Take more than 400 metres only if the place itself is larger. It ends with a ✗ about the front page's picture, which comes later.
5. `python -m pipeline photos <slug>`, then `python -m pipeline landscape <slug>`. `photos` lists the ones that openheritage.uk has already first, and those arrive at once. This takes minutes, and photographs from Wikimedia can take longer. Never run it twice at the same time, because Wikimedia Commons refuses quick requests.
6. Put all the photographs on one sheet, with their ids, and look at it. Take out those that don't show the place, with `photos <slug> --without <id>`. **Stop and say so if none shows the main building from outside.** In England, run the first command in `docs/aerial-photos.md` too, for a photograph from straight above. If there is one in ordinary colour and `gdalinfo --formats` or `build/ecw/ecwread` can read it, save the piece with the place in it as `build/notes/<slug>/above.jpg`, and name it in the note. If nothing here can read it, go on without, and say so at the end. Look too at `https://files.openheritage.uk/sources/sentinel-2/place/<slug>.jpg`, the place from a satellite in the four seasons, and put in the note which woods are bare in winter.
7. Find the main building's id in the place's `README.md`, and `python -m pipeline start <slug> <name> --osm <id>`.
8. `python -m pipeline survey <slug> <name> > build/notes/<slug>/survey.txt`. If its last lines have a ✗, change the building's `geometry` to move the shape, and run it again. Do this before anybody draws. If there is no laser survey, stop and say so.
9. `python -m pipeline views <slug> <name>`, and look at the sheet it makes. Put right what is wrong round the building:
   - Brown or pink grass is from a drought. Choose another summer in `sentinel` in `place.json`, delete `build/downloads/<slug>/satellite.npz` and run `landscape <slug> --no-photos` again.
   - Water that is missing: add its id to `water` in `place.json`. If it isn't on OpenStreetMap, `python -m pipeline water <slug> <name> --at <latitude> <longitude>`.

## 2. Write the note

Write `build/notes/<slug>/note.md`, one page at most. The helpers know nothing else about the place:

- What it is, in two sentences, with the sources.
- What to draw, the main thing first. One to three things is usual, and six the most.
- For each: its file, which way `x` and `y` run, the main sizes from the survey, and which photograph shows which side. Say which sides no photograph shows.
- What else to do: what goes in the guide, which `view` in `place.json` shows the building best, and what to leave out.

## 3. Run the helpers

Start each with the Agent tool, only when the one before has finished. Tell it the slug, and nothing that the note already says.

1. `place-drawer` draws everything in the note.
2. Run `python -m pipeline views <slug> <name>` for each thing it drew. Then `place-critic` lists the faults. Run it once.
3. `place-fixer` corrects them.

If one stops half way, start it again once, and tell it what is left. If it stops again, go on with what there is, and say so at the end.

## 4. Finish

1. `python -m pipeline around <slug>`. Look at its sheets once, for a wall, a pit or a spike in the ground, and anything that floats.
2. `python -m pipeline check <slug> --online` has to say that everything is fine.
3. Commit the place's folder, its line in `data/places.geojson` if you changed it, and its picture in `site/public/img/places/`. **Don't push, and don't open an issue or a pull request.** Those are public, so the person has to see the pictures first.

End with this, in 200 words at most:

- What is drawn, what is guessed, and which faults are left.
- Which scans you found, from `build/notes/<slug>/scans.md`, or that there were none. This goes in the place's issue later.
- Where the pictures are: `build/screenshots/<slug>/` and `build/views/<slug>/`.
- That the description of the pull request is in `build/notes/<slug>/pull-request.md`, and that after a yes, "Open the pull request" in `AGENTS.md` says how to send it.

- That the line `Tokens:` in it is empty, and that `/usage` shows them the numbers to add up for it, as "Open the pull request" says.

Never say what the work cost in money, in a file, a commit or a pull request. The number of tokens goes on its line under "Built using" and nowhere else.

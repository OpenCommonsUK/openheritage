# Making a place, from start to finish

This is for a person or an AI agent who makes a whole place alone. [AGENTS.md](../AGENTS.md) has the rules and says how each file works. This page says what to do in which order, and when it is good enough. One place is one pull request. Do [Before you start](../AGENTS.md#before-you-start) and [Set up](../AGENTS.md#set-up) first.

## Two versions

| | Basic | Full |
| --- | --- | --- |
| Ground, trees, water and paths | Yes, from surveys and maps | The same |
| Ordinary buildings and walls | Measured by laser, with usual windows and doors | The same |
| What people come to see | A plain block, or nothing | Drawn by hand from photographs and the survey |
| Guide, with a sentence or two on each thing | No | Yes |
| Photographs | No | Yes, each one looked at |
| Made by | `basic`, with nobody drawing | A person or an agent |

**Never call a basic version finished.** A ruin, a stone circle or a cross isn't in it at all, because maps and surveys don't show them as buildings.

## 1. Find out what is there

1. Read the place's line in `data/places.geojson`, its entry in the official list, and its organisation's page if you can open it.
2. Write down **what people come to see**. That is what you draw, and nothing else is. A small place has one thing, most have three to six, and few need more than fifteen.
3. Look for somebody who measured it long ago. The [Royal Commissions' inventories](sources.md#old-surveys), county by county, often give the height, the thickness and the date of each part, and what the carving was before it wore away.
4. For each, note its OpenStreetMap id, its list number, which open photographs show it and from which sides, and whether the survey covers it.
5. Correct the place's line first if it is wrong or an id is missing. Its `wikidata` id matters most, because `photos` uses it to find pictures that nobody gave a position. Give it `websites`, its page for visitors on the website of whoever runs it. The map links to it, and `check` asks for it. If two organisations share a place, give both pages, with the one that lets people in first.

**Stop and ask** the person you work for, or in the place's issue, if the pin is somewhere else than the place, if sources disagree about what stands there today, or if there is no open photograph of the main thing.

## 2. Make the basic version

```sh
python3 -m pipeline basic <slug> --across 600 --walls stone --roof slate
python3 -m pipeline landscape <slug>
python3 -m pipeline map <slug>
```

- `--across` is what a visitor would walk round, with some fields or streets around it. 400 is enough for a cross or a chapel, 600 to 1000 for a castle or an abbey, and 1500 to 3000 for an estate.
- **Take in the town or village beside it.** If a place stands in one or next to one, make `--across` wide enough to hold it, with its ordinary buildings as `basic` measures them. A castle over an empty field looks wrong when a visitor knows that there is a town there.
- To run `basic` again, leave out `--across`. The area is in `place.json` by then, even if the first try stopped part of the way, such as when no OpenStreetMap server answered.
- `--roof` can be `slate`, `roof_tiles`, `thatch` or `lead`, and `--walls` can be `brick`, `stone`, `plaster` or `wood`.
- Look at the map before you draw anything. See that the ground isn't stepped or torn, that the trees are where the pictures show them, and that streams and roads lie on the ground.
- See that the grass is the colour it is in photographs. `basic` can choose a day in a drought. To take another, change `sentinel` in `place.json`, delete `build/downloads/<slug>/satellite.npz` and run all of `landscape` again.
- Look for ordinary buildings that have the wrong kind of windows. A church gets the windows of a house until it is drawn. If it isn't on your list but would look wrong, `start` it, give it the right walls and roof, and leave out its windows and doors.

## 3. Choose the photographs

```sh
python3 -m pipeline photos <slug>
python3 -m pipeline landscape <slug> photos
```

Look at every one. Titles are often wrong. Take out those of somewhere else, those that show people closely, and those that say nothing, with `--without <id>`. Never run this for two places at the same time, because Wikimedia Commons refuses quick requests.

It can take an hour, so start it as soon as the photographs are chosen, and carry on. The map opens without them. Until they are here, draw a first version from the survey and from what has been written, but no windows, doors or carving. Those are nearly always wrong before you see a photograph.

## 4. Draw one thing at a time

For each thing on your list, with the most important first:

1. **Measure.** Write the sizes at the top of the `.scad` file, and where each came from. The survey sees the top of the tiles, so put the roof's outside there, not its timbers. If two surveys disagree, something may have changed between them: compare their dates before you believe either.
2. **Say what you expect**, before you look at a picture of your own model: how many windows, how high the ridge is beside the tower, which end is nearer the road.
3. **Draw it** with [the shape library](openscad.md). `ruined_wall()` is for ruins, `rough_stone()` for standing stones, and a part that is `inside` or `underground` for rooms.
4. **Preview it**, and hold it beside two photographs from different sides. For at least one, compare it from where the photographer stood. `python3 -m pipeline review` sets the two side by side, for photographs that are in the building's `photos` and have a position in `photos.csv`. That shows whether it faces the right way. The survey can't, because a symmetrical building turned half round looks the same from above.
5. **Compare it**: `python3 -m pipeline compare <slug> <name>` sets it against the laser survey from above, and says where it is wrong.
6. **Correct it.** After two rounds of corrections, stop, and say what is still wrong. Whatever you don't know is a guess, so say so in `evidence`.

Draw no more than the photographs show. A plain wall is better than windows that you made up.

- The ground on the map is a height every 2 metres, so a mound or a step that is smaller than about 5 metres across nearly disappears. Make it a part of the shape that stands on it.
- For walls and roofs that matter, fit your sizes to the laser points themselves. They are in `build/downloads/<slug>/laser/`, and `laspy` reads them.
- `carved-stone` and `carved-red-sandstone` have no joints. Use them for a cross, a font or anything else cut from one block.
- The position that a photograph gives can be 10 metres out. If things in the picture don't line up, move the camera until they do, and then judge the model.

If you need a material, a part or a format that doesn't exist, make it in a pull request of its own. For a colour alone, you can use the nearest material instead, and say in `evidence` and in the pull request what it should be.

## 5. Write the guide

Put everything that a visitor would look for in `guide.geojson` or in its building file, with a `group`. Write a sentence or two about each in your own words, from sources that you name. Set `view` so that the thing fills the picture and is seen from its best side. Then put the names in order in `guide` in `place.json`, as somebody would walk round. Start with what people come for, because the page lists the group of the first entry first: Landscape at the Giant's Causeway, Gardens at Clumber Park.

## 6. See whether it is good enough

Every one of these has to be true:

- [ ] `python3 -m pipeline tidy` changes nothing, and `python3 -m pipeline check <slug> --online` says everything is fine.
- [ ] `python3 -m pipeline compare <slug>` has no ✗, or the pull request says why the survey is wrong, such as a tree over the roof or a building that is newer than the survey.
- [ ] You have read `build/review/report.html`, which `python3 -m pipeline review` makes, and nothing in it surprises you. It sets each model beside its photographs, and is what the reviewer gets.
- [ ] Everything on the list from step 1 is on the map, or the pull request says why it isn't.
- [ ] Every thing that was drawn has been held beside a photograph, or its `details` are called a guess.
- [ ] Every building that was drawn faces the right way, seen on the map from where a photographer stood.
- [ ] Somebody who didn't draw it, such as a fresh agent, was given only the photographs and pictures of the model, and what they found is corrected or explained.
- [ ] Nothing is called `measured` that no survey covers.
- [ ] You looked at the map, not only the previews: the whole place, each entry in the guide from its `view`, one view from the ground, and one on a narrow screen. Nothing floats, sinks, flickers or stands in a road.
- [ ] `python3 -m pipeline cover <slug>` has taken the picture for the front page, `site/img/places/<slug>.webp`, from the finished map. You looked at it, and it shows what people come for. If the whole place doesn't, add the name of something in the guide, such as `cover clumber-park chapel`.
- [ ] The link to the official website is there, and opens the page about this place.
- [ ] Nothing in the browser's console is an error.
- [ ] A visitor couldn't be misled. What has gone is in `former/`, and what is closed or on private land says so.

## 7. Send it

Open one pull request with the place's name. Say what is drawn, what is guessed and what you left out, and add a picture of the map for each main thing. Give the hours it took, and what had to be corrected after the first try, so that the next place goes better.

[Open the pull request](../AGENTS.md#open-the-pull-request) says how to send it from a fork, and what happens then. Merging publishes it, with its ground, trees and photographs, in about 15 minutes. Then look at the public page.

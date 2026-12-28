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
3. For each, note its OpenStreetMap id, its list number, which open photographs show it and from which sides, and whether the survey covers it.
4. Correct the place's line first if it is wrong or an id is missing. Give it `websites`, its page for visitors on the website of whoever runs it. The map links to it, and `check` asks for it. If two organisations share a place, give both pages, with the one that lets people in first.

**Stop and ask** the person you work for, or in the place's issue, if the pin is somewhere else than the place, if sources disagree about what stands there today, or if there is no open photograph of the main thing.

## 2. Make the basic version

```sh
python3 -m pipeline basic <slug> --across 600 --walls stone --roof slate
python3 -m pipeline landscape <slug>
python3 -m pipeline map <slug>
```

- `--across` is what a visitor would walk round, with some fields or streets around it. 400 is enough for a cross or a chapel, 600 to 1000 for a castle or an abbey, and 1500 to 3000 for an estate.
- Look at the map before you draw anything. See that the ground isn't stepped or torn, that the trees are where the pictures show them, and that streams and roads lie on the ground.
- Look for ordinary buildings that have the wrong kind of windows. A church gets the windows of a house until it is drawn.

## 3. Choose the photographs

```sh
python3 -m pipeline photos <slug>
python3 -m pipeline landscape <slug> photos
```

Look at every one. Titles are often wrong. Take out those of somewhere else, those that show people closely, and those that say nothing, with `--without <id>`. Never run this for two places at the same time, because Wikimedia Commons refuses quick requests.

## 4. Draw one thing at a time

For each thing on your list, with the most important first:

1. **Measure.** Write the sizes at the top of the `.scad` file, and where each came from.
2. **Say what you expect**, before you look at a picture of your own model: how many windows, how high the ridge is beside the tower, which end is nearer the road.
3. **Draw it** with [the shape library](openscad.md). `ruined_wall()` is for ruins, `rough_stone()` for standing stones, and a part that is `inside` or `underground` for rooms.
4. **Preview it**, and hold it beside two photographs from different sides. For at least one, put the map's camera where the photographer stood (`photos.csv` has the position of most), and compare the two pictures. That shows whether it faces the right way. The survey can't, because a symmetrical building turned half round looks the same from above.
5. **Compare it**: `python3 -m pipeline compare <slug> <name>` sets it against the laser survey from above, and says where it is wrong.
6. **Correct it.** After two rounds of corrections, stop, and say what is still wrong. Whatever you don't know is a guess, so say so in `evidence`.

Draw no more than the photographs show. A plain wall is better than windows that you made up.

If you need a material, a part or a format that doesn't exist, make it in a pull request of its own.

## 5. Write the guide

Put everything that a visitor would look for in `guide.geojson` or in its building file, with a `group`. Write a sentence or two about each in your own words, from sources that you name. Set `view` so that the thing fills the picture and is seen from its best side. Then put the names in order in `guide` in `place.json`, as somebody would walk round.

## 6. See whether it is good enough

Every one of these has to be true:

- [ ] `python3 -m pipeline tidy` changes nothing, and `python3 -m pipeline check <slug> --online` says everything is fine.
- [ ] `python3 -m pipeline compare <slug>` has no ✗, or the pull request says why the survey is wrong, such as a tree over the roof or a building that is newer than the survey.
- [ ] Everything on the list from step 1 is on the map, or the pull request says why it isn't.
- [ ] Every thing that was drawn has been held beside a photograph, or its `details` are called a guess.
- [ ] Every building that was drawn faces the right way, seen on the map from where a photographer stood.
- [ ] Somebody who didn't draw it, such as a fresh agent, was given only the photographs and pictures of the model, and what they found is corrected or explained.
- [ ] Nothing is called `measured` that no survey covers.
- [ ] You looked at the map, not only the previews: the whole place, each entry in the guide from its `view`, one view from the ground, and one on a narrow screen. Nothing floats, sinks, flickers or stands in a road.
- [ ] The link to the official website is there, and opens the page about this place.
- [ ] Nothing in the browser's console is an error.
- [ ] A visitor couldn't be misled. What has gone is in `former/`, and what is closed or on private land says so.

## 7. Send it

Open one pull request with the place's name. Say what is drawn, what is guessed and what you left out, and add a picture of the map for each main thing. Give the hours it took, and what had to be corrected after the first try, so that the next place goes better.

[Open the pull request](../AGENTS.md#open-the-pull-request) says how to send it from a fork, and what happens then.

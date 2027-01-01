# Contributing

Thank you for helping. If you have an AI agent, begin at [openheritage.uk/contribute](https://openheritage.uk/contribute), which gives you something to paste into it. This page is the longer version, from easiest to most involved.

## Report a mistake

[Open an issue](../../issues/new/choose) and say what is wrong and how you know. Add a link to it on the map and a screenshot. A photograph of the real thing helps a lot, if you took it or it has an open licence.

If a building's outline, a path or a tree is in the wrong place, fix it on [OpenStreetMap](https://www.openstreetmap.org) instead. It helps everyone who uses that map, and we pick it up the next time a place is built.

## Change some words or facts

Every file can be edited on GitHub. Open it, press the pencil, make the change and propose it. A check runs by itself and tells you if anything needs fixing.

- General facts about a place are in [data/places.geojson](data/places.geojson).
- What the guide says about a building is in its own file, in the place's `buildings` folder. The place's README lists which file is which.

## Make or improve a model

A model is a text file that describes a building as walls, roofs, windows and other shapes, in [OpenSCAD](docs/openscad.md). You can write it by hand, ask an AI agent to do it, or make a model in Blender.

[AGENTS.md](AGENTS.md) has every step. It is written for agents, and it works for people too. We keep [lists of what still looks wrong](https://github.com/OpenCommonsUK/openheritage/issues?q=is%3Aopen+label%3A%22good+first+issue%22), and one line of one of them makes a good first contribution.

With an agent, give it this:

> Help me to make my first contribution to OpenHeritage. Follow the guide at https://github.com/OpenCommonsUK/openheritage/blob/main/AGENTS.md

## Pass on what you learnt

If you or your agent found out something the hard way, or a guide is wrong, add it to [the lessons](docs/lessons.md#add-what-you-learn) or correct the guide, in the same pull request. Agents that come after yours will read it.

## Add a whole place

Most places have no model yet. A place is its ground, trees and ordinary buildings, which are made from open surveys by one command, and the few things that people come to see, which somebody has to draw.

Most people will want an AI agent for this. Give it this, with the name of the place and its page on openheritage.uk:

> Help me to make a 3D model of Kinwarton Dovecote (https://openheritage.uk/place/kinwarton-dovecote) for OpenHeritage. Follow the guide at https://github.com/OpenCommonsUK/openheritage/blob/main/AGENTS.md

It needs an agent that can run programs on a computer, and not only a chat. Before you send its work, look at the pictures and compare them with photographs, because you are the one who sends it. A very small place took an agent about an hour and a half, much of it waiting for downloads. A castle or an estate takes far longer.

When you begin, [say that you are making it](https://github.com/OpenCommonsUK/openheritage/issues/new?template=making.yml), so that nobody else starts the same place. [The open ones](https://github.com/OpenCommonsUK/openheritage/issues?q=is%3Aopen+label%3Amaking) are the list of what is being made now. An issue keeps the place for you until two weeks after your last news.

## What we ask

1. **Say what you know and what you guessed.** Every building file has `evidence`, which says how each thing is known. A guess is fine if it says so.
2. **Use open sources only.** Never trace, measure or copy from Google Maps, Google Earth, Street View, Bing, Apple Maps or any other closed source. [docs/sources.md](docs/sources.md) lists good open ones.
3. **Write descriptions in your own words**, in British English.
4. **Send your own work.** By opening a pull request, you agree that your changes to `data/` are released under the [Open Database License](data/LICENSE.md) and your changes to code under the [MIT licence](LICENSE), and you confirm that you have the right to do that.
5. **Keep people out of it.** No names or pictures of private people, and nothing about how a building is secured.

If an AI agent helped, the pull request says which program, model and version, under "Built using", and how many tokens it took if the agent can see that. Your agent [fills that in](AGENTS.md#open-the-pull-request), and it goes on the history page of the place. If you made it without AI, write "By hand" there.

A maintainer looks at every pull request before it is merged, and may ask for changes. [docs/reviewing.md](docs/reviewing.md) says what they look at. A place appears on the map about 15 minutes after it is merged.

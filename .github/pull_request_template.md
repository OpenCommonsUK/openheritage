## What changed

<!-- The place, the building, what was wrong or missing, and what is different. If it is one line of an issue, write "Part of #" and its number. -->

## How you know

<!-- Your sources, with links, what you had to guess and what is still wrong. For a place with a laser survey, what `python3 -m pipeline compare` found. -->

## For its history page

<!-- For a place: one plain sentence for visitors on what is different, such as "The chapel has its spire again." It goes on openheritage.uk/place/<slug>/history with your screenshots. If nobody can see a difference, write "Nothing." and it is left out. Left empty, the title of this pull request is used. -->

## Built using

<!-- What made this, for the history page. An AI agent fills this in: the program, the model and its version, such as "Claude Code", "Claude Opus" and "5.6". If several models did a real part of it, add a "Model:" and a "Version:" line for each, the one that drew the most first. A model that ran in another program goes under an "Agent:" line of its own. "Tokens" is the number that all of them used for this, counted as AGENTS.md says. Leave empty what you don't know, and never guess. If a person made it without AI, write "By hand" instead. -->

Agent:
Model:
Version:
Tokens:

## What it looks like

<!-- For a place: a screenshot of the whole of it, and one of each building that you drew or changed. `python3 -m pipeline screenshots <slug>` takes them, and with --send it writes the lines to paste here. For something that was drawn already, add one from before. For anything else that can be seen, a picture before and after. -->

## Before you send it

- [ ] `python3 -m pipeline check` says everything is fine
- [ ] I looked at every screenshot, and the pull request shows the whole place and each building that I drew or changed
- [ ] For a whole place: every line of [the list in the recipe](https://github.com/OpenCommonsUK/openheritage/blob/main/docs/recipe.md#8-see-whether-it-is-good-enough) is true, or I say above why it isn't
- [ ] Anything I learnt that the guides don't say is in [the lessons](https://github.com/OpenCommonsUK/openheritage/blob/main/docs/lessons.md#add-what-you-learn), or there was nothing
- [ ] Nothing was traced, measured or copied from Google, Bing, Apple or any other closed source
- [ ] It is my own work, and I release changes to `data/` under the ODbL and changes to code under the MIT licence
- [ ] If an AI agent helped, I have looked at its pictures and read what it wrote here

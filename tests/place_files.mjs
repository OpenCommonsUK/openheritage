// Makes what the pages of every place say twice, from its own small file and from the whole lists, for test_place_files.py. It is given the
// folder of the lists and the files, one on each line, and prints the ids of the places for which the two are different.
import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import * as data from '../site/worker/data.js';
import { forget, lists } from '../site/worker/list.js';
import { facts, nearbyOnMap, onMap, photos } from '../site/worker/pages.js';
import { listsOf } from '../site/worker/place-file.js';
import { aboutPlace } from '../site/worker/schema-org.js';

const [folder, made] = process.argv.slice(2);
const bucket = (read) => ({ BUILDS: { get: async (key) => ({ json: async () => JSON.parse(read(key)) }) } });
const whole = await lists(bucket((name) => readFileSync(join(folder, name), 'utf8')));
const files = new Map(
  readFileSync(made, 'utf8')
    .trim()
    .split('\n')
    .map((line) => [`place/${JSON.parse(line).place.id}/page.json`, line]),
);
forget();
const small = bucket((key) => files.get(key)); // it hasn't got the lists

const says = (all, id) => {
  const place = all.byId.get(id);
  const shown = { pictures: new Set(all.places.filter((one) => one.modelled).map((one) => one.id)), files: 'https://files.example' };
  const drawnHere = [...all.elsewhere].filter(([, one]) => one.model_in.place === id).map(([at, one]) => [at, one.id, one.name]);
  return JSON.stringify([
    facts(all, '', place, shown),
    photos(all, '', place, shown.files),
    nearbyOnMap(all, place, shown),
    onMap(all, place),
    data.facts(all, place),
    aboutPlace(all, place),
    drawnHere,
  ]);
};
const different = [];
for (const { id } of whole.places) if (says(await listsOf(small, id), id) !== says(whole, id)) different.push(id);
console.log(JSON.stringify({ places: whole.places.length, different }));

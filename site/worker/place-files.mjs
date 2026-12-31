// Prints the small file of each place, one on each line, from the lists in a folder. pipeline/place_files.py runs this and sends them. They
// are made here, and not in Python, so that what is nearby and what belongs to what are worked out by the code that the site uses.
import { existsSync, readFileSync } from 'node:fs';
import { join } from 'node:path';
import { lists } from './list.js';
import { placeFile } from './place-file.js';

const folder = process.argv[2];
const get = async (name) => {
  const path = join(folder, name);
  return existsSync(path) ? { json: async () => JSON.parse(readFileSync(path, 'utf8')) } : null;
};
const all = await lists({ BUILDS: { get } });
process.stdout.write(all.places.map((place) => `${JSON.stringify(placeFile(all, place))}\n`).join(''));

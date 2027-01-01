// Makes the small copies of the pictures in site/public/img/places/ that lists and the markers on the map show, in small/ there. They
// aren't in git. Wrangler runs this before `dev` and `deploy`.
import { mkdirSync, readdirSync, statSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import sharp from 'sharp';

const WIDE = 320; // pixels: enough for a list on a phone, where the picture is 94 pixels wide before it is cropped, and each is drawn with three
const folder = fileURLToPath(new URL('../public/img/places/', import.meta.url));
const made = (path) => statSync(path, { throwIfNoEntry: false })?.mtimeMs || 0;

mkdirSync(`${folder}small`, { recursive: true });
await Promise.all(
  readdirSync(folder)
    .filter((name) => name.endsWith('.webp'))
    // Not those that are there, or `dev`, which watches the folder, would never stop making them
    .filter((name) => made(`${folder}small/${name}`) < made(folder + name))
    .map((name) => sharp(folder + name).resize(WIDE).webp({ quality: 78, effort: 6 }).toFile(`${folder}small/${name}`)),
);

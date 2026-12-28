// Writes build/site-version.js, which the Worker is built with. Wrangler runs this before `dev` and `deploy`, and `npm test` does too.
import { createHash } from 'node:crypto';
import { mkdirSync, readFileSync, readdirSync, writeFileSync } from 'node:fs';

const at = (path) => new URL(`../${path}`, import.meta.url);
const hash = createHash('sha256'),
  files = [];
for (const folder of ['css', 'js', 'lib'])
  for (const name of readdirSync(at(`site/${folder}`)).sort()) {
    hash.update(`${folder}/${name}\0`).update(readFileSync(at(`site/${folder}/${name}`)));
    if (/\.(css|js)$/.test(name)) files.push(`/${folder}/${name}`);
  }
mkdirSync(at('build'), { recursive: true });
writeFileSync(
  at('build/site-version.js'),
  `export const VERSION = '${hash.digest('hex').slice(0, 12)}';\nexport const BUILT = '${new Date().toISOString()}';\nexport const FILES = ${JSON.stringify(files)};\n`,
);

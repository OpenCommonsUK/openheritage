// Asks the site's Worker for some addresses, for site_answers.py. It is given {files, paths} and prints what each one answers.
import { text } from 'node:stream/consumers';
import worker from '../worker/index.js';

const { files, paths } = JSON.parse(await text(process.stdin));
const get = async (key) =>
  key in files
    ? {
        httpEtag: '"tag"',
        body: JSON.stringify(files[key]),
        json: async () => files[key],
        writeHttpMetadata: (headers) => headers.set('content-type', 'application/json'),
      }
    : null;
const head = async (key) => (key in files ? { size: 1_500_000 } : null);
const ASSETS = { fetch: async () => new Response(null, { status: 404 }) };
const answers = {};
for (const path of paths) {
  const answer = await worker.fetch(new Request(`https://openheritage.uk${path}`), { ASSETS, BUILDS: { get, head } });
  answers[path] = {
    status: answer.status,
    link: answer.headers.get('link'),
    body: path.match(/json(\?|$)/) ? await answer.json() : await answer.text(),
  };
}
console.log(JSON.stringify(answers));

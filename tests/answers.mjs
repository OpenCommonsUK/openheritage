// Asks the site's Worker for some addresses, for test_schemas.py. It is given {files, paths} and prints what each one answers.
import { text } from 'node:stream/consumers';
import '../worker/version.mjs'; // writes a file that the Worker needs, so the Worker can only be imported after it

const { default: worker } = await import('../worker/index.js');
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
const answers = {};
for (const path of paths) {
  const answer = await worker.fetch(new Request(`https://openheritage.uk${path}`), { BUILDS: { get } });
  answers[path] = { status: answer.status, link: answer.headers.get('link'), body: await answer.json() };
}
console.log(JSON.stringify(answers));

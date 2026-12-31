// Copies the site's own scripts and styles to site/<version>/ on files.openheritage.uk before the version that uses them goes live,
// so that a page always finds its own ones, whichever version of the site answers it. Wrangler runs this before `deploy`. It does
// something only in Cloudflare's builds, which have a key that can write to the bucket. The Worker (files.js) only reads.
import { readFileSync, readdirSync } from 'node:fs';
import { pathToFileURL } from 'node:url';

const BUCKET = 'openheritage-builds';
const TYPES = { css: 'text/css; charset=utf-8', js: 'text/javascript; charset=utf-8' };
const DAYS = 7; // that a version is kept for after another replaces it
const LEAST = 3; // versions that are always kept, however old they are
const at = (path) => new URL(`../../${path}`, import.meta.url);

// The versions that nobody can still need. `sent` has when each version was sent, by its name.
export function finished(sent, now) {
  const newest = Object.entries(sent).sort(([, a], [, b]) => b - a);
  return newest.filter((_, i) => i >= LEAST && now - newest[i - 1][1] > DAYS * 86400e3).map(([version]) => version);
}

// Sends `files`, which are contents by name, unless they are the last ones that were sent. Then deletes versions that are finished.
export async function keep(bucket, version, files, now = Date.now()) {
  const sent = {},
    names = {};
  for (const { key, last_modified } of await bucket.list('site/')) {
    const its = key.split('/')[1];
    (names[its] ||= []).push(key);
    sent[its] = Math.max(sent[its] || 0, Date.parse(last_modified));
  }
  const keys = Object.keys(files).map((name) => `site/${version}/${name}`);
  const last = sent[version] === Math.max(...Object.values(sent));
  // An old version that comes back, as when a change is undone, is sent again so that it counts as new.
  if (!last || !keys.every((key) => names[version].includes(key))) {
    await Promise.all(Object.entries(files).map(([name, body]) => bucket.put(`site/${version}/${name}`, body)));
    sent[version] = now;
    console.log(`Sent version ${version} of the site's scripts and styles`);
  }
  const old = finished(sent, now);
  if (old.length) {
    await bucket.delete(old.flatMap((its) => names[its]));
    console.log(`Deleted old versions: ${old.join(', ')}`);
  }
}

// The few things we ask of R2, through Cloudflare's API.
function r2(account, token) {
  const ask = async (path, options = {}, tries = 3) => {
    const address = `https://api.cloudflare.com/client/v4/accounts/${account}/r2/buckets/${BUCKET}/objects${path}`;
    const headers = { authorization: `Bearer ${token}`, ...options.headers };
    let problem;
    try {
      const answer = await fetch(address, { ...options, headers, signal: AbortSignal.timeout(30000) });
      const text = await answer.text();
      if (answer.ok && JSON.parse(text).success) return JSON.parse(text);
      problem = `${answer.status} ${text.slice(0, 300)}`;
    } catch (error) {
      problem = error;
    }
    if (tries > 1) return ask(path, options, tries - 1);
    throw new Error(`R2 didn't accept ${options.method || 'GET'} ${path}: ${problem}`);
  };
  return {
    async list(prefix) {
      const all = [];
      for (let cursor = ''; ; ) {
        const { result, result_info: more } = await ask(`?${new URLSearchParams({ prefix, per_page: 1000, ...(cursor && { cursor }) })}`);
        all.push(...result);
        if (!more?.is_truncated) return all;
        cursor = more.cursor;
      }
    },
    put: (key, body) =>
      ask(`/${key}`, {
        method: 'PUT',
        body,
        headers: { 'content-type': TYPES[key.split('.').pop()], 'cache-control': 'public, max-age=31536000, immutable' },
      }),
    async delete(keys) {
      for (let i = 0; i < keys.length; i += 1000)
        await ask('', { method: 'DELETE', body: JSON.stringify(keys.slice(i, i + 1000)), headers: { 'content-type': 'application/json' } });
    },
  };
}

if (process.env.WORKERS_CI && import.meta.url === pathToFileURL(process.argv[1]).href) {
  const { VERSION } = await import(at('build/site-version.js'));
  const [, account] = readFileSync(at('wrangler.jsonc'), 'utf8').match(/"account_id": "(\w+)"/);
  const files = {};
  for (const folder of ['css', 'js', 'lib'])
    for (const name of readdirSync(at(`site/public/${folder}`)))
      if (name.split('.').pop() in TYPES) files[`${folder}/${name}`] = readFileSync(at(`site/public/${folder}/${name}`));
  try {
    await keep(r2(account, process.env.CLOUDFLARE_API_TOKEN), VERSION, files);
  } catch (error) {
    // The site can go live without its copy, because site/public/reload.js still covers for one that is missing.
    console.warn(`This version's scripts and styles were not kept. ${error.message}`);
  }
}

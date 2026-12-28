import test from 'node:test';
import assert from 'node:assert/strict';
import worker from './index.js';

// Node has no HTMLRewriter, so this one only lists what would be changed. `npm run dev` shows the real thing.
globalThis.HTMLRewriter = class {
  changes = [];
  on(selector, { element }) {
    const note = (...words) => this.changes.push([selector, ...words].join(' '));
    element({ setInnerContent: note, setAttribute: note, append: (html) => note(html), after: (html) => note(html) });
    return this;
  }
  transform = () => new Response(this.changes.join('\n'));
};

let bar = async () => new Response('<nav>the bar</nav>');
globalThis.fetch = () => bar();

const page = { name: 'A Place', description: 'Bricks & "mortar"' };
const all = { models: 'models/1', landscape: 'landscape/1', photos: 'photos/1' };
function ask(path, files = {}, options = {}) {
  const env = {
    FILES: 'https://files.openheritage.uk',
    ASSETS: { fetch: async (request) => new Response(`site ${new URL(request.url).pathname}`) },
    BUILDS: {
      get: async (key, { onlyIf } = {}) => {
        if (!(key in files)) return null;
        const body = JSON.stringify(files[key]);
        return {
          httpEtag: '"tag"',
          body: onlyIf?.get('if-none-match') === '"tag"' ? undefined : body,
          json: async () => files[key],
          writeHttpMetadata: (headers) => headers.set('cache-control', 'public, max-age=60'),
        };
      },
    },
  };
  return worker.fetch(new Request(`https://openheritage.uk${path}`, options), env);
}

test('the front page goes to the first place and keeps the query', async () => {
  const answer = await ask('/?ref=a');
  assert.equal(answer.status, 302);
  assert.equal(answer.headers.get('location'), '/places/clumber-park?ref=a');
});

test('a place shows the map once everything is published', async () => {
  const answer = await ask('/places/a-place', { 'places/a-place/latest.json': all, 'places/a-place/models/1/page.json': page });
  const text = await answer.text();
  assert.match(text, /^h1 A Place$/m);
  assert.match(text, /^html data-files https:\/\/files.openheritage.uk$/m);
  assert.match(text, /og:description" content="Bricks &#38; &#34;mortar&#34;"/);
  assert.match(text, /rel="canonical" href="https:\/\/openheritage.uk\/places\/a-place"/);
  assert.equal((await ask('/places/a-place', { 'places/a-place/latest.json': { models: 'models/1' } })).status, 404);
  assert.equal((await ask('/places/no-place')).status, 404);
});

test('a place still shows the map when the shared bar cannot be fetched', async () => {
  const files = { 'places/a-place/latest.json': all, 'places/a-place/models/1/page.json': page };
  assert.match(await (await ask('/places/a-place', files)).text(), /the bar/);
  for (bar of [async () => new Response('no', { status: 500 }), () => Promise.reject(new Error('no'))]) {
    const answer = await ask('/places/a-place', files);
    assert.equal(answer.status, 200);
    assert.match(await answer.text(), /^h1 A Place$/m);
  }
});

test('a slash at the end is dropped, because the page finds its files from its address', async () => {
  const answer = await ask('/places/a-place/', { 'places/a-place/latest.json': all });
  assert.equal(answer.status, 301);
  assert.equal(answer.headers.get('location'), '/places/a-place');
});

test('built files come from R2 with their own headers', async () => {
  const files = { 'places/a-place/latest.json': all };
  const answer = await ask('/places/a-place/latest.json', files);
  assert.deepEqual(await answer.json(), all);
  assert.equal(answer.headers.get('cache-control'), 'public, max-age=60');
  assert.equal((await ask('/places/a-place/latest.json', files, { headers: { 'if-none-match': '"tag"' } })).status, 304);
  assert.equal((await ask('/places/a-place/gone.json', files)).status, 404);
});

test('data files have addresses that stay the same', async () => {
  const files = {
    'places.geojson': 'every place',
    'organisations.json': 'every organisation',
    'places/a-place/latest.json': all,
    'places/a-place/models/1/place.json': 'the place',
    'places/a-place/models/1/buildings.geojson': 'buildings',
    'places/a-place/landscape/1/plants.geojson': 'plants',
  };
  for (const [path, body] of [
    ['/places.geojson', 'every place'],
    ['/organisations.json', 'every organisation'],
    ['/places/a-place.json', 'the place'],
    ['/places/a-place/buildings.geojson', 'buildings'],
    ['/places/a-place/plants.geojson', 'plants'],
  ]) {
    const answer = await ask(path, files);
    assert.equal(await answer.json(), body);
    assert.equal(answer.headers.get('cache-control'), 'public, max-age=3600');
    assert.equal(answer.headers.get('access-control-allow-origin'), '*');
  }
});

test('data that is not there says so in JSON', async () => {
  const files = { 'places/a-place/latest.json': all, 'places/a-place/models/1/page.json': page };
  for (const path of ['/places/no-place.json', '/places/a-place/page.json', '/places/a-place/toString.json', '/other.json']) {
    const answer = await ask(path, files);
    assert.equal(answer.status, 404);
    assert.deepEqual(await answer.json(), { error: 'Not found' });
  }
  assert.match((await ask('/other', files)).headers.get('content-type'), /html/);
});

test('only what is under places/ can be read', async () => {
  assert.equal((await ask('/published.json', { 'published.json': {} })).status, 404);
  assert.equal((await ask('/places/../published.json', { 'published.json': {} })).status, 404);
});

test('nothing can be sent', async () => {
  assert.equal((await ask('/places/a-place/latest.json', {}, { method: 'PUT', body: 'x' })).status, 405);
});

// Answers for openheritage.uk. Files in site/ are served without this, except for the front page.
const FIRST = 'clumber-park'; // the front page shows this place until there is a map of them all
const BAR = 'https://opencommons.uk/shared/bar'; // links to the other OpenCommons sites, which every one of them shows
const KINDS = ['models', 'landscape', 'photos']; // a place can be shown once all of these have been published
// Data files for other people, and the folder of a version that each one is in. docs/data.md describes them.
const DATA = {
  'buildings.geojson': 'models',
  'former-buildings.geojson': 'models',
  'guide.geojson': 'models',
  'plants.geojson': 'landscape',
  'credits.json': 'models',
  'buildings.glb': 'models',
  'former-buildings.glb': 'models',
};
const HOUR = 'public, max-age=3600';
const LISTS = new Set(['/places.geojson', '/organisations.json']);

export default {
  async fetch(request, env) {
    if (request.method !== 'GET' && request.method !== 'HEAD')
      return new Response('Method not allowed', { status: 405, headers: { allow: 'GET, HEAD' } });
    const url = new URL(request.url);
    if (url.pathname === '/') return moved(url, `/places/${FIRST}`, 302);
    if (LISTS.has(url.pathname)) return stored(request, env, url.pathname.slice(1), HOUR);
    const [, slug, rest] = url.pathname.match(/^\/places\/([a-z0-9-]+)(\.json|\/.*)?$/) || [];
    if (!slug) return missing(url);
    // The map gets these from files.openheritage.uk instead. This is for `npm run dev`, which has a bucket of its own.
    if (KINDS.some((kind) => rest?.startsWith(`/${kind}/`)) || rest === '/latest.json')
      return stored(request, env, url.pathname.slice(1));
    const latest = await read(env, `places/${slug}/latest.json`);
    if (!latest || !KINDS.every((kind) => latest[kind])) return missing(url);
    if (!rest) return place(request, env, slug, latest);
    if (rest === '/') return moved(url, `/places/${slug}`, 301);
    if (rest === '.json') return stored(request, env, `places/${slug}/${latest.models}/place.json`, HOUR);
    const name = rest.slice(1);
    if (!Object.hasOwn(DATA, name)) return missing(url);
    return stored(request, env, `places/${slug}/${latest[DATA[name]]}/${name}`, HOUR);
  },
};

async function read(env, key) {
  return (await env.BUILDS.get(key))?.json();
}

// The map's page, with the place's name and description already in it for search engines and link previews.
async function place(request, env, slug, latest) {
  const { name, description } = await read(env, `places/${slug}/${latest.models}/page.json`);
  const url = `https://openheritage.uk/places/${slug}`;
  const meta = (attribute, key, content) => `<meta ${attribute}="${key}" content="${escaped(content)}" />`;
  const [page, links] = await Promise.all([env.ASSETS.fetch(new Request(new URL('/', request.url))), bar()]);
  const answer = new HTMLRewriter()
    .on('html', { element: (e) => void (env.FILES && e.setAttribute('data-files', env.FILES)) })
    .on('title', { element: (e) => void e.setInnerContent(`${name} in 3D · OpenHeritage`) })
    .on('meta[name="description"]', { element: (e) => void e.setAttribute('content', description) })
    .on('h1', { element: (e) => void e.setInnerContent(name) })
    .on('#lead', { element: (e) => void e.setInnerContent(description) })
    .on('.skip-link', { element: (e) => void e.after(links, { html: true }) })
    .on('head', {
      element: (e) =>
        void e.append(
          `<link rel="canonical" href="${url}" />` +
            `<link rel="alternate" type="application/json" href="${url}.json" />` +
            meta('property', 'og:title', `${name} in 3D`) +
            meta('property', 'og:description', description) +
            meta('property', 'og:url', url),
          { html: true },
        ),
    })
    .transform(page);
  const headers = new Headers({ 'content-type': 'text/html; charset=utf-8', 'cache-control': 'public, max-age=60' });
  if (env.FILES) headers.set('link', `<${env.FILES}>; rel=preconnect; crossorigin`);
  return new Response(answer.body, { headers });
}

// The page works without the bar, so nothing waits long for it.
async function bar() {
  try {
    const answer = await fetch(BAR, { signal: AbortSignal.timeout(3000), cf: { cacheTtlByStatus: { '200-299': 3600 } } });
    return answer.ok ? await answer.text() : '';
  } catch {
    return '';
  }
}

const escaped = (text) => text.replace(/[&<>"]/g, (c) => `&#${c.charCodeAt(0)};`);

// A file that the pipeline published. It was stored with its own type, encoding and cache-control. The addresses that
// people are given lead to a different version after each change, so those are kept for less time.
async function stored(request, env, key, cache) {
  const object = await env.BUILDS.get(key, { onlyIf: request.headers });
  if (!object) return missing(new URL(request.url));
  const headers = new Headers({ etag: object.httpEtag });
  object.writeHttpMetadata(headers);
  headers.set('access-control-allow-origin', '*');
  if (cache) headers.set('cache-control', cache);
  if (!object.body) return new Response(null, { status: 304, headers });
  return new Response(object.body, { headers, encodeBody: headers.has('content-encoding') ? 'manual' : 'automatic' });
}

function moved(url, path, status) {
  return new Response(null, { status, headers: { location: path + url.search, 'cache-control': 'public, max-age=300' } });
}

function missing(url) {
  if (/\.(geo)?json$/.test(url.pathname))
    return Response.json({ error: 'Not found' }, { status: 404, headers: { 'access-control-allow-origin': '*' } });
  return new Response(
    `<!doctype html>
<html lang="en-GB">
<meta charset="utf-8" />
<title>Page not found · OpenHeritage</title>
<meta name="viewport" content="width=device-width,initial-scale=1" />
<link rel="stylesheet" href="/css/style.css" />
<script async data-domain="openheritage.uk" data-status="404" src="https://fiveb.ar/js/tally.js"></script>
<main style="padding: 24px">
  <h1>Page not found</h1>
  <p>There is nothing at this address. <a href="/">Go to the map</a></p>
</main>
</html>
`,
    { status: 404, headers: { 'content-type': 'text/html; charset=utf-8' } },
  );
}

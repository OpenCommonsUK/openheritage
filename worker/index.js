import { escaped, sources } from './sources.js';

// Answers for openheritage.uk. Files in site/ are served without this, except for the front page.
const FIRST = 'clumber-park'; // the front page shows this place until there is a map of them all
const BAR = 'https://opencommons.uk/shared/bar'; // links to the other OpenCommons sites, which every one of them shows
const KINDS = ['model', 'landscape', 'photo']; // a place can be shown once all of these have been published
// Data files for other people, and the folder that each one is in. docs/data.md describes them.
const DATA = {
  'buildings.geojson': 'model',
  'former-buildings.geojson': 'model',
  'guide.geojson': 'model',
  'plants.geojson': 'landscape',
  'credits.json': 'model',
  'buildings.glb': 'model',
  'former-buildings.glb': 'model',
};
const OSM = /^[nwr]\d+$/; // anything else on the map can be opened by its OpenStreetMap id
const HOUR = 'public, max-age=3600';
const LISTS = new Set(['/places.geojson', '/organisations.json']);

export default {
  async fetch(request, env) {
    if (request.method !== 'GET' && request.method !== 'HEAD')
      return new Response('Method not allowed', { status: 405, headers: { allow: 'GET, HEAD' } });
    const url = new URL(request.url);
    if (url.pathname === '/') return moved(url, `/place/${FIRST}`, 302);
    if (LISTS.has(url.pathname)) return stored(request, env, url.pathname.slice(1), HOUR);
    const [, slug, rest] = url.pathname.match(/^\/place\/([a-z0-9-]+)(\.json|\/.*)?$/) || [];
    if (!slug) return missing(url);
    const latest = await current(env, slug);
    if (!latest) {
      const now = (await read(env, 'renamed.json'))?.[slug];
      const there = now && (await current(env, now));
      return there ? moved(url, `/place/${now}${rest || ''}`, 301) : missing(url);
    }
    if (rest?.endsWith('/')) return moved(url, url.pathname.replace(/\/+$/, ''), 301);
    const photo = rest?.match(/^\/photo\/([A-Za-z0-9-]+\.webp)$/)?.[1];
    if (photo) return stored(request, env, `${latest.photo}/${photo}`, HOUR);
    // The map gets its own files from files.openheritage.uk. `npm run dev` has a bucket of its own, so they come from here.
    if (!env.FILES && /^\/(model|landscape|photo)\/./.test(rest)) return stored(request, env, url.pathname.slice(1));
    if (!rest) return page(request, env, slug, latest);
    if (rest === '.json') return stored(request, env, `${latest.model}/place.json`, HOUR);
    const name = rest.slice(1);
    if (/^(walk\/)?[a-z0-9-]+$/.test(name)) return page(request, env, slug, latest, name);
    if (Object.hasOwn(DATA, name)) return stored(request, env, `${latest[DATA[name]]}/${name}`, HOUR);
    // Every page has its data at the same address with .json after it.
    if (name === 'sources.json') return stored(request, env, `${latest.model}/credits.json`, HOUR);
    if (/^walk\/[a-z0-9-]+\.json$/.test(name)) return stored(request, env, `${latest.landscape}/${name}`, HOUR);
    if (/^[a-z0-9-]+\.json$/.test(name)) return stored(request, env, `${latest.model}/thing/${name}`, HOUR);
    return missing(url);
  },
};

// The folders that hold a place's files, and the version of each, or nothing if some haven't been sent.
async function current(env, slug) {
  const latest = await read(env, `place/${slug}/latest.json`);
  if (!KINDS.every((kind) => latest?.[kind])) return null;
  const folders = KINDS.map((kind) => [kind, `place/${slug}/${latest[kind]}`]);
  return { ...Object.fromEntries(folders), versions: latest.versions };
}

async function read(env, key) {
  return (await env.BUILDS.get(key))?.json();
}

// The map's page, with the name and description of the place, or of one thing or walk in it, already there for search engines and
// link previews. The map opens whatever is in the address.
async function page(request, env, slug, latest, id) {
  const built = (name) => read(env, `${latest.model}/${name}`);
  // A place that was published before there was a pages.json only has its own page.
  const {
    place,
    things,
    walks,
    sources: about,
  } = (await built('pages.json')) || { place: await built('page.json'), things: {}, walks: {} };
  const [of, key] = id?.startsWith('walk/') ? [walks, id.slice(5)] : [things, id];
  const thing = id === 'sources' ? about : key && Object.hasOwn(of, key) ? of[key] : null;
  if (id && !thing && !OSM.test(id)) return missing(new URL(request.url));
  const { name, description, schema_org } = thing || place;
  const home = `https://openheritage.uk/place/${slug}`,
    url = thing ? `${home}/${id}` : home, // what is only known by its OpenStreetMap id counts as part of the place
    title = thing ? `${name}, ${place.name}` : name;
  const meta = (attribute, key, content) => `<meta ${attribute}="${key}" content="${escaped(content)}" />`;
  const head =
    `<link rel="canonical" href="${url}" />` +
    `<link rel="alternate" type="application/json" href="${new URL(url).pathname}.json" title="JSON">` +
    meta('property', 'og:title', title) +
    meta('property', 'og:description', description) +
    meta('property', 'og:url', url) +
    (schema_org ? `<script type="application/ld+json">${inScript(schema_org)}</script>` : '');
  const headers = new Headers({ 'content-type': 'text/html; charset=utf-8', 'cache-control': 'public, max-age=60' });
  if (id === 'sources') {
    const [page, links] = await Promise.all([built('page.json'), bar()]);
    const words = `<title>${escaped(title)} - OpenHeritage</title>${meta('name', 'description', description)}`;
    const version = latest.versions?.photo;
    // The same address that the map uses, so that a browser only gets it once.
    const small = `${env.FILES || ''}/${latest.photo}/thumbs.json${version ? `?v=${version}` : ''}`;
    return new Response(sources({ name: place.name, home: `/place/${slug}`, head: words + head, bar: links, page, small }), {
      headers,
    });
  }
  const others = Object.entries(place.other_names || {}).flatMap(([lang, names]) => names.map((name) => [lang, name]));
  const [map, links] = await Promise.all([env.ASSETS.fetch(new Request(new URL('/', request.url))), bar()]);
  const told = Object.fromEntries(Object.entries(latest).map(([k, v]) => [k, k === 'versions' ? v : `/${v}`]));
  const answer = new HTMLRewriter()
    .on('html', { element: (e) => void (env.FILES && e.setAttribute('data-files', env.FILES)) })
    .on('html', { element: (e) => void e.setAttribute('data-latest', JSON.stringify(told)) })
    .on('title', { element: (e) => void e.setInnerContent(`${title} - OpenHeritage`) })
    .on('meta[name="description"]', { element: (e) => void e.setAttribute('content', description) })
    .on('#name', { element: (e) => void e.setInnerContent(place.name) })
    .on('#lead', { element: (e) => void e.setInnerContent(place.description) })
    .on('.skip-link', { element: (e) => void e.after(links, { html: true }) })
    .on('head', { element: (e) => void e.append(head, { html: true }) });
  if (others.length) {
    const lines = others.map(([lang, name]) => `<span lang="${escaped(lang)}">${escaped(name)}</span>`).join('');
    answer.on('#names', { element: (e) => void e.removeAttribute('hidden').setInnerContent(lines, { html: true }) });
  }
  if (thing) {
    const words = `<div class="in"><h1>${escaped(name)}</h1><p>${escaped(description)}</p></div>`;
    answer
      .on('#home', { element: (e) => void e.setAttribute('hidden', '') })
      .on('#detail', { element: (e) => void e.removeAttribute('hidden').setInnerContent(words, { html: true }) });
  }
  if (env.FILES) headers.set('link', `<${env.FILES}>; rel=preconnect; crossorigin`);
  return new Response(answer.transform(map).body, { headers });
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

// Nothing in the data can end the script early.
const inScript = (value) => JSON.stringify(value).replaceAll('<', '\\u003c');

// A file that the pipeline published. It was stored with its own type, encoding and cache-control.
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
<title>Page not found - OpenHeritage</title>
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

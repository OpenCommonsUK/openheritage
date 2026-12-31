// What every page of words on the site shares. The 3D map of a place has a page of its own, site/public/index.html.
import { versioned } from './files.js';

export const SITE = 'https://openheritage.uk';
export const REPOSITORY = 'https://github.com/OpenCommonsUK/openheritage';
// The JSON Schema that a kind of data follows. They are in schemas/, and the pipeline publishes them.
export const schema = (name) => `${SITE}/schema/${name}.json`;
export const escaped = (text) => String(text).replace(/[&<>"]/g, (c) => `&#${c.charCodeAt(0)};`);
export const link = (url, name) => `<a href="${escaped(url)}">${escaped(name)}</a>`;
// For the pages that say how the data can be used, because the code has a licence of its own.
export const OPEN_CODE = `The code of this site is open too, under the ${link(`${REPOSITORY}/blob/main/LICENSE`, 'MIT Licence')}.`;
// To something in the repository, with GitHub's mark beside it.
export const githubLink = (words, url = REPOSITORY) =>
  `<a class="github" href="${escaped(url)}"><svg viewBox="0 0 16 16" width="20" height="20" fill="currentColor" aria-hidden="true"><path d="M8 0C3.58 0 0 3.58 0 8c0 3.54 2.29 6.53 5.47 7.59.4.07.55-.17.55-.38 0-.19-.01-.82-.01-1.49-2.01.37-2.53-.49-2.69-.94-.09-.23-.48-.94-.82-1.13-.28-.15-.68-.52-.01-.53.63-.01 1.08.58 1.23.82.72 1.21 1.87.87 2.33.66.07-.52.28-.87.51-1.07-1.78-.2-3.64-.89-3.64-3.95 0-.87.31-1.59.82-2.15-.08-.2-.36-1.02.08-2.12 0 0 .67-.21 2.2.82.64-.18 1.32-.27 2-.27s1.36.09 2 .27c1.53-1.04 2.2-.82 2.2-.82.44 1.1.16 1.92.08 2.12.51.56.82 1.27.82 2.15 0 3.07-1.87 3.75-3.65 3.95.29.25.54.73.54 1.48 0 1.07-.01 1.93-.01 2.2 0 .21.15.46.55.38A8.01 8.01 0 0 0 16 8c0-4.42-3.58-8-8-8" /></svg><span>${escaped(words)}</span></a>`;
// Our copy of a photo of a place. files.openheritage.uk has it at the same address.
export const photoOf = (place, id) => `/place/${place}/photo/${id}.webp`;
// The same for a video. The name is its id, with .webm after it for the video and .webp for the picture that shows before it plays.
// It has a still too, for each number up to its `stills`.
export const FILES = 'https://files.openheritage.uk';
export const videoOf = (place, name) => `/place/${place}/video/${name}`;
export const stillOf = (id, number) => `${id}-${String(number).padStart(2, '0')}.webp`;
// To the data of a page, at the end of it.
export const jsonLink = (href) => `<ul class="data-links"><li><a class="format-json" href="${href}">JSON</a></li></ul>`;
export const inScript = (value) => JSON.stringify(value).replaceAll('<', '\\u003c'); // nothing in the data can end the script early
export const FAVICON = '<link rel="icon" type="image/svg+xml" href="/favicon.svg" />';

// What shows where a link to the page is shared. They are 1200 by 630 pixels, and JPEG because not every app shows WebP.
export const picture = (url = `${SITE}/img/share/openheritage.jpg`, alt = '3D model of Clumber Park and its chapel') =>
  `<meta property="og:image" content="${escaped(url)}" /><meta property="og:image:width" content="1200" />` +
  `<meta property="og:image:height" content="630" /><meta property="og:image:alt" content="${escaped(alt)}" />` +
  '<meta name="twitter:card" content="summary_large_image" />';

// The first of these pages that has a picture of its own, or else the site's. A page is a place, or a thing in one, by the end of its
// address, and its name goes with it. pipeline/share.py makes the pictures.
export function shared(all, files, ...pages) {
  const [page, name] = pages.find(([page]) => all?.shared[page]) || [];
  if (!page) return picture();
  const { version, credit } = all.shared[page];
  const [slug, thing] = page.split('/');
  const path = `/place/${slug}/share${thing ? `/${thing}` : ''}.jpg`;
  return picture(`${files || SITE}${path}?v=${version}`, credit ? `${name}. ${credit}` : `3D model of ${name}`);
}

// Where a page is, and where its data is, if it has any. `shown` is its picture.
export const about = (path, title, description, data, shown = picture()) =>
  `<link rel="canonical" href="${SITE}${path}" />
${data ? `<link rel="alternate" type="application/json" href="${data}" title="JSON" />\n` : ''}<meta property="og:title" content="${escaped(title)}" />
<meta property="og:description" content="${escaped(description)}" />
<meta property="og:url" content="${SITE}${path}" />
${shown}`;

// Where in the world a place is. `geo` is from its schema.org facts.
// The two tags say the same thing, but one has a semicolon and the other a comma.
export const position = ({ latitude, longitude }) =>
  `<meta name="geo.position" content="${latitude}; ${longitude}" /><meta name="ICBM" content="${latitude}, ${longitude}" />`;

// Words to be copied, with a button for it that site/public/js/data.js brings to life. `copy` can be 'wrap', for words and not code.
export const block = (text, copy) =>
  `<div class="code${copy === 'wrap' ? ' wrap' : ''}">${copy ? '<button type="button" class="copy" hidden>Copy</button>' : ''}<pre tabindex="0"><code>${escaped(text)}</code></pre></div>`;

export const breadcrumb = (trail) =>
  `<nav class="breadcrumb" aria-label="Breadcrumb">
    <ol>
      ${[['/', 'OpenHeritage'], ...trail].map(([url, name]) => `<li>${link(url, name)}</li>`).join('\n      ')}
    </ol>
  </nav>`;

// Gets the next page ready when a link to it is pointed at. Not the 3D maps, which are too big to load on a guess.
const everything = { href_matches: '/*' },
  files = { href_matches: ['/*.json', '/*.json\\?*', '/*.geojson', '/*.csv', '/*.glb'] },
  maps = { href_matches: ['/places', '/places\\?*'] },
  marked = { selector_matches: '[target=_blank], [data-no-prefetch]' };
const rule = { where: { and: [everything, { not: files }, { not: maps }, { not: marked }] } };
const AHEAD = inScript({
  prefetch: [{ ...rule, eagerness: 'moderate' }],
  prerender: [{ ...rule, eagerness: 'conservative' }],
});

export const searchBox = (label, value = '') =>
  `<form action="/search" class="search" role="search">
    <input type="search" name="q" value="${escaped(value)}" placeholder="${label}" aria-label="${label}" autocomplete="off" />
    <button type="submit">Search</button>
  </form>`;

// `head` goes in the head and `bar` links the OpenCommons sites. A page with a big search box of its own leaves out the one at
// the top. `results` is how many places a search found, and `status` the page's own if it isn't 200, which fivebar counts.
export const layout = ({ title, description, head = '', bar, main, home, ownSearch = home, results, status }) => {
  const mark = 'Open<span>Heritage</span>';
  const BETA = '<small>Beta</small>';
  return `<!doctype html>
<html lang="en-GB">
<head>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width,initial-scale=1" />
<meta name="text-scale" content="scale" />
<script src="/reload.js"></script>
<title>${escaped(title)}</title>
<meta name="description" content="${escaped(description)}" />
${FAVICON}
<link rel="preload" href="https://opencommons.uk/shared/fonts/InterVariable.woff2?v=2" as="font" type="font/woff2" crossorigin />
<link rel="stylesheet" href="https://opencommons.uk/shared/opencommons.css" />
<link rel="stylesheet" href="${versioned('/css/page.css')}" />
<script async data-domain="openheritage.uk"${results == null ? '' : ` data-search-results="${results}"`}${status ? ` data-status="${status}"` : ''} src="https://fiveb.ar/js/tally.js"></script>
${head}
<script type="speculationrules">${AHEAD}</script>
</head>
<body>
<a class="skip-link" href="#main-content">Skip to content</a>
${bar}
<header>
  <div class="header-inner">
    ${home ? `<h1 class="site-title">${mark} ${BETA}</h1>` : `<p class="site-title"><a href="/">${mark}</a> ${BETA}</p>`}
    ${ownSearch ? '' : searchBox('Search places')}
  </div>
</header>
<main id="main-content" tabindex="-1">
${main}
</main>
<footer>
  <div class="footer-inner">
    <nav class="footer-nav" aria-label="Footer">
      <a href="/">Home</a>
      <a href="/places">Map</a>
      <a href="/data">Data</a>
      <a href="/contribute">Contribute</a>
      <a href="/sources">Sources</a>
      <a href="${REPOSITORY}">GitHub</a>
      <a href="https://opencommons.uk/privacy">Privacy</a>
    </nav>
  </div>
</footer>
</body>
</html>
`;
};

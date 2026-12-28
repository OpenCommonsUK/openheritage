// The page that says where everything about a place came from, at /place/<slug>/sources.
import { licence, SOFTWARE } from '../site/js/credits.js';

export const escaped = (text) => String(text).replace(/[&<>"]/g, (c) => `&#${c.charCodeAt(0)};`);
const link = (url, name) => `<a href="${escaped(url)}">${escaped(name)}</a>`;
const terms = (id) => licence(id, (url, name) => ({ url, name })).map((t) => (t.url ? link(t.url, t.name) : escaped(t)));
const table = (kind, columns, rows) =>
  `<div class="table-wrap"><table class="${kind}"><thead><tr>${columns.map((c) => `<th scope="col">${c}</th>`).join('')}</tr></thead>` +
  `<tbody>\n${rows.map((cells) => `<tr>${cells.map((c) => `<td>${c}</td>`).join('')}</tr>`).join('\n')}\n</tbody></table></div>`;

const source = (s) =>
  `<li><b>${escaped(s.used_for)}</b><span>${link(s.path, s.title)}</span><span>${escaped(s.publisher)}. ${terms(s.license)}.</span>` +
  (s.credit ? `<span>${escaped(s.credit)}</span>` : '') +
  '</li>';

// The title beside a picture says what it is, so the picture is left out for people who can't see it.
const photo = (small, id, p) => [
  `<img src="${small}/${id}.webp" alt="" width="200" height="150" loading="lazy" decoding="async" />`,
  link(p.url, p.title),
  escaped(p.by),
  terms(p.license),
];

// `head` is put in the head, `bar` links the OpenCommons sites, `home` is the place's own address, and `small` is where the
// small copies of its photos are.
export const sources = ({ name, home, head, bar, page, small }) => `<!doctype html>
<html lang="en-GB">
<head>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width,initial-scale=1" />
<link rel="icon" type="image/svg+xml" href="/favicon.svg" />
<link rel="stylesheet" href="https://opencommons.uk/shared/opencommons.css" />
<link rel="stylesheet" href="/css/page.css" />
<script async data-domain="openheritage.uk" src="https://fiveb.ar/js/tally.js"></script>
${head}
</head>
<body>
<a class="skip-link" href="#main-content">Skip to content</a>
${bar}
<header>
  <div class="header-inner">
    <p class="site-title"><a href="/">Open<span>Heritage</span></a></p>
  </div>
</header>
<main id="main-content" tabindex="-1">
  <nav class="breadcrumb" aria-label="Breadcrumb">
    <ol>
      <li><a href="/">OpenHeritage</a></li>
      <li><a href="${home}">${escaped(name)}</a></li>
    </ol>
  </nav>
  <h1>Sources, credits and licence</h1>
  <p>The model, ground picture and data are released under the ${terms('ODbL-1.0')}. If you use them, credit OpenStreetMap contributors and the sources below. No copyrighted map or photo was traced.</p>
  <p>The logos of the organisations that look after places belong to them and are not part of the ODbL data. Showing one does not mean that the organisation supports this site.</p>
  <h2>Sources</h2>
  <ul class="sources">
  ${page.sources.map(source).join('\n  ')}
  </ul>
  <h2>Photos</h2>
  <p>Each photo keeps its own licence and is not part of the ODbL data. They are shown smaller than the originals.</p>
  ${table(
    'photos',
    ['Photo', 'Title', 'By', 'Licence'],
    Object.entries(page.photos)
      .filter(([, p]) => p.width)
      .map(([id, p]) => photo(small, id, p)),
  )}
  <h2>Software</h2>
  ${table(
    'software',
    ['Name', 'Used for', 'Licence'],
    SOFTWARE.map(([title, url, use, words]) => [link(url, title), escaped(use), escaped(words)]),
  )}
</main>
<footer>
  <div class="footer-inner">
    <p><a href="https://opencommons.uk/privacy">Privacy</a></p>
    <p>👋 <a href="https://jasoncartwright.com/">Jason Cartwright</a>. Cookieless analytics by <a href="https://fiveb.ar/?ref=openheritage.uk">fivebar</a></p>
  </div>
</footer>
</body>
</html>
`;

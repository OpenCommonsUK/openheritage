// The page that says where everything about a place came from, at /place/<slug>/sources.
import { licence, SOFTWARE } from '../site/js/credits.js';

export const escaped = (text) => String(text).replace(/[&<>"]/g, (c) => `&#${c.charCodeAt(0)};`);
const link = (url, name) => `<a href="${escaped(url)}">${escaped(name)}</a>`;
const terms = (id) => licence(id, (url, name) => ({ url, name })).map((t) => (t.url ? link(t.url, t.name) : escaped(t)));
const list = (items) => `<ul class="photos">${items.map((item) => `<li>${item}</li>`).join('')}</ul>`;

const source = (s) =>
  `<li><b>${escaped(s.used_for)}</b><span>${link(s.path, s.title)}</span><span>${escaped(s.publisher)}. ${terms(s.license)}.</span>` +
  (s.credit ? `<span>${escaped(s.credit)}</span>` : '') +
  '</li>';

const photo = (p) =>
  `${link(p.url, p.title)}, ${p.by === 'Unknown' ? 'photographer unknown' : escaped(p.by)}, ${terms(p.license)}`;

// `head` is put in the head, `bar` links the OpenCommons sites, and `home` is the place's own address.
export const sources = ({ name, home, head, bar, page }) => `<!doctype html>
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
  <h2>Sources</h2>
  <ul class="sources">
  ${page.sources.map(source).join('\n  ')}
  </ul>
  <h2>Photos</h2>
  <p>Each photo keeps its own licence and is not part of the ODbL data. They are shown smaller than the originals.</p>
  ${list(
    Object.values(page.photos)
      .filter((p) => p.width)
      .map(photo),
  )}
  <h2>Software</h2>
  ${list(SOFTWARE.map(([title, url, words]) => `${link(url, title)}, ${escaped(words)}`))}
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

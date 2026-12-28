// The page that says where everything about a place came from, at /place/<slug>/sources.
import { licence, SOFTWARE } from '../site/js/credits.js';

export const escaped = (text) => String(text).replace(/[&<>"]/g, (c) => `&#${c.charCodeAt(0)};`);
const link = (url, name) => `<a href="${escaped(url)}">${escaped(name)}</a>`;
const terms = (id) => licence(id, (url, name) => ({ url, name })).map((t) => (t.url ? link(t.url, t.name) : escaped(t)));
const list = (items) => `<ul class="plist">${items.map((item) => `<li>${item}</li>`).join('')}</ul>`;

const source = (s) =>
  `<div class="src"><b>${escaped(s.used_for)}</b>${link(s.path, s.title)}<span>${escaped(s.publisher)}. ${terms(s.license)}.</span>` +
  (s.credit ? `<span>${escaped(s.credit)}</span>` : '') +
  '</div>';

const photo = (p) =>
  `${link(p.url, p.title)}, ${p.by === 'Unknown' ? 'photographer unknown' : escaped(p.by)}, ${terms(p.license)}`;

// Going back in the browser's history returns to the same view of the map. Without any, the link does its best.
const BACK = `<script>
  const back = document.querySelector('.back'), from = document.referrer;
  if (from === back.href || (from.startsWith(back.href + '/') && from !== location.href)) {
    back.href = from;
    back.onclick = (e) => {
      if (history.length < 2 || e.metaKey || e.ctrlKey || e.shiftKey || e.altKey) return;
      e.preventDefault();
      history.back();
    };
  }
</script>`;

// `head` is put in the head, `bar` links the OpenCommons sites, and `home` is the place's own address.
export const sources = ({ name, home, head, bar, page }) => `<!doctype html>
<html lang="en-GB">
<head>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width,initial-scale=1" />
<link rel="icon" type="image/svg+xml" href="/favicon.svg" />
<link rel="stylesheet" href="https://opencommons.uk/shared/opencommons.css" />
<link rel="stylesheet" href="/css/style.css" />
<script async data-domain="openheritage.uk" src="https://fiveb.ar/js/tally.js"></script>
${head}
</head>
<body class="page">
<a class="skip-link" href="#main-content">Skip to content</a>
${bar}
<header>
  <p class="site-title"><a href="/">Open<span>Heritage</span></a></p>
  <h1>Sources, credits and licence</h1>
  <p class="lead">${escaped(name)}</p>
</header>
<a class="back" href="${home}">Back to the map</a>
<main id="main-content" tabindex="-1">
  <p>The model, ground picture and data are released under the ${terms('ODbL-1.0')}. If you use them, credit OpenStreetMap contributors and the sources below. No copyrighted map or photo was traced.</p>
  <h2>Sources</h2>
  ${page.sources.map(source).join('\n  ')}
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
  <p><a href="https://opencommons.uk/privacy">Privacy</a></p>
  <p>👋 <a href="https://jasoncartwright.com/">Jason Cartwright</a></p>
  <p>Cookieless analytics by <a href="https://fiveb.ar/?ref=openheritage.uk">fivebar</a></p>
</footer>
${BACK}
</body>
</html>
`;

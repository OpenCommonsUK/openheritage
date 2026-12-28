// The page that says where everything about a place came from, at /place/<slug>/sources.
import { licence, SOFTWARE } from '../site/js/credits.js';
import { breadcrumb, escaped, layout, link } from './layout.js';

const terms = (id) => licence(id, (url, name) => ({ url, name })).map((t) => (t.url ? link(t.url, t.name) : escaped(t)));
const table = (kind, columns, rows) =>
  `<div class="table-wrap"><table class="${kind}"><thead><tr>${columns.map((c) => `<th scope="col">${c}</th>`).join('')}</tr></thead>` +
  `<tbody>\n${rows.map((cells) => `<tr>${cells.map((c) => `<td>${c}</td>`).join('')}</tr>`).join('\n')}\n</tbody></table></div>`;

const source = (s) =>
  `<li><b>${escaped(s.used_for)}</b><span>${link(s.path, s.title)}</span><span>${escaped(s.publisher)}. ${terms(s.license)}.</span>` +
  (s.credit ? `<span>${escaped(s.credit)}</span>` : '') +
  '</li>';

// site/js/sources.js puts the picture in the first cell.
const photo = (id, p) => [`<span data-photo="${id}"></span>`, link(p.url, p.title), escaped(p.by), terms(p.license)];

// `head` is put in the head, `bar` links the OpenCommons sites, `home` is the place's own address, and `small` is the
// file that holds the small copies of its photos.
export const sources = ({ name, home, title, description, head, bar, page, small }) =>
  layout({
    title,
    description,
    head: '<script type="module" src="/js/sources.js"></script>\n' + head,
    bar,
    main: main({ name, home, page, small }),
  });

const main = ({ name, home, page, small }) => `
  ${breadcrumb([[home, name]])}
  <h1>Sources, credits and licence</h1>
  <p>The model, ground picture and data are released under the ${terms('ODbL-1.0')}. If you use them, credit OpenStreetMap contributors and the sources below. No copyrighted map or photo was traced.</p>
  <p>The icons beside links to official websites are the logos of those organisations. They belong to them and are not part of the ODbL data.</p>
  <h2>Sources</h2>
  <ul class="sources">
  ${page.sources.map(source).join('\n  ')}
  </ul>
  <h2>Photos</h2>
  <p>Each photo keeps its own licence and is not part of the ODbL data.</p>
  <div id="photos" data-from="${small}">
  ${table(
    'photos',
    ['Photo', 'Title', 'By', 'Licence'],
    Object.entries(page.photos)
      .filter(([, p]) => p.width)
      .map(([id, p]) => photo(id, p)),
  )}
  </div>
  <h2>Software</h2>
  ${table(
    'software',
    ['Name', 'Used for', 'Licence'],
    SOFTWARE.map(([title, url, use, words]) => [link(url, title), escaped(use), escaped(words)]),
  )}`;

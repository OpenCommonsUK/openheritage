// The pages that say where things came from: /place/<slug>/sources for a place, and /sources for the list of them all.
import list from '../../data/datapackage.json' with { type: 'json' };
import shared from '../../data/sources.json' with { type: 'json' };
import { licence, SOFTWARE } from '../public/js/credits.js';
import { versioned } from './files.js';
import { OPEN_CODE, REPOSITORY, SITE, about, breadcrumb, escaped, githubLink, layout, link, schema } from './layout.js';

const terms = (id) => licence(id, (url, name) => ({ url, name })).map((t) => (t.url ? link(t.url, t.name) : escaped(t)));
const table = (kind, columns, rows) =>
  `<div class="table-wrap"><table class="${kind}"><thead><tr>${columns.map((c) => `<th scope="col">${c}</th>`).join('')}</tr></thead>` +
  `<tbody>\n${rows.map((cells) => `<tr>${cells.map((c) => `<td>${c}</td>`).join('')}</tr>`).join('\n')}\n</tbody></table></div>`;

// A few sources have no address of their own, only the one of their licence.
const source = (s) => {
  const [licensed] = licence(s.license, (url) => url);
  const title = s.path && s.path !== licensed ? link(s.path, s.title) : escaped(s.title);
  const by = s.publisher ? `${escaped(s.publisher)}. ` : '';
  const credit = s.credit ? `<span>${escaped(s.credit)}</span>` : '';
  return `<li><b>${escaped(s.used_for)}</b><span>${title}</span><span>${by}${terms(s.license)}.</span>${credit}</li>`;
};
// The map's picture of the whole country, which isn't in the list's own sources.
const COUNTRY = { ...shared.sources.find((s) => s.name === 'esa-worldcover'), used_for: 'Picture of the whole country' };
const software = () =>
  table(
    'software',
    ['Name', 'Used for', 'Licence'],
    SOFTWARE.map(([title, url, use, words]) => [link(url, title), escaped(use), escaped(words)]),
  );

const inWords = (year, month) =>
  new Date(Date.UTC(year, month - 1)).toLocaleDateString('en-GB', { month: 'long', year: 'numeric', timeZone: 'UTC' });

// The sources of data/places.geojson, with what data/sources.json says about the ones that many places use. This does the same
// as full_source in pipeline/place.py.
const LISTED = list.sources.map((one) => {
  const whole = { ...shared.sources.find((s) => s.name === one.name), ...one };
  const [year, month] = one.accessed.split('-');
  return whole.credit
    ? { ...whole, credit: whole.credit.replaceAll('{year}', year).replaceAll('{month}', inWords(year, month)) }
    : whole;
});

// The month that the list's sources were last read in, in words.
const [year, month] = list.sources
  .map((s) => s.accessed)
  .sort()
  .at(-1)
  .split('-');
export const LAST_READ = inWords(year, month);

export const listSourcesData = ({ terms }) => ({
  $schema: schema('sources'),
  url: `${SITE}/sources`,
  json_url: `${SITE}/sources.json`,
  ...terms,
  sources: LISTED,
});

export function listSources(bar) {
  const title = 'Sources, credits and licence';
  const description = 'Where the list of heritage places came from, who to credit and how you can use it.';
  const main = `<h1>${title}</h1>
  <p>The list of places is released under the ${terms('ODbL-1.0')}. If you use it, credit “© OpenHeritage contributors” with a link to this page.</p>
  <p>${OPEN_CODE}</p>
  <p>A place with a 3D model has a page of its own for the model's sources and photos. It is under “All credits” on the place's map.</p>
  <p>Photos and videos of other places have their credits under them, on each place's page. Sound is removed from videos. Each keeps its own licence and is not part of the ODbL data.</p>
  <p>The organisations' icons are their own logos. They belong to them and are not part of the ODbL data.</p>
  <p>To download the data and see how to use it, go to ${link('/data', 'Data')}.</p>
  <h2>Sources</h2>
  <ul class="sources">
  ${LISTED.map(source).join('\n  ')}
  ${source(COUNTRY)}
  <li><b>Streets, buildings, water and towns on the map</b><span>${link('https://openfreemap.org/', 'OpenFreeMap')}</span><span>© ${link('https://openmaptiles.org/', 'OpenMapTiles')}. Data from ${link('https://www.openstreetmap.org/copyright', 'OpenStreetMap')}.</span></li>
  <li><b>Coast on the small map</b><span>${link('https://www.naturalearthdata.com/', 'Natural Earth')}</span><span>Public domain.</span></li>
  </ul>
  <h2>Software</h2>
  ${software()}`;
  return layout({
    title: `${title} - OpenHeritage`,
    description,
    head: about('/sources', title, description, '/sources.json'),
    bar,
    main,
  });
}

// site/public/js/sources.js puts the picture in the first cell.
const photo = (id, p) => [`<span data-photo="${id}"></span>`, link(p.url, p.title), escaped(p.by), terms(p.license)];

// `head` is put in the head, `bar` links the OpenCommons sites, `home` is the place's own address, and `small` is the
// file that holds the small copies of its photos.
export const sources = ({ name, home, title, description, head, bar, page, small }) =>
  layout({
    title,
    description,
    head: `<script type="module" src="${versioned('/js/sources.js')}"></script>\n${head}`,
    bar,
    main: main({ name, home, page, small }),
  });

const main = ({ name, home, page, small }) => `
  ${breadcrumb([[home, name]])}
  <h1>Sources, credits and licence</h1>
  <p>The model, ground picture and data are released under the ${terms('ODbL-1.0')}. If you use them, credit “© OpenHeritage contributors” with a link to this page. No copyrighted map or photo was traced.</p>
  <p>${githubLink('The files of this model, on GitHub', `${REPOSITORY}/tree/main/data/models/places/${home.split('/').pop()}`)}</p>
  <p>${OPEN_CODE}</p>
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
  ${software()}`;

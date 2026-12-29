// The words of a 3D place that are in its page before the map starts: what is there, with a link to each. They are for search
// engines, agents and anyone whose map doesn't load. site/js/main.js then draws the same list again, with pictures.
import { WALKS, addresses, howFar, inShort, sections } from '../site/js/guide.js';
import { escaped, jsonLink, link } from './layout.js';

const row = (home, address, name, words) =>
  `<li><a class="row" href="${escaped(`${home}/${address}`)}"><span class="no"></span><span><b>${escaped(name)}</b><small>${escaped(words)}</small></span></a></li>`;
const section = (title, rows, under) =>
  rows.length
    ? `<section><h2>${escaped(title)}</h2>${under ? `<p class="under">${under}</p>` : ''}<ul>${rows.join('')}</ul></section>`
    : '';

export const inside = (home, { guide = [], walks: known }, walks, history) =>
  sections(guide)
    .map(([title, things]) =>
      section(
        title,
        things.map((p) => row(home, p.id, p.name, inShort(p))),
      ),
    )
    .join('') +
  section(
    WALKS[0],
    addresses(walks, known).map((w) => row(home, w.address, w.name, howFar(w))),
    WALKS[1],
  ) +
  `<section><h2>Data</h2>${jsonLink(`${home}.json`)}<p>${link('/data', 'How to use the data')}</p></section>` +
  `<footer><p>${link(`${home}/sources`, 'Sources, photos and licences')}</p>${history ? `<p>${link(`${home}/history`, 'How this model has changed')}</p>` : ''}</footer>`;

// One thing or walk in the place.
export const alone = (home, place, { name, description }) =>
  `<a class="back" href="${home}">Back to ${escaped(place)}</a><div class="in"><h1>${escaped(name)}</h1><p>${escaped(description)}</p></div>`;

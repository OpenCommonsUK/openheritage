// The words of a 3D place that are in its page before the map starts: what is there, with a link to each. They are for search
// engines, agents and anyone whose map doesn't load. site/public/js/main.js then draws the same list again, with pictures.
import { addresses, chosen, howFar, inShort, links, onMapOf, parts, tabbed } from '../public/js/guide.js';
import { REPOSITORY, escaped, jsonLink, link } from './layout.js';

const row = (to, name, words) =>
  `<li><a class="row" href="${escaped(to)}"><span class="no"></span><span><b>${escaped(name)}</b><small>${escaped(words)}</small></span></a></li>`;
const nav = (label, name, to) =>
  to.length
    ? `<nav class="${name}" aria-label="${label}">${to.map((l) => `<a href="${l.href}"${l.on ? ' aria-current="true"' : ''}>${l.name}</a>`).join('')}</nav>`
    : '';

// `asked` is the part that the address asks for. The others are in the page too, but hidden. `to` gives the address of a thing.
export function inside(home, page, routes, history, asked, to) {
  const all = parts(page, addresses(routes, page.walks)),
    now = chosen(all, asked),
    tabs = tabbed(all),
    { tabs: first, kinds } = links(all, now),
    toParts = (list) => list.map((l) => ({ ...l, href: l.to === all[0] ? home : `${home}?list=${l.to.id}` }));
  const words = (p) => {
    if (p.things) return `<ul>${p.things.map((t) => row(to(t.id), t.name, inShort(t))).join('')}</ul>`;
    if (p.walks) return `<ul>${p.walks.map((w) => row(`${home}/${w.address}`, w.name, howFar(w))).join('')}</ul>`;
    if (p.photos) return `<p>${link(`${home}/sources`, 'Who took them, and their licences')}</p>`;
    return (
      `<ul class="plist"><li>${link(`${home}/sources`, 'Sources, credits and licence')}</li>` +
      `${history ? `<li>${link(`${home}/history`, 'How this model has changed')}</li>` : ''}` +
      `<li>${link(`${REPOSITORY}/tree/main/data/models/places/${home.split('/').pop()}`, 'The files of this model, on GitHub')}</li></ul>` +
      jsonLink(`${home}.json`)
    );
  };
  return (
    (tabs ? nav('Parts of this page', 'tabs', toParts(first)) + nav('Kinds of thing', 'kinds', toParts(kinds)) : '') +
    all
      .map(
        (p) =>
          `<section${tabs && p !== now ? ' hidden' : ''}><h2>${escaped(p.title)}</h2>${p.under ? `<p class="under">${p.under}</p>` : ''}${words(p)}</section>`,
      )
      .join('')
  );
}

// One thing or walk in the place.
export const alone = (home, place, { name, description }) =>
  `<a class="back" href="${home}">Back to ${escaped(place)}</a><div class="in"><h1>${escaped(name)}</h1><p>${escaped(description)}</p></div>`;

// The same for something that is a place in the list itself. `facts` are what the list says about it, from pages.js.
export const itself = (home, place, { description }, { name, names, facts }) => {
  const [before, its, after] = onMapOf(place);
  return `<a class="back" href="${home}">Back to ${escaped(place)}</a><div class="in"><h1>${escaped(name)}</h1>` +
    `${names && `<p class="names">${names}</p>`}<p class="part-of">${before}${link(home, its)}${after}</p><p>${escaped(description)}</p>${facts}</div>`;
};

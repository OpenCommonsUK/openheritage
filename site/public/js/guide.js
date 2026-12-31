// What the lists of a place are, and what they say about each thing and walk in it. The Worker sends them with the page, and main.js draws them
// again with pictures, so both use this.
const EXPLORE = 'Explore';
const TITLES = { Buildings: 'Buildings and gates', Former: 'Former buildings' };

// The parts of the list, in the order that the guide first comes to each, but what has gone is always last.
function sections(guide) {
  const groups = new Set(guide.map((p) => p.group));
  if (groups.delete('Former')) groups.add('Former');
  return [...groups].map((g) => ({
    id: g.toLowerCase(),
    tab: EXPLORE,
    name: g,
    title: TITLES[g] || g,
    things: guide.filter((p) => p.group === g),
  }));
}
// Spots to look from, which are in the guide beside the things to look at.
const VIEWPOINTS = 'Viewpoints';
export const isViewpoint = (p) => p?.group === VIEWPOINTS;
// Gives each thing the grade that it is listed at. `listed` is the official list entries at the place.
export function addGrades(guide, listed) {
  const grades = new Map(listed.map((l) => [l.listing, l.grade]));
  for (const p of guide) p.grade = p.listing?.map((n) => grades.get(n)).find(Boolean);
}
export const ending = (p) => `${p.former.end[0].toUpperCase() + p.former.end.slice(1)} in ${p.former.ended}`;
export const inShort = (p) => (p.former ? ending(p) : [p.date, p.grade && 'Grade ' + p.grade].filter(Boolean).join(', '));
// Walks with what we say about them, such as their own addresses. `known` is that, and `walks` is every route on the map.
export function addresses(walks, known = []) {
  const ours = new Map(known.map((w) => [w.osm, w]));
  return walks.map((w) => ({ ...ours.get(w.id), ...w, address: ours.has(w.id) ? `walk/${ours.get(w.id).id}` : w.id }));
}
export const howFar = (w) => `${w.distance || w.km} km${w.laps ? `, ${w.laps} laps` : ''}`;

// Everything in the panel of a place, in order. Each part has an id, which is in the address (?list=walks), and a tab. The kinds of
// thing share the first tab, which has a switch between them.
export function parts({ guide = [], photos = {} }, walks) {
  const shown = Object.values(photos).filter((p) => p.width);
  return [
    ...sections(guide),
    { id: 'walks', tab: 'Walks', title: 'Walks', under: 'Routes from OpenStreetMap', walks },
    { id: 'photos', tab: 'Photos', title: 'Photos', photos: shown.filter((p) => !p.species) },
    {
      id: 'wildlife',
      tab: 'Wildlife',
      title: 'Wildlife seen here',
      under: 'Photographed here by visitors and recorded on iNaturalist.',
      photos: shown.filter((p) => p.species),
    },
    { id: 'about', tab: 'About', title: 'About this model' },
  ].filter((p) => p.id === 'about' || (p.things || p.walks || p.photos).length);
}
// A place with only a few things in it shows everything at once, without tabs.
export const tabbed = (all) => all.reduce((n, p) => n + (p.things || p.walks || []).length, 0) > 5;
// The part that `id` asks for, which can be nothing or something that doesn't exist.
export const chosen = (all, id) => all.find((p) => p.id === id) || all[0];
// The two rows of links above the parts: the tabs, and the kinds of thing if there is more than one and `now` is one of them. The tab
// that they share goes to `kind`, the one that was open last.
export function links(all, now, kind) {
  const kinds = all.filter((p) => p.things),
    tabs = [...new Set(all.map((p) => p.tab))].map((tab) => ({
      name: tab,
      to: (tab === EXPLORE && kinds.find((p) => p.id === kind)) || all.find((p) => p.tab === tab),
      on: tab === now.tab,
    }));
  return { tabs, kinds: now.things && kinds.length > 1 ? kinds.map((p) => ({ name: p.name, to: p, on: p === now })) : [] };
}

// What is said of a place that is drawn in the model of another, which it needn't be part of: "On the Conwy Castle map", in three
// pieces, because the name in the middle is a link to that one.
export const onMapOf = (name) => ['On the ', name.replace(/^The /, ''), ' map'];

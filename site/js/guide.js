// What the list of a place says about each thing and walk in it. The Worker sends the list with the page, and main.js draws it
// again with pictures, so both use this.
const TITLES = { Buildings: 'Buildings and gates', Former: 'Former buildings' };

// The parts of the list, in the order that the guide first comes to each, but what has gone is always last.
export function sections(guide) {
  const groups = new Set(guide.map((p) => p.group));
  if (groups.delete('Former')) groups.add('Former');
  return [...groups].map((g) => [TITLES[g] || g, guide.filter((p) => p.group === g)]);
}
// Gives each thing the grade that it is listed at. `listed` is the official list entries at the place.
export function addGrades(guide, listed) {
  const grades = new Map(listed.map((l) => [l.listing, l.grade]));
  for (const p of guide) p.grade = p.listing?.map((n) => grades.get(n)).find(Boolean);
}
export const ending = (p) => `${p.former.end[0].toUpperCase() + p.former.end.slice(1)} in ${p.former.ended}`;
export const inShort = (p) => (p.former ? ending(p) : [p.date, p.grade && 'Grade ' + p.grade].filter(Boolean).join(', '));
export const WALKS = ['Walks', 'Routes from OpenStreetMap'];
// Walks with what we say about them, such as their own addresses. `known` is that, and `walks` is every route on the map.
export function addresses(walks, known = []) {
  const ours = new Map(known.map((w) => [w.osm, w]));
  return walks.map((w) => ({ ...ours.get(w.id), ...w, address: ours.has(w.id) ? `walk/${ours.get(w.id).id}` : w.id }));
}
export const howFar = (w) => `${w.distance || w.km} km${w.laps ? `, ${w.laps} laps` : ''}`;

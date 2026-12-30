// What is at this spot, and how to say it in words. Works from OpenStreetMap tags.
import { flatToLngLat, lngLatToFlat } from './frame.js';
let FE, TAGS, B, PLACE;
const byId = new Map(),
  listed = new Map();
export const split = (ids) => (ids ? ids.split(';') : []);
const own = (id, k) => k === id || k.startsWith(id + '/');
export const drawn = (id) => !!B?.ids.some((k) => own(id, k)); // has a model
export const mapped = (id) => byId.has(id);
export function prepare(fe, tags, d, built) {
  FE = fe;
  TAGS = tags;
  B = built;
  PLACE = d;
  byId.clear();
  listed.clear();
  for (const f of fe.features) {
    byId.set(f.properties.id, f);
    const c = f.geometry.coordinates.flat(Infinity);
    let b = [1e9, 1e9, -1e9, -1e9];
    for (let i = 0; i < c.length; i += 2)
      b = [Math.min(b[0], c[i]), Math.min(b[1], c[i + 1]), Math.max(b[2], c[i]), Math.max(b[3], c[i + 1])];
    f.b = b;
  }
  const entries = new Map(d.listed.map((l) => [l.listing, l])),
    add = (id, l) => listed.set(id, [...(listed.get(id) || []), l]);
  for (const id in built.info) for (const n of built.info[id].listing || []) if (entries.has(n)) add(id, entries.get(n));
  for (const l of d.listed) if (l.osm) add(l.osm, l);
}
const inside = (p, r) => {
  let c = false;
  for (let i = 0, j = r.length - 1; i < r.length; j = i++)
    if (r[i][1] > p[1] !== r[j][1] > p[1] && p[0] < ((r[j][0] - r[i][0]) * (p[1] - r[i][1])) / (r[j][1] - r[i][1]) + r[i][0])
      c = !c;
  return c;
};
// Where something is, and how close to go to see all of it.
export function view(id) {
  const f = byId.get(id),
    boxes = f
      ? [[...lngLatToFlat(f.b[0], f.b[1]), 0, ...lngLatToFlat(f.b[2], f.b[3])]]
      : B.box.filter((_, i) => own(id, B.ids[i])),
    [w, s, e, n] = [0, 1, 3, 4].map((k) => (k < 3 ? Math.min : Math.max)(...boxes.map((b) => b[k]))),
    size = Math.max(e - w, n - s, 15);
  return {
    center: flatToLngLat((w + e) / 2, (s + n) / 2),
    zoom: Math.max(14, 19.2 - Math.log2(size / 15)),
    pitch: 58,
    bearing: 0,
  };
}
export function hit(ll, tol) {
  // nearest point or line within tol metres, else the smallest area
  const kx = 111320 * Math.cos((ll[1] * Math.PI) / 180),
    ky = 111320,
    dx = tol / kx,
    dy = tol / ky;
  let best = tol,
    id = null,
    area = 1e12,
    aid = null;
  for (const f of FE.features) {
    const b = f.b,
      p = f.properties,
      g = f.geometry;
    if (ll[0] < b[0] - dx || ll[0] > b[2] + dx || ll[1] < b[1] - dy || ll[1] > b[3] + dy) continue;
    if (p.k === 'point') {
      const d = Math.hypot((g.coordinates[0] - ll[0]) * kx, (g.coordinates[1] - ll[1]) * ky) * 0.7;
      if (d < best) {
        best = d;
        id = p.id;
      }
    } else if (p.k === 'line') {
      const c = g.coordinates;
      for (let i = 1; i < c.length; i++) {
        const ax = (c[i - 1][0] - ll[0]) * kx,
          ay = (c[i - 1][1] - ll[1]) * ky,
          bx = (c[i][0] - ll[0]) * kx - ax,
          by = (c[i][1] - ll[1]) * ky - ay,
          t = Math.max(0, Math.min(1, -(ax * bx + ay * by) / Math.max(1e-6, bx * bx + by * by))),
          d = Math.hypot(ax + bx * t, ay + by * t);
        if (d < best) {
          best = d;
          id = p.id;
        }
      }
    } else if (p.a < area) {
      const P = g.type === 'Polygon' ? [g.coordinates] : g.coordinates;
      for (const q of P)
        if (inside(ll, q[0]) && !q.slice(1).some((h) => inside(ll, h))) {
          area = p.a;
          aid = p.id;
          break;
        }
    }
  }
  return id || aid;
}
const cap = (s) => s[0].toUpperCase() + s.slice(1),
  words = (s) => String(s).replace(/_/g, ' ').replace(/;/g, ', ');
const WAY = {
  footway: 'Footpath',
  path: 'Path',
  track: 'Track',
  bridleway: 'Bridleway',
  cycleway: 'Cycle path',
  service: 'Service road',
  unclassified: 'Minor road',
  residential: 'Residential road',
  tertiary: 'Road',
  secondary: 'Road',
  primary: 'Main road',
  trunk: 'Trunk road',
  trunk_link: 'Slip road',
  steps: 'Steps',
  pedestrian: 'Pedestrian way',
  proposed: 'Proposed way',
};
const KINDS = {
  wood: 'Wood',
  forest: 'Plantation',
  heath: 'Heath',
  grassland: 'Rough grassland',
  scrub: 'Scrub',
  water: 'Water',
  wetland: 'Wetland',
  meadow: 'Meadow',
  grass: 'Grass',
  farmland: 'Farmland',
  farmyard: 'Farmyard',
  residential: 'Houses',
  orchard: 'Orchard',
  park: 'Park',
  pitch: 'Sports pitch',
  playground: 'Playground',
  garden: 'Garden',
  nature_reserve: 'Nature reserve',
  parking: 'Car park',
  caravan_site: 'Caravan and camping site',
  tree_row: 'Row of trees',
  tree: 'Tree',
  stream: 'Stream',
  river: 'River',
  ditch: 'Ditch',
  drain: 'Drain',
  weir: 'Weir',
  wall: 'Wall',
  fence: 'Fence',
  hedge: 'Hedge',
  bench: 'Bench',
  waste_basket: 'Litter bin',
  information: 'Information',
  picnic_table: 'Picnic table',
  picnic_site: 'Picnic site',
  toilets: 'Toilets',
  cafe: 'Café',
  place_of_worship: 'Church',
  post_box: 'Post box',
  bicycle_parking: 'Cycle parking',
  bicycle_rental: 'Cycle hire',
  memorial: 'Memorial',
  track: 'Track',
  greenhouse: 'Glasshouse',
  quarry: 'Quarry',
  golf_course: 'Golf course',
  attraction: 'Attraction',
};
function kind(t) {
  if (t.building)
    return (
      {
        yes: 'Building',
        house: 'House',
        chapel: 'Chapel',
        greenhouse: 'Glasshouse',
        farm_auxiliary: 'Farm building',
        industrial: 'Industrial building',
        warehouse: 'Warehouse',
        detached: 'House',
        terrace: 'Terrace of houses',
        residential: 'House',
        semidetached_house: 'House',
        garage: 'Garage',
        shed: 'Shed',
        toilets: 'Toilets',
        roof: 'Roof',
      }[t.building] || cap(words(t.building)) + ' building'
    );
  if (t.highway) return WAY[t.highway] || 'Way';
  for (const k of [
    'historic',
    'amenity',
    'tourism',
    'leisure',
    'shop',
    'natural',
    'waterway',
    'landuse',
    'barrier',
    'golf',
    'man_made',
    'information',
  ])
    if (t[k]) return KINDS[t[k]] || cap(words(t[k]));
  return 'Feature';
}
const LEAF = { broadleaved: 'Broadleaved', needleleaved: 'Conifer', mixed: 'Mixed', deciduous: 'Deciduous' };
const NICE = [
  ['surface', 'Surface'],
  ['width', 'Width'],
  ['designation', 'Status'],
  ['bicycle', 'Cycling'],
  ['horse', 'Horse riding'],
  ['foot', 'Walking'],
  ['access', 'Access'],
  ['species', 'Species'],
  ['genus', 'Genus'],
  ['taxon', 'Species'],
  ['start_date', 'Date'],
  ['operator', 'Run by'],
  ['cuisine', 'Food'],
  ['opening_hours', 'Open'],
  ['inscription', 'Inscription'],
  ['ref', 'Number'],
  ['backrest', 'Backrest'],
  ['material', 'Material'],
];
export function describe(id) {
  const info = B?.info?.[id],
    osm = info?.osm || (/^[nwr]\d+$/.test(id) ? id : null),
    f = byId.get(id),
    t = TAGS[split(osm)[0]] || f?.properties || {},
    l = listed.get(id) || [],
    rows = [],
    bi = B ? B.ids.findIndex((k) => k === id || k.startsWith(id + '/')) : -1;
  const own = f?.properties || t;
  let k = info?.listing && !t.building ? 'Listed building' : /^os-\d/.test(id) ? 'Building' : kind(own);
  if (LEAF[own.leaf_type] && /Wood|Plantation/.test(k)) k = LEAF[own.leaf_type] + ' ' + k.toLowerCase();
  const nm = info?.name || own.name || own['addr:housename'] || l[0]?.name || null,
    title = nm || k;
  if (l[0]) rows.push(['Grade', [...new Set(l.map((q) => q.grade))].join(', ')]);
  if (bi >= 0 && !f) {
    let z0 = 1e9,
      z1 = -1e9;
    B.ids.forEach((q, i) => {
      if (q === id || q.startsWith(id + '/')) {
        z0 = Math.min(z0, B.box[i][2]);
        z1 = Math.max(z1, B.box[i][5]);
      }
    });
    const p = info?.parts;
    if (p?.length)
      rows.push(
        ['Roof top', Math.max(...p.map((q) => q.ridge)).toFixed(1) + ' m above ground'],
        [
          'Heights',
          p.every((q) => q.assumed)
            ? 'Assumed: newer than the laser survey'
            : p.some((q) => q.assumed)
              ? 'Laser scan, some parts assumed'
              : 'Measured by laser',
        ],
      );
  }
  if (f?.properties.k === 'area' && f.properties.a > 0)
    rows.push([
      'Size',
      f.properties.a > 20000
        ? (f.properties.a / 1e4).toFixed(f.properties.a > 2e5 ? 0 : 1) + ' hectares'
        : f.properties.a.toLocaleString('en-GB') + ' m²',
    ]);
  if (f?.properties.k === 'line') {
    let s = 0;
    const c = f.geometry.coordinates;
    for (let i = 1; i < c.length; i++) {
      const a = lngLatToFlat(...c[i - 1]),
        b = lngLatToFlat(...c[i]);
      s += Math.hypot(a[0] - b[0], a[1] - b[1]);
    }
    rows.push(['Length', s > 950 ? (s / 1000).toFixed(1) + ' km' : Math.round(s) + ' m']);
  }
  if (info?.note) rows.push(['Model', Object.assign(document.createElement('span'), { innerHTML: info.note })]);
  for (const [q, n] of NICE)
    if (own[q]) rows.push([n, q === 'width' && /^[\d.]+$/.test(own[q]) ? `${own[q]} m` : cap(words(own[q]))]);
  const addr = [own['addr:housenumber'], own['addr:street']].filter(Boolean).join(' ');
  if (addr) rows.push(['Address', addr]);
  return {
    title,
    kind: nm ? k : '',
    // Mappers write notes to each other in `description`, so only the place itself has words here, and they are ours
    text: own.wikidata && own.wikidata === PLACE.wikidata ? PLACE.description : '',
    rows,
    osm,
    listing: info?.listing || l.map((q) => q.listing),
    tags: Object.entries(own).filter(([q]) => !['id', 'k', 'a', 'description'].includes(q)),
    geo: f?.geometry,
    built: bi >= 0 ? id : null,
  };
}

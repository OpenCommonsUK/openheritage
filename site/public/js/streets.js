// The map from nearer than the picture of the country is sharp: fields, woods, water, buildings, roads and names, drawn from
// OpenStreetMap in that picture's own colours. It comes in slowly over the picture. places.js puts it on the map.

const byZoom = (...stops) => ['interpolate', ['linear'], ['zoom'], ...stops];
const COMES = 9.5; // the zoom from which it takes over from the picture
const comes = byZoom(COMES, 0, 11, 1);
const SEA = '#1d4357', // rivers and lakes too
  STILL = '#4a5a6c'; // the water of a place in 3D from high above, with the sky in it
const LAND = '#93a37d';
export const DARK = '#1e221a';
const is = (key, ...values) => ['match', ['get', key], values, true, false];
const ifIs = (kind, yes, no) => ['match', ['get', 'class'], kind, yes, no];
const name = ['coalesce', ['get', 'name_en'], ['get', 'name']];

const GREENS = [
  'match',
  ['get', 'subclass'],
  ['park', 'garden', 'golf_course', 'recreation_ground', 'village_green'],
  '#7f9f66',
  '#8aa06f',
];
const COVER = [
  'match',
  ['get', 'class'],
  'wood',
  '#64825a',
  'grass',
  GREENS,
  'wetland',
  '#7f9a80',
  'rock',
  '#99978a',
  'sand',
  '#cfc199',
  LAND, // fields
];
const USES = [
  'match',
  ['get', 'class'],
  ['residential', 'suburb', 'quarter', 'neighbourhood'],
  '#a5a78f',
  ['commercial', 'retail', 'industrial', 'railway', 'garages', 'bus_station', 'quarry'],
  '#a8a496',
  ['school', 'university', 'college', 'kindergarten', 'hospital', 'library', 'military'],
  '#aca88b',
  ['cemetery', 'pitch', 'playground', 'stadium', 'track', 'zoo', 'theme_park'],
  '#80a06c',
  'rgba(0,0,0,0)',
];

// Roads, from the biggest. How wide each is, in pixels, at zooms 7, 12, 15 and 18, and the zoom that it shows from.
const ROADS = [
  [['motorway', 'trunk'], [0.8, 3.2, 9, 30], 0, '#fbe3a6'],
  [['primary'], [0.6, 2.6, 8, 28], 0, '#fdf0cd'],
  [['secondary'], [0.6, 2, 7, 24], 0, '#fff'],
  [['tertiary'], [0.6, 1.5, 6, 22], 0, '#fff'],
  [['minor'], [0, 0, 4, 18], 12, '#f1f1e8'],
  [['service'], [0, 0, 1.8, 10], 13.5, '#e6e6db'],
];
const SHOWN = [7, 12, 15, 18];
const perRoad = (value, other) => ['match', ['get', 'class'], ...ROADS.flatMap((road) => [road[0], value(road)]), other];
const wide = (more = () => 0) => [
  'interpolate',
  ['exponential', 1.4],
  ['zoom'],
  ...SHOWN.flatMap((zoom, i) => [zoom, perRoad(([, widths]) => (widths[i] ? widths[i] + more(i) : 0), 0)]),
];
const surface = ['!', is('brunnel', 'tunnel')];
const roadsFrom = [
  'step',
  ['zoom'],
  is('class', 'motorway', 'trunk', 'primary', 'secondary', 'tertiary'),
  ...ROADS.filter(([, , from]) => from).flatMap(([, , from]) => [
    from,
    is('class', ...ROADS.filter((road) => road[2] <= from).flatMap(([classes]) => classes)),
  ]),
];

// Adds everything but the names. `here` is the shape of the country, which has no ground outside it. The ground of a place that is
// open goes on the land, just below the layer called `water`, and all of it goes below `before`.
export function addStreets(map, here, before) {
  const add = (id, type, layer, paint, more = {}) =>
    map.addLayer({ id, type, source: 'around', 'source-layer': layer, paint, ...more }, before);
  const round = { 'line-cap': 'round', 'line-join': 'round' };
  map.addSource('elsewhere', { type: 'geojson', data: outside(here) });
  map.addLayer({ id: 'land', type: 'background', minzoom: COMES, paint: { 'background-color': LAND } }, before);
  // Homes, shops and schools under what is green among them
  add('uses', 'fill', 'landuse', { 'fill-color': USES, 'fill-antialias': false }, { minzoom: COMES });
  add('cover', 'fill', 'landcover', { 'fill-color': COVER, 'fill-antialias': false }, { minzoom: COMES });
  // The picture again, over those, so that they come in slowly and its hills can still be seen for a while
  const relief = { 'raster-fade-duration': 0, 'raster-opacity': byZoom(COMES, 1, 12, 0.4, 14.5, 0) };
  map.addLayer({ id: 'relief', type: 'raster', source: 'nation', minzoom: COMES, maxzoom: 14.5, paint: relief }, before);
  // Lakes and rivers come first. The picture's own sea stays longer, because it is paler along the coast
  const sea = byZoom(9, 0, 10.5, 1);
  add(
    'streams',
    'line',
    'waterway',
    {
      'line-color': SEA,
      'line-opacity': comes,
      'line-width': byZoom(10, ifIs('river', 1, 0.4), 14, ifIs('river', 3, 1.2), 18, ifIs('river', 9, 4)),
    },
    { minzoom: COMES, filter: surface, layout: round },
  );
  // The picture of the country leaves France out, so this does
  map.addLayer(
    { id: 'elsewhere', type: 'fill', source: 'elsewhere', minzoom: 9, paint: { 'fill-color': SEA, 'fill-opacity': sea } },
    before,
  );
  // This makes the country as dark as the ground of the place that is open. shade() says how much
  map.addLayer({ id: 'shade', type: 'background', layout: { visibility: 'none' }, paint: { 'background-color': DARK } }, before);
  add(
    'water',
    'fill',
    'water',
    { 'fill-color': SEA, 'fill-opacity': byZoom(8, 0, 9.5, 1) },
    { minzoom: 8, filter: ['all', surface, ['!', is('class', 'ocean')]] },
  );
  // It is apart because a place in 3D has the sea all round it, and only some of its rivers
  add('open-sea', 'fill', 'water', { 'fill-color': SEA, 'fill-opacity': sea }, { minzoom: 9, filter: is('class', 'ocean') });
  add(
    'buildings',
    'fill',
    'building',
    { 'fill-color': '#c6bba3', 'fill-outline-color': '#8f8670', 'fill-opacity': byZoom(13, 0, 14, 1) },
    { minzoom: 13 },
  );
  // The dark edges of roads, all of them below all the roads, so that a junction has none across it
  add(
    'roads',
    'line',
    'transportation',
    { 'line-color': '#6f775c', 'line-opacity': byZoom(10.5, 0, 12, 0.8), 'line-width': wide((i) => (i > 1 ? 2 : 1.2)) },
    { minzoom: 10.5, filter: ['all', roadsFrom, surface, ['within', here]], layout: round },
  );
  add(
    'paths',
    'line',
    'transportation',
    {
      'line-color': '#f4eed8',
      'line-opacity': byZoom(13, 0, 14, 0.75),
      'line-width': byZoom(13, 0.7, 18, 3),
      'line-dasharray': [2.5, 1.5],
    },
    { minzoom: 13, filter: ['all', is('class', 'path', 'track'), surface] },
  );
  add(
    'railways',
    'line',
    'transportation',
    { 'line-color': '#5f6156', 'line-opacity': byZoom(10.5, 0, 12, 0.8), 'line-width': byZoom(11, 0.7, 15, 1.6, 18, 4) },
    { minzoom: 10.5, filter: ['all', is('class', 'rail'), surface, ['step', ['zoom'], ['!', ['has', 'service']], 14, true]] },
  );
  add(
    'road-tops',
    'line',
    'transportation',
    {
      // White from far off, as they were before there was anything else to tell apart
      'line-color': ['interpolate', ['linear'], ['zoom'], 10, '#fff', 12, perRoad((road) => road[3], '#fff')],
      // See-through roads are brighter where two meet, so they are solid as soon as they are wide enough for it to show
      'line-opacity': byZoom(7, 0.2, 9.5, 0.45, 11, 1),
      'line-width': wide(),
    },
    {
      minzoom: 7,
      filter: ['all', roadsFrom, surface, ['within', here]],
      layout: { ...round, 'line-sort-key': perRoad((road) => -ROADS.indexOf(road), -9) },
    },
  );
  return [
    'land',
    'uses',
    'cover',
    'relief',
    'open-sea',
    'water',
    'streams',
    'elsewhere',
    'buildings',
    'roads',
    'paths',
    'railways',
    'road-tops',
  ];
}

// Everything here goes when the map comes near a place that is open, at zoom `top`. It fades, so that nothing jumps, and its tiles are
// asked for a little before any of it can be seen, or they would come in one square at a time.
const FADES = 0.9, // zooms that it takes
  EARLY = 1,
  WET = [13.5, 14.5]; // the zooms between which rivers and lakes go, because the place's own water stops at its edge
const OPACITY = {
  background: ['background-opacity'],
  circle: ['circle-opacity', 'circle-stroke-opacity'],
  fill: ['fill-opacity'],
  line: ['line-opacity'],
  raster: ['raster-opacity'],
  symbol: ['icon-opacity', 'text-opacity'],
};
export const seen = (zoom, top) => Math.min(1, Math.max(0, (top - zoom) / FADES));
const usual = {}; // how each layer is with no place open: the zooms it shows at, and how solid it is
export function goAt(map, ids, top) {
  for (const id of ids) {
    const layer = map.getLayer(id),
      was = (usual[id] ||= {
        zooms: [layer.minzoom ?? 0, layer.maxzoom ?? 24],
        solid: OPACITY[layer.type].map((key) => [key, map.getPaintProperty(id, key) ?? 1]),
      }),
      near = top >= 24,
      wet = id === 'water' && !near,
      [from, end] = wet ? WET : [top - FADES, top],
      early = wet || layer.type === 'symbol' || layer.type === 'circle' ? 0 : EARLY;
    map.setLayerZoomRange(id, was.zooms[0], Math.min(was.zooms[1], end + early));
    for (const [key, solid] of was.solid) map.setPaintProperty(id, key, near ? solid : fading(solid, from, end));
    if (id === 'water') map.setPaintProperty(id, 'fill-color', near ? SEA : byZoom(top - 0.5, SEA, top, STILL));
  }
}
// The same opacity, made less between two zooms until it is nothing. `solid` is a number, or what byZoom gives for numbers.
function fading(solid, from, end) {
  const stops = typeof solid === 'number' ? [[0, solid]] : solid.slice(3).flatMap((v, i, all) => (i % 2 ? [] : [[v, all[i + 1]]])),
    at = (zoom) => {
      const after = stops.findIndex(([z]) => z > zoom);
      if (after < 0) return stops.at(-1)[1];
      if (!after) return stops[0][1];
      const [[z0, a], [z1, b]] = stops.slice(after - 1);
      return a + ((b - a) * (zoom - z0)) / (z1 - z0);
    };
  return byZoom(...stops.filter(([z]) => z < from).flat(), from, at(from), (from + end) / 2, at((from + end) / 2) / 2, end, 0);
}
// How much darker the country has to be to go with a place, from 0 to 1, or nothing when none is open.
let darker = 0,
  snowy = false;
export function shade(map, much) {
  darker = much;
  map.setLayoutProperty('shade', 'visibility', much && !snowy ? 'visible' : 'none');
  if (much) map.setPaintProperty('shade', 'background-opacity', byZoom(10, 0, 11.5, much));
}

// Under snow all of the land is white, but for the woods, and is as light as the place.
const COLOURS = {
  land: ['background-color', LAND, '#edf1f7'],
  uses: ['fill-color', USES, 'rgba(222,226,233,0.6)'],
  cover: ['fill-color', COVER, ['match', ['get', 'class'], 'wood', '#a4abb3', 'rock', '#c9ccd2', '#edf1f7']],
  buildings: ['fill-color', '#c6bba3', '#dfe3ea'],
};
const NAMES = ['villages', 'towns', 'names', 'modelled-names', 'hills'], // in white, which can't be read on it
  INK = { 'text-color': '#17212b', 'text-halo-color': 'rgba(255,255,255,0.85)' },
  usualInk = {};
export function whiten(map, on) {
  if (on === snowy) return;
  snowy = on;
  for (const [id, [key, usually, white]] of Object.entries(COLOURS)) map.setPaintProperty(id, key, on ? white : usually);
  for (const id of NAMES)
    for (const key in INK) {
      const usually = (usualInk[id + key] ??= map.getPaintProperty(id, key));
      map.setPaintProperty(id, key, on ? INK[key] : usually);
    }
  shade(map, darker);
}

const outside = (here) => ({
  type: 'Feature',
  properties: {},
  geometry: {
    type: 'Polygon',
    coordinates: [
      [
        [-40, 40],
        [30, 40],
        [30, 70],
        [-40, 70],
        [-40, 40],
      ],
      here.coordinates[0],
    ],
  },
});

// The names of streets, water and hills. The names of towns and places come first where there isn't room for them all, so this has to
// be called before those are added.
export function addStreetNames(map, here) {
  const pale = { 'text-color': '#cfe3ec', 'text-halo-color': 'rgba(8,24,34,0.7)', 'text-halo-width': 1 };
  const add = (id, layer, minzoom, filter, layout, paint) =>
    map.addLayer({
      id,
      type: 'symbol',
      source: 'around',
      'source-layer': layer,
      minzoom,
      filter,
      layout: { 'text-field': name, 'text-font': ['Noto Sans Regular'], ...layout },
      paint,
    });
  add(
    'street-names',
    'transportation_name',
    12.5,
    [
      'step',
      ['zoom'],
      is('class', 'motorway', 'trunk', 'primary'),
      13.5,
      is('class', 'primary', 'trunk', 'secondary', 'tertiary'),
      14.5,
      is('class', ...ROADS.flatMap(([classes]) => classes), 'path', 'track'),
    ],
    { 'symbol-placement': 'line', 'symbol-spacing': 350, 'text-size': byZoom(13, 11, 18, 14), 'text-padding': 6 },
    { 'text-color': '#2f3527', 'text-halo-color': '#fbfaf0', 'text-halo-width': 1.4 },
  );
  const water = { 'text-font': ['Noto Sans Italic'], 'text-size': byZoom(10, 11, 16, 14), 'text-max-width': 7 };
  add(
    'river-names',
    'waterway',
    12,
    ['all', surface, is('class', 'river', 'canal')],
    { ...water, 'symbol-placement': 'line', 'symbol-spacing': 400 },
    pale,
  );
  add('water-names', 'water_name', 10, ['within', here], { ...water }, pale);
  add(
    'hills',
    'mountain_peak',
    12,
    ['has', 'name'],
    {
      'text-field': [
        'case',
        ['has', 'ele'],
        ['concat', '▲\n', name, '\n', ['to-string', ['round', ['get', 'ele']]], ' m'],
        ['concat', '▲\n', name],
      ],
      'text-size': 11.5,
      'text-max-width': 8,
      'text-padding': byZoom(12, 28, 15, 4), // only the highest until there is room
      'symbol-sort-key': ['-', 0, ['coalesce', ['get', 'ele'], 0]],
    },
    { 'text-color': '#fff', 'text-halo-color': 'rgba(44,36,20,0.8)', 'text-halo-width': 1.2 },
  );
  return ['street-names', 'river-names', 'water-names', 'hills'];
}

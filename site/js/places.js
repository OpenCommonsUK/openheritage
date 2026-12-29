// Every place, as dots on the map, and the panel that lists them at /places. main.js has the map, and opens a place on it.
import * as ml from 'https://opencommons.uk/shared/maplibre-gl.mjs?v=6.21.0';

export const EVERY = '/places';
const ORANGE = '#ff6a2b'; // a place with a model, as on the front page
// What a place without a model is, as a small drawing in a box of 24, for the first of its tags that has one.
const KINDS = [
  ['church', 'M11 2h2v2h2v2h-2v2l6 5v9h-5v-5h-4v5H5v-9l6-5V6H9V4h2z', 'church', 'abbey or priory', 'holy well', 'round tower'],
  [
    'castle',
    'M4 4h3v2h3V4h4v2h3V4h3v7l-2 1v9h-4v-5a2 2 0 0 0-4 0v5H6v-9l-2-1z',
    ...['castle', 'fort', 'tower house', 'town walls', 'gatehouse'],
  ],
  ['column', 'M12 3 3 8v2h18V8zM5 11h3v7H5zM10.5 11h3v7h-3zM16 11h3v7h-3zM3 19h18v2H3z', 'roman site'],
  [
    'stones',
    'M3 5h18v4h-3v12h-4V9h-4v12H6V9H3z',
    ...['prehistoric site', 'standing stones', 'carved stone', 'hillfort', 'burial site', 'souterrain'],
  ],
  [
    'house',
    'M12 3 2.5 11H5v10h5v-6h4v6h5V11h2.5L18 7.2V4h-2.5v1.9z',
    ...['palace', 'country house', 'historic house', 'public building', 'pub or inn', 'farmhouse'],
  ],
  [
    'tree',
    'M12 2a6 6 0 0 0-5.5 8.4A4.5 4.5 0 0 0 8 19h3v3h2v-3h3a4.5 4.5 0 0 0 1.5-8.6A6 6 0 0 0 12 2z',
    ...['garden', 'parkland', 'woodland'],
  ],
  [
    'hill',
    'M2 20 9 7l4 7 2-3.5L22 20z',
    ...['hill or mountain', 'coast', 'river or lake', 'island', 'waterfall or gorge', 'nature', 'chalk figure', 'valley'],
  ],
];
const KIND = Object.fromEntries(KINDS.flatMap(([kind, , ...tags]) => tags.map((tag) => [tag, kind])));
const kindOf = (tags = []) => KIND[tags.find((tag) => KIND[tag])] || 'column';
const DOTS = ['modelled', 'modelled-names', 'names', 'dots']; // what can be tapped, the first ones first
const AROUND = ['roads', 'towns', ...DOTS]; // what shows where nothing has been modelled
// The country's own towns, because the map has no ground for the others.
const HERE = {
  type: 'Polygon',
  coordinates: [
    [
      [-11, 61.5],
      [2.2, 61.5],
      [2.2, 51.5],
      [1.55, 51.05],
      [0.5, 50.4],
      [-1.2, 50.2],
      [-1.95, 49.75],
      [-1.95, 49],
      [-11, 49],
      [-11, 61.5],
    ],
  ],
};
// prettier-ignore
const EDGE = [[-11.4, 61.4], [2.6, 61.4], [2.6, 51.4], [1.7, 51.02], [0.5, 50.45], [-1.2, 50.15], [-1.85, 49.8], [-1.8, 49.3], [-1.8, 48.95], [-11.4, 48.95], [-11.4, 61.4]];
// prettier-ignore
const AWAY = [[-60, 30], [50, 30], [50, 75], [-60, 75], [-60, 30]];
const WHOLE = [
  [-8.7, 49.15], // with Jersey
  [2, 60.9],
];
const slugOf = (name) => name.toLowerCase().replaceAll(' ', '-');
const $ = (id) => document.getElementById(id);
const el = (tag, props, ...kids) => {
  const node = Object.assign(document.createElement(tag), props);
  node.append(...kids);
  return node;
};

let map, enter, room, popup, form, listing, filling;
let places = [],
  top = 24; // the zoom from which none of this shows, because the place itself does

// Puts the dots on the map. `opens` is called with the id of a place that has a model when somebody chooses it, and
// `pad` returns how much of the map the panel covers.
export function addPlaces(to, opens, pad) {
  map = to;
  room = pad;
  enter = opens;
  const text = (size, paint, font = 'Noto Sans Regular') => ({
    type: 'symbol',
    layout: {
      'text-field': ['coalesce', ['get', 'name_en'], ['get', 'name']],
      'text-font': [font],
      'text-size': size,
      'text-max-width': 9,
    },
    paint: { 'text-color': '#fff', 'text-halo-color': 'rgba(0,0,0,0.75)', 'text-halo-width': 1.4, ...paint },
  });
  const named = (offset, ...rest) => {
    const { layout, ...others } = text(...rest);
    return { ...others, layout: { ...layout, 'text-field': ['get', 'name'], 'text-anchor': 'top', 'text-offset': [0, offset] } };
  };
  const byZoom = (...stops) => ['interpolate', ['linear'], ['zoom'], ...stops];
  const modelled = ['get', 'modelled'];
  for (const [name, path] of KINDS) map.addImage(name, badge(path), { pixelRatio: SHARP });
  // The ground of the country ends in straight edges, across France and out at sea. This fades them into the sea.
  const SEA = '#102c3a';
  map.addSource('beyond', { type: 'geojson', buffer: 512, data: { type: 'Polygon', coordinates: [AWAY, EDGE] } });
  map.addLayer({ id: 'beyond', type: 'fill', source: 'beyond', paint: { 'fill-color': SEA } }, 'former-fill');
  // The blur has to be half of the width, or the fill inside it shows its edge. From nearer it gets too wide for the map's
  // tiles, which then show.
  const onGround = (pixels) => ['interpolate', ['exponential', 2], ['zoom'], 3, pixels, 9, pixels * 64];
  const soft = { 'line-color': SEA, 'line-width': onGround(9), 'line-blur': onGround(4.5) };
  map.addLayer({ id: 'beyond-edge', type: 'line', source: 'beyond', maxzoom: 9, paint: soft }, 'former-fill');
  map.addSource('around', { type: 'vector', url: 'https://maptiles.opencommons.uk/planet' });
  map.addSource('places', { type: 'geojson', data: chosen() });
  map.addLayer(
    {
      id: 'roads',
      type: 'line',
      source: 'around',
      'source-layer': 'transportation',
      minzoom: 7,
      filter: ['match', ['get', 'class'], ['motorway', 'trunk', 'primary', 'secondary', 'tertiary'], true, false],
      layout: { 'line-cap': 'round', 'line-join': 'round' },
      paint: {
        'line-color': '#fff',
        'line-opacity': byZoom(7, 0.2, 11, 0.5),
        'line-width': byZoom(7, 0.6, 12, ['match', ['get', 'class'], ['motorway', 'trunk'], 3, 'primary', 2, 1.2]),
      },
    },
    'beyond',
  );
  map.addLayer({
    id: 'dots',
    type: 'circle',
    source: 'places',
    filter: ['!', modelled],
    paint: {
      'circle-color': PALE,
      'circle-radius': byZoom(4, 1.3, 6, 2.4, 9, 4),
      'circle-stroke-color': 'rgba(0,0,0,0.45)',
      'circle-stroke-width': byZoom(4, 0.4, 8, 1),
    },
  });
  // From nearer, a drawing of what each one is and then its name, where there is room. The others stay dots.
  const names = named(1.1, 13);
  Object.assign(names.layout, {
    'icon-image': ['get', 'kind'],
    'icon-size': byZoom(6.5, 0.72, 11, 1.1),
    'icon-padding': 1,
    'text-field': ['step', ['zoom'], '', 9, ['get', 'name']],
    'text-optional': true,
  });
  map.addLayer({ ...names, id: 'names', source: 'places', minzoom: 6.5, filter: ['!', modelled] });
  map.addLayer({
    ...text(byZoom(5, 12, 11, 16), { 'text-opacity': 0.9 }),
    id: 'towns',
    source: 'around',
    'source-layer': 'place',
    filter: [
      'all',
      ['within', HERE],
      [
        'step',
        ['zoom'],
        ['==', ['get', 'class'], 'city'],
        7.5,
        ['match', ['get', 'class'], ['city', 'town'], true, false],
        10.5,
        ['match', ['get', 'class'], ['city', 'town', 'village'], true, false],
      ],
    ],
  });
  map.addLayer({
    id: 'modelled',
    type: 'circle',
    source: 'places',
    filter: modelled,
    paint: {
      'circle-color': ORANGE,
      'circle-radius': byZoom(4, 5, 12, 9),
      'circle-stroke-color': '#fff',
      'circle-stroke-width': 2,
    },
  });
  // Its picture covers the orange dot, unless another one is in the way
  const pictured = named(0, 14, {}, 'Noto Sans Bold');
  Object.assign(pictured.layout, {
    'icon-image': ['case', ['get', 'pictured'], ['get', 'id'], ''],
    'icon-size': byZoom(4, 0.62, 8, 1),
    'text-offset': byZoom(4, ['literal', [0, 1.25]], 8, ['literal', [0, 1.95]]),
    'icon-padding': 0,
    'text-optional': true,
  });
  map.addLayer({ ...pictured, id: 'modelled-names', source: 'places', filter: modelled });
  let over = false;
  map.on('mousemove', (e) => {
    const now = !!under(e.point);
    if (now !== over) map.getCanvas().style.cursor = now ? 'pointer' : '';
    over = now;
  });
}

const SHARP = 2, // pixels of a marker's picture to one of the page
  PALE = '#fff3d6',
  FULL = Math.PI * 2;
function drawing(size) {
  const g = Object.assign(document.createElement('canvas'), { width: size * SHARP, height: size * SHARP }).getContext('2d');
  g.scale(SHARP, SHARP);
  return g;
}
const finished = (g) => g.getImageData(0, 0, g.canvas.width, g.canvas.height);
const disc = (g, middle, radius, colour) => {
  g.fillStyle = colour;
  g.beginPath();
  g.arc(middle, middle, radius, 0, FULL);
  g.fill();
};
function badge(path) {
  const g = drawing(24);
  disc(g, 12, 12, 'rgba(0,0,0,0.45)');
  disc(g, 12, 11, PALE);
  g.translate(5, 5);
  g.scale(14 / 24, 14 / 24);
  g.fillStyle = '#1b3a57';
  g.fill(new Path2D(path));
  return finished(g);
}
// The picture of a place's model, from the front page, in a ring. Without one it is an orange dot.
async function picture(place) {
  const image = Object.assign(new Image(), { src: `/img/places/${place.id}.webp` });
  await image.decode();
  const g = drawing(52),
    side = image.naturalHeight;
  disc(g, 26, 26, 'rgba(0,0,0,0.35)');
  disc(g, 26, 25, '#fff');
  disc(g, 26, 22.5, ORANGE);
  g.beginPath();
  g.arc(26, 26, 20.5, 0, FULL);
  g.clip();
  g.drawImage(image, (image.naturalWidth - side) / 2, 0, side, side, 5, 5, 42, 42);
  map.addImage(place.id, finished(g), { pixelRatio: SHARP });
  place.pictured = true;
}

// Which zooms the dots, roads and names of towns show at: all of them, or only from further out than a place that is open.
export function showUpTo(zoom = 24) {
  top = zoom;
  for (const id of AROUND) map.setLayerZoomRange(id, map.getLayer(id).minzoom, zoom);
}

export function loadPlaces() {
  return (listing ||= (async () => {
    const answer = await fetch('/places.geojson');
    if (!answer.ok) throw new Error(`places.geojson ${answer.status}`);
    places = (await answer.json()).features.map(({ id, geometry, properties }) => ({
      id,
      at: geometry.coordinates,
      modelled: 'json_url' in properties,
      kind: kindOf(properties.tags),
      ...properties,
    }));
    map.getSource('places').setData(chosen());
    const pictures = places.filter((p) => p.modelled).map(picture);
    Promise.allSettled(pictures).then(() => map.getSource('places').setData(chosen()));
  })().catch((error) => {
    listing = null; // so that it is tried again
    throw error;
  }));
}
export const placeOf = (id) => places.find((p) => p.id === id);

// The panel is in the page already at /places. On the page of a place, it comes from there the first time it is asked for.
function fill() {
  return (filling ||= (async () => {
    if (!$('filters')) {
      const answer = await fetch(EVERY);
      if (!answer.ok) throw new Error(`${EVERY} ${answer.status}`);
      const page = new DOMParser().parseFromString(await answer.text(), 'text/html');
      $('every').replaceChildren(...[...page.getElementById('every').childNodes].map((n) => document.importNode(n, true)));
    }
    form = $('filters');
    form.addEventListener('change', () => {
      popup?.remove();
      refresh();
      remember();
      goTo(bounds() || country());
    });
    for (const a of document.querySelectorAll('#every [data-place]')) a.onclick = (e) => follow(e, a.dataset.place);
  })().catch((error) => {
    filling = null;
    throw error;
  }));
}
// A link to a place opens it on this map, and still works in a new tab.
function follow(e, id) {
  if (e.metaKey || e.ctrlKey || e.shiftKey || e.altKey) return;
  e.preventDefault();
  enter(id);
}

let goTo; // moves the map to a camera
// Makes the panel say what the address does, and returns where the map should go for that, if anywhere.
export async function showPlaces(go) {
  goTo = go;
  // worker/index.js sends people here from /place with a ? or & at the end
  if (/[?&]$/.test(location.href)) history.replaceState(history.state, '', location.href.slice(0, -1));
  await Promise.all([fill(), loadPlaces()]);
  const asked = new URLSearchParams(location.search);
  for (const name of ['nation', 'organisation']) {
    form.elements[name].value = asked.get(name) || '';
    if (form.elements[name].selectedIndex < 0) form.elements[name].value = ''; // there isn't one like that
  }
  refresh();
  const one = placeOf(asked.get('place'));
  if (one) {
    show(one);
    return { center: one.at, zoom: 11 };
  }
  return narrowed() ? bounds() : null;
}
export function hidePlaces() {
  popup?.remove();
  // Everything is on the map again, whatever was chosen in the panel
  form?.reset();
  if (form) for (const menu of [form.elements.nation, form.elements.organisation]) menu.value = '';
  refresh();
}

const picked = (name) => form?.elements[name].value;
const narrowed = () => picked('nation') || picked('organisation');
const wanted = () =>
  places.filter(
    (p) =>
      (!picked('nation') || slugOf(p.country) === picked('nation')) &&
      (!picked('organisation') || p.organisations.includes(picked('organisation'))),
  );

const chosen = () => ({
  type: 'FeatureCollection',
  features: wanted().map(({ id, at, name, modelled, kind, pictured = false }) => ({
    type: 'Feature',
    geometry: { type: 'Point', coordinates: at },
    properties: { id, name, modelled, kind, pictured },
  })),
});
function refresh() {
  map.getSource('places').setData(chosen());
  if (!form) return;
  const shown = wanted(),
    ids = new Set(shown.map((p) => p.id));
  $('shown').textContent = `${shown.length.toLocaleString('en-GB')} ${shown.length === 1 ? 'place' : 'places'}`;
  const rows = [...document.querySelectorAll('#every [data-place]')];
  for (const a of rows) a.parentNode.hidden = !ids.has(a.dataset.place);
  $('in3d').hidden = !rows.some((a) => ids.has(a.dataset.place));
}
export const country = () => fitting(WHOLE);
function bounds() {
  const box = new ml.LngLatBounds();
  for (const p of wanted()) box.extend(p.at);
  return box.isEmpty() || !narrowed() ? null : fitting(box);
}
const MARGIN = { top: 32, right: 60, bottom: 56, left: 60 }; // for the picture of a place at the edge, and its name
function fitting(box) {
  const around = Object.fromEntries(Object.entries(room()).map(([side, covered]) => [side, covered + MARGIN[side]]));
  const { center, zoom } = map.cameraForBounds(box, {
    padding: around,
    absolutePadding: true,
    maxZoom: 11,
    bearing: 0,
    pitch: 0,
  });
  return { center, zoom };
}

// Keeps what is shown in the address, so that it can be sent to somebody.
function remember(place) {
  if (location.pathname !== EVERY) return;
  const said = { nation: picked('nation'), organisation: picked('organisation'), place },
    query = new URLSearchParams(Object.entries(said).filter(([, v]) => v));
  history.replaceState(null, '', query.size ? `?${query}` : EVERY);
}

// The place nearest to a point on the screen, with a little room for fingers. One with a model wins.
function under({ x, y }, room = 6) {
  if (map.getZoom() >= top) return null;
  const box = [
    [x - room, y - room],
    [x + room, y + room],
  ];
  const away = (f) => {
    const p = map.project(f.geometry.coordinates);
    return Math.hypot(p.x - x, p.y - y) - (f.properties.modelled ? 1000 : 0);
  };
  return map.queryRenderedFeatures(box, { layers: DOTS }).sort((a, b) => away(a) - away(b))[0];
}
// Returns whether there was a place there.
export function tapPlace(point) {
  const found = under(point, matchMedia('(pointer: coarse)').matches ? 16 : 6),
    place = found && placeOf(found.properties.id);
  if (place?.modelled) enter(place.id);
  else if (place) show(place);
  return !!place;
}

function show(place) {
  popup?.remove();
  const names = Object.entries(place.other_names || {}).flatMap(([lang, all]) => all.map((name) => [lang, name]));
  const name = el('a', { href: `/place/${place.id}`, textContent: place.name });
  if (place.modelled) name.onclick = (e) => follow(e, place.id);
  const words = el(
    'div',
    {},
    el('b', {}, name),
    ...names.map(([lang, textContent]) => el('p', { className: 'muted', lang, textContent })),
    el('p', { textContent: place.description }),
    el('p', { className: 'muted', textContent: place.operator.join(', ') }),
    ...(place.modelled ? [] : [el('p', { className: 'muted', textContent: 'No 3D model yet' })]),
  );
  popup = new ml.Popup({ offset: 12, maxWidth: '280px', closeButton: false, focusAfterOpen: false })
    .setLngLat(place.at)
    .setDOMContent(words)
    .addTo(map);
  remember(place.id);
  popup.on('close', () => remember());
}

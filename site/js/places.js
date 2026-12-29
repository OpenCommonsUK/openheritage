// Every place, as dots on the map, and the panel that lists them at /place. main.js has the map, and opens a place on it.
import * as ml from 'https://opencommons.uk/shared/maplibre-gl.mjs?v=6.21.0';

export const EVERY = '/place';
const BLUE = '#3b8beb',
  ORANGE = '#ff6a2b'; // a place with a model, as on the front page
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
const WHOLE = [
  [-8.7, 49.8],
  [2, 60.9],
];
const slugOf = (name) => name.toLowerCase().replaceAll(' ', '-');
const $ = (id) => document.getElementById(id);
const el = (tag, props, ...kids) => {
  const node = Object.assign(document.createElement(tag), props);
  node.append(...kids);
  return node;
};

let map, enter, popup, form, listing, filling;
let places = [],
  top = 24; // the zoom from which none of this shows, because the place itself does

// Puts the dots on the map. `opens` is called with the id of a place that has a model when somebody chooses it.
export function addPlaces(to, opens) {
  map = to;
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
    'former-fill',
  );
  map.addLayer({
    id: 'dots',
    type: 'circle',
    source: 'places',
    filter: ['!', modelled],
    paint: {
      'circle-color': BLUE,
      'circle-opacity': 0.9,
      'circle-radius': byZoom(5, 2.6, 12, 7),
      'circle-stroke-color': '#fff',
      'circle-stroke-width': byZoom(5, 0.5, 12, 1.5),
    },
  });
  map.addLayer({ ...named(0.7, 13), id: 'names', source: 'places', minzoom: 9, filter: ['!', modelled] });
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
      'circle-radius': byZoom(5, 8, 12, 11),
      'circle-stroke-color': '#fff',
      'circle-stroke-width': 2.5,
    },
  });
  map.addLayer({ ...named(0.9, 14, {}, 'Noto Sans Bold'), id: 'modelled-names', source: 'places', filter: modelled });
  let over = false;
  map.on('mousemove', (e) => {
    const now = !!under(e.point);
    if (now !== over) map.getCanvas().style.cursor = now ? 'pointer' : '';
    over = now;
  });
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
      ...properties,
    }));
    map.getSource('places').setData(chosen());
  })().catch((error) => {
    listing = null; // so that it is tried again
    throw error;
  }));
}
export const placeOf = (id) => places.find((p) => p.id === id);

// The panel is in the page already at /place. On the page of a place, it comes from there the first time it is asked for.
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
  features: wanted().map(({ id, at, name, modelled }) => ({
    type: 'Feature',
    geometry: { type: 'Point', coordinates: at },
    properties: { id, name, modelled },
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
export const country = () => fitting(WHOLE, 16);
function bounds() {
  const box = new ml.LngLatBounds();
  for (const p of wanted()) box.extend(p.at);
  return box.isEmpty() || !narrowed() ? null : fitting(box, 40);
}
function fitting(box, padding) {
  const { center, zoom } = map.cameraForBounds(box, { padding, maxZoom: 11, bearing: 0, pitch: 0 });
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

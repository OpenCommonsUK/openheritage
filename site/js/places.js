// The map of every place, at /places. The menus and the count are in the page already.
import * as ml from 'https://opencommons.uk/shared/maplibre-gl.mjs?v=6.21.0';

const form = document.getElementById('filters');
const { nation, organisation } = form.elements;
const slugOf = (name) => name.toLowerCase().replaceAll(' ', '-');
const el = (tag, props, ...kids) => {
  const node = Object.assign(document.createElement(tag), props);
  node.append(...kids);
  return node;
};
const small = matchMedia('(max-width: 760px)').matches;
const BLUE = '#1a5fb4',
  ORANGE = '#d9480f'; // a place with a model, as on the front page

const list = fetch('/places.geojson').then((answer) => {
  if (!answer.ok) throw new Error(`places.geojson ${answer.status}`);
  return answer.json();
});
const map = new ml.Map({
  container: 'map',
  style: 'https://maptiles.opencommons.uk/styles/positron',
  bounds: [
    [-8.7, 49.8],
    [2, 60.9],
  ],
  fitBoundsOptions: { padding: small ? { top: 90, bottom: 60, left: 8, right: 8 } : 24 },
  maxPitch: 0,
  clickTolerance: 8, // pixels. With the usual 3, a click that slips a little is taken as a drag and nothing opens
  dragRotate: false,
  attributionControl: { compact: false, customAttribution: 'Places: <a href="/sources">credits and licence</a>' },
});
map.touchZoomRotate.disableRotation();
map.addControl(new ml.NavigationControl({ showCompass: false }), 'top-right');
map.on('error', (e) => console.log('map:', e.error?.message || e));

let places, popup;
start().catch((error) => {
  console.log(error);
  document.getElementById('shown').textContent = 'The places could not be loaded. Reload the page to try again.';
});

async function start() {
  const [{ features }] = await Promise.all([list, new Promise((ready) => map.once('load', ready))]);
  places = features.map(({ id, geometry, properties }) => ({
    id,
    at: geometry.coordinates,
    modelled: 'json_url' in properties,
    ...properties,
  }));
  map.addSource('places', { type: 'geojson', data: chosen() });
  const modelled = ['get', 'modelled'];
  const size = (near, far) => ['interpolate', ['linear'], ['zoom'], 5, far, 12, near];
  const dot = { 'circle-stroke-color': '#fff', 'circle-opacity': 0.85 };
  const label = {
    type: 'symbol',
    source: 'places',
    layout: {
      'text-field': ['get', 'name'],
      'text-font': ['Noto Sans Regular'],
      'text-size': 13,
      'text-anchor': 'top',
      'text-offset': [0, 0.7],
      'text-max-width': 9,
    },
    paint: { 'text-color': '#0d3d6b', 'text-halo-color': '#fff', 'text-halo-width': 1.5 },
  };
  // The names of towns go over the dots, and countries need no names here.
  const labels = map.getStyle().layers.filter((l) => l.type === 'symbol');
  for (const { id } of labels) if (id.startsWith('label_country')) map.setLayoutProperty(id, 'visibility', 'none');
  const below = labels[0]?.id;
  map.addLayer(
    {
      id: 'dots',
      type: 'circle',
      source: 'places',
      filter: ['!', modelled],
      paint: { ...dot, 'circle-color': BLUE, 'circle-radius': size(7, 2.6), 'circle-stroke-width': size(1.5, 0.5) },
    },
    below,
  );
  map.addLayer({ ...label, id: 'names', minzoom: 9, filter: ['!', modelled] });
  map.addLayer({
    id: 'modelled',
    type: 'circle',
    source: 'places',
    filter: modelled,
    paint: { ...dot, 'circle-opacity': 1, 'circle-color': ORANGE, 'circle-radius': size(11, 8), 'circle-stroke-width': 2.5 },
  });
  map.addLayer({
    ...label,
    id: 'modelled-names',
    filter: modelled,
    layout: { ...label.layout, 'text-font': ['Noto Sans Bold'], 'text-size': 14, 'text-offset': [0, 0.9] },
    paint: { ...label.paint, 'text-color': '#8a2c06' },
  });
  form.addEventListener('change', () => {
    popup?.remove();
    map.getSource('places').setData(chosen());
    remember();
    fit(true);
  });
  map.on('click', tap);
  map.on('mousemove', (e) => (map.getCanvas().style.cursor = under(e.point) ? 'pointer' : ''));
  const asked = places.find((p) => p.id === new URLSearchParams(location.search).get('place'));
  if (asked) {
    map.jumpTo({ center: asked.at, zoom: 11 });
    show(asked);
  } else if (nation.value || organisation.value) fit(false);
}

const wanted = () =>
  places.filter(
    (p) =>
      (!nation.value || slugOf(p.country) === nation.value) &&
      (!organisation.value || p.organisations.includes(organisation.value)),
  );

function chosen() {
  const shown = wanted();
  document.getElementById('shown').textContent =
    `${shown.length.toLocaleString('en-GB')} ${shown.length === 1 ? 'place' : 'places'}`;
  return {
    type: 'FeatureCollection',
    features: shown.map(({ id, at, name, modelled }) => ({
      type: 'Feature',
      geometry: { type: 'Point', coordinates: at },
      properties: { id, name, modelled },
    })),
  };
}

function fit(animate) {
  const box = new ml.LngLatBounds();
  for (const p of wanted()) box.extend(p.at);
  if (box.isEmpty()) return;
  map.fitBounds(box, { padding: { top: 100, bottom: 50, left: 40, right: 50 }, maxZoom: 11, animate });
}

// Keeps what is shown in the address, so that it can be sent to somebody.
function remember(place) {
  const query = new URLSearchParams(
    Object.entries({ nation: nation.value, organisation: organisation.value, place }).filter(([, v]) => v),
  );
  history.replaceState(null, '', query.size ? `?${query}` : location.pathname);
}

// The place nearest to a point on the screen, with a little room for fingers. One with a model wins.
function under({ x, y }, room = 6) {
  const box = [
    [x - room, y - room],
    [x + room, y + room],
  ];
  const away = (f) => {
    const p = map.project(f.geometry.coordinates);
    return Math.hypot(p.x - x, p.y - y) - (f.properties.modelled ? 1000 : 0);
  };
  const layers = ['modelled', 'modelled-names', 'names', 'dots'];
  return map.queryRenderedFeatures(box, { layers }).sort((a, b) => away(a) - away(b))[0];
}

function tap(e) {
  const found = under(e.point, matchMedia('(pointer: coarse)').matches ? 16 : 6);
  if (found) show(places.find((p) => p.id === found.properties.id));
}

function show(place) {
  popup?.remove();
  const names = Object.entries(place.other_names || {}).flatMap(([lang, all]) => all.map((name) => [lang, name]));
  const words = el(
    'div',
    {},
    el('b', {}, el('a', { href: `/place/${place.id}`, textContent: place.name })),
    ...(place.modelled ? [' ', el('span', { className: 'badge', textContent: '3D model' })] : []),
    ...names.map(([lang, textContent]) => el('p', { className: 'muted', lang, textContent })),
    el('p', { textContent: place.description }),
    el('p', { className: 'muted', textContent: place.operator.join(', ') }),
  );
  popup = new ml.Popup({ offset: 12, maxWidth: '280px', closeButton: false, focusAfterOpen: false })
    .setLngLat(place.at)
    .setDOMContent(words)
    .addTo(map);
  remember(place.id);
  popup.on('close', () => remember());
}

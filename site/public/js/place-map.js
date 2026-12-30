// The small map on the page of a place that has no 3D model yet. The map's software is big, so it is only fetched when the map is
// about to be seen.
const MAPLIBRE = 'https://opencommons.uk/shared/maplibre-gl.mjs?v=6.21.0';

async function draw(el) {
  const { Map, Marker, NavigationControl } = await import(MAPLIBRE);
  const center = [+el.dataset.lng, +el.dataset.lat];
  const map = new Map({
    container: el,
    style: 'https://maptiles.opencommons.uk/styles/bright',
    center,
    zoom: +el.dataset.zoom,
    attributionControl: { compact: false },
    cooperativeGestures: true, // so that scrolling down the page doesn't get stuck in it
  });
  map.addControl(new NavigationControl({ showCompass: false }), 'top-right');
  if (!('noPin' in el.dataset)) new Marker({ color: '#1a5fb4' }).setLngLat(center).addTo(map);
}

const near = new IntersectionObserver(
  (seen) => {
    for (const { target, isIntersecting } of seen) {
      if (!isIntersecting) continue;
      near.unobserve(target);
      // Where a browser can't draw it, the page is as it would be without one
      draw(target).catch(() => (target.parentElement.hidden = true));
    }
  },
  { rootMargin: '300px' },
);
for (const el of document.querySelectorAll('[data-oc-map]')) near.observe(el);

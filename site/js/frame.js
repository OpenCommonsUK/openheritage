// Where things are: British National Grid metres (as surveyed) <-> flat web-mercator metres (as drawn) <-> longitude/latitude.
export const PLACE = decodeURIComponent(location.pathname.split('/')[2]); // openheritage.uk/place/clumber-park
// Set this to 'https://github.com/OpenCommonsUK/openheritage' when the repository is public, to show "Suggest a fix".
export const REPOSITORY = null;
// On openheritage.uk the built files come straight from R2 at files.openheritage.uk, which worker/index.js says in the page.
const { files, latest: told } = document.documentElement.dataset;
const HOME = new URL(`/place/${encodeURIComponent(PLACE)}/`, files || location.origin);
let latest = told && JSON.parse(told); // the folder that holds each kind of file, and its version, which is also in the page
export async function findLatest() {
  if (latest) return;
  const r = await fetch(new URL('latest.json', HOME));
  if (!r.ok) throw new Error(`latest.json ${r.status}`);
  latest = await r.json();
}
export function file(name) {
  const [, kind, rest] = name.match(/^(landscape|photo)\/(.+)/) || [, 'model', name];
  const version = latest.versions?.[kind]; // so that files kept from before a change are never mixed with newer ones
  return new URL(`${latest[kind]}/${rest}${version ? `?v=${version}` : ''}`, HOME).href;
}
export async function json(name) {
  const r = await fetch(file(name));
  if (!r.ok) throw new Error(`${name} ${r.status}`);
  return r.json();
}
export const F = {};
export function setFrame(f) {
  Object.assign(F, f);
}
const poly = (c, a, b) => c[0] * a + c[1] * b + c[2] * a * a + c[3] * a * b + c[4] * b * b;
export const toFlat = (x, y) => [poly(F.fu, x, y), poly(F.fv, x, y)]; // local grid metres -> flat metres
export const toGrid = (u, v) => [poly(F.bx, u, v), poly(F.by, u, v)]; // and back
export function flatToLngLat(u, v) {
  const mx = F.mx + u * F.scale,
    my = F.my - v * F.scale;
  return [mx * 360 - 180, (Math.atan(Math.sinh(Math.PI * (1 - 2 * my))) * 180) / Math.PI];
}
export function lngLatToFlat(lng, lat) {
  const mx = (lng + 180) / 360,
    s = Math.sin((lat * Math.PI) / 180),
    my = 0.5 - Math.log((1 + s) / (1 - s)) / (4 * Math.PI);
  return [(mx - F.mx) / F.scale, -(my - F.my) / F.scale];
}
export const gridToLngLat = (x, y) => flatToLngLat(...toFlat(x, y));
export async function pixels(url, opt = {}) {
  const r = await fetch(file(url));
  if (!r.ok) throw new Error(url + ' ' + r.status);
  const bmp = await createImageBitmap(await r.blob(), { premultiplyAlpha: 'none', colorSpaceConversion: 'none' });
  const c = new OffscreenCanvas(bmp.width, bmp.height),
    g = c.getContext('2d', { willReadFrequently: true });
  g.drawImage(bmp, 0, 0);
  return g.getImageData(0, 0, bmp.width, bmp.height);
}
export function unpack(b64, Type) {
  const s = atob(b64),
    a = new Uint8Array(s.length);
  for (let i = 0; i < s.length; i++) a[i] = s.charCodeAt(i);
  return new Type(a.buffer);
}

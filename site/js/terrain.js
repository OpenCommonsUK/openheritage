// Ground height anywhere: 2 m laser survey in the place, coarser radar heights around it and for the rest of the country.
import { F, toGrid, pixels } from './frame.js';
let est, wide, nat, ext;
function heights(img) {
  const n = img.width * img.height,
    a = new Float32Array(n),
    d = img.data;
  for (let i = 0; i < n; i++) a[i] = (d[i * 4] * 256 + d[i * 4 + 1]) / 10 - 50;
  return { a, w: img.width, h: img.height };
}
function bil(g, c, r) {
  c = Math.min(Math.max(c, 0), g.w - 1.001);
  r = Math.min(Math.max(r, 0), g.h - 1.001);
  const c0 = c | 0,
    r0 = r | 0,
    fc = c - c0,
    fr = r - r0,
    i = r0 * g.w + c0,
    a = g.a;
  return (a[i] * (1 - fc) + a[i + 1] * fc) * (1 - fr) + (a[i + g.w] * (1 - fc) + a[i + g.w + 1] * fc) * fr;
}
export async function loadTerrain(extent) {
  ext = [extent[0] - F.origin[0], extent[1] - F.origin[1], extent[2] - F.origin[0], extent[3] - F.origin[1]];
  [est, wide, nat] = (
    await Promise.all(
      ['landscape/ground.png', 'landscape/ground-around.png', 'landscape/ground-nation.png'].map((f) => pixels(f)),
    )
  ).map(heights);
}
export function elevGrid(x, y) {
  // local grid metres
  const e = Math.min(x - ext[0], ext[2] - x, y - ext[1], ext[3] - y);
  let h = 0;
  if (e > 0) h = bil(est, (x - ext[0]) / 2 - 0.5, (ext[3] - y) / 2 - 0.5);
  if (e > 150) return h;
  const w = bil(wide, (x - ext[0] + 17000) / 100 - 0.5, (ext[3] + 17000 - y) / 100 - 0.5);
  if (e <= 0) return w;
  const t = e / 150;
  return w + (h - w) * t;
}
export const elevFlat = (u, v) => elevGrid(...toGrid(u, v));
export function elevMerc(mx, my) {
  const u = (mx - F.mx) / F.scale,
    v = -(my - F.my) / F.scale;
  if (Math.abs(u) < 26000 && Math.abs(v) < 26000) {
    const [x, y] = toGrid(u, v),
      e = Math.min(x - ext[0] + 17000, ext[2] + 17000 - x, y - ext[1] + 17000, ext[3] + 17000 - y);
    if (e > 3000) return elevGrid(x, y);
    if (e > 0) {
      const t = e / 3000;
      return nation(mx, my) * (1 - t) + elevGrid(x, y) * t;
    }
  }
  return nation(mx, my);
}
const nation = (mx, my) => {
  const c = (mx * 128 - 60) * 128 - 0.5,
    r = (my * 128 - 36) * 128 - 0.5;
  return c < -1 || r < -1 || c > nat.w || r > nat.h ? 0 : bil(nat, c, r);
};
export async function demTile(z, x, y) {
  const n = 256,
    img = new ImageData(n, n),
    d = img.data,
    k = 1 / 2 ** z;
  for (let j = 0; j < n; j++)
    for (let i = 0; i < n; i++) {
      const h = elevMerc((x + (i + 0.5) / n) * k, (y + (j + 0.5) / n) * k) + 32768,
        p = (j * n + i) * 4,
        r = h >> 8;
      d[p] = r;
      d[p + 1] = h & 255;
      d[p + 2] = (h - Math.floor(h)) * 256;
      d[p + 3] = 255;
    }
  return createImageBitmap(img, { premultiplyAlpha: 'none', colorSpaceConversion: 'none' });
}

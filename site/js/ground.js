// The ground picture: our own tiles, tinted for the season with colour changes measured from four real satellite scenes.
import { F, toGrid, file, json } from './frame.js';
let have,
  ext,
  tints = {};
const cache = new Map();
export async function loadGround(extent) {
  ext = [extent[0] - F.origin[0], extent[1] - F.origin[1], extent[2] - F.origin[0], extent[3] - F.origin[1]];
  have = new Set(await json('landscape/tiles.json'));
}
async function bitmap(url) {
  const r = await fetch(file(url));
  if (!r.ok) throw new Error(url);
  return createImageBitmap(await r.blob());
}
async function tint(season) {
  return (tints[season] ||= Promise.all(['wide', 'near', 'floor'].map((k) => bitmap(`landscape/season/${season}_${k}.png`))));
}
function source(z, x, y) {
  // this tile, or the nearest coarser one that covers it
  for (let dz = 0; dz <= z; dz++) {
    const k = `${z - dz === 15 && z > 15 ? '15g' : z - dz}/${x >> dz}_${y >> dz}`;
    if (have.has(k))
      return {
        k: `${k.slice(0, k.indexOf('/'))}_${x >> (dz + 1)}_${y >> (dz + 1)}`,
        ox: (x >> dz) & 1,
        oy: (y >> dz) & 1,
        dz,
        fx: (x & ((1 << dz) - 1)) / (1 << dz),
        fy: (y & ((1 << dz) - 1)) / (1 << dz),
      };
  }
  return null;
}
function get(k) {
  if (cache.has(k)) {
    const v = cache.get(k);
    cache.delete(k);
    cache.set(k, v);
    return v;
  }
  const p = bitmap(`landscape/tiles/${k}.webp`);
  cache.set(k, p);
  p.catch(() => cache.delete(k));
  if (cache.size > 12) cache.delete(cache.keys().next().value);
  return p;
}
// Fine grain for close views: the satellite and laser pictures have nothing smaller than half a metre, so this only stops the ground looking like fog.
let grain;
function grainTile() {
  if (grain) return grain;
  const n = 512,
    c = new OffscreenCanvas(n, n),
    g = c.getContext('2d'),
    D = g.createImageData(n, n),
    f = new Float32Array(n * n);
  let s = 7;
  const r = () => (s = (s * 16807) % 2147483647) / 2147483647;
  for (const [step, amp] of [
    [1, 0.32],
    [2, 0.3],
    [5, 0.26],
    [16, 0.2],
    [64, 0.16],
  ]) {
    const m = Math.round(n / step),
      q = Float32Array.from({ length: m * m }, r);
    for (let y = 0; y < n; y++)
      for (let x = 0; x < n; x++) {
        const u = (x / n) * m,
          v = (y / n) * m,
          a = u | 0,
          b = v | 0,
          p = u - a,
          t = v - b,
          A = q[b * m + a],
          B = q[b * m + ((a + 1) % m)],
          C = q[((b + 1) % m) * m + a],
          E = q[((b + 1) % m) * m + ((a + 1) % m)];
        f[y * n + x] += amp * ((A + (B - A) * p) * (1 - t) + (C + (E - C) * p) * t - 0.5);
      }
  }
  for (let i = 0; i < f.length; i++) {
    const v = 128 + f[i] * 330;
    D.data[i * 4] = v * 1.02;
    D.data[i * 4 + 1] = v;
    D.data[i * 4 + 2] = v * 0.9;
    D.data[i * 4 + 3] = 255;
  }
  g.putImageData(D, 0, 0);
  return (grain = c);
}
const SOFT = Float32Array.from({ length: 700 }, (_, v) => (v < 118 ? 1 : (118 + 74 * (1 - Math.exp(-(v - 118) / 74))) / v)); // pale ground rolls off instead of burning out
const NEUTRAL = Math.round(Math.sqrt(1 / 2.4) * 255);
export async function groundTile(z, x, y, season) {
  if (z < 5) {
    // whole-country view on phones: four tiles in one
    const c = new OffscreenCanvas(1024, 1024),
      g = c.getContext('2d'),
      q = await Promise.all([0, 1, 2, 3].map((i) => groundTile(z + 1, x * 2 + (i & 1), y * 2 + (i >> 1), season)));
    if (!q.some(Boolean)) return null;
    g.fillStyle = '#102c3a';
    g.fillRect(0, 0, 1024, 1024);
    q.forEach((b, i) => b && g.drawImage(b, (i & 1) * 512, (i >> 1) * 512, 512, 512));
    return createImageBitmap(c);
  }
  const s = source(z, x, y);
  if (!s) return null;
  const im = await get(s.k),
    px = s.dz && z < 16 ? 512 : 1024,
    c = new OffscreenCanvas(px, px),
    g = c.getContext('2d', { willReadFrequently: season !== 'summer' }),
    T = im.width / 2,
    w = T / (1 << s.dz);
  g.imageSmoothingQuality = 'high';
  g.drawImage(im, (s.ox + s.fx) * T, (s.oy + s.fy) * T, w, w, 0, 0, px, px);
  if (season !== 'base' && z >= 8) {
    const [wd, nr, fl] = await tint(season),
      n = 128,
      t = new OffscreenCanvas(n, n),
      q = t.getContext('2d', { willReadFrequently: true });
    q.fillStyle = `rgb(${NEUTRAL},${NEUTRAL},${NEUTRAL})`;
    q.fillRect(0, 0, n, n);
    const at = (i, j) => {
      const k = 1 / 2 ** z,
        u = ((x + i) * k - F.mx) / F.scale,
        v = -((y + j) * k - F.my) / F.scale;
      return toGrid(u, v);
    };
    const o = at(0, 0),
      a = at(1, 0),
      b = at(0, 1);
    const lay = (img, box) => {
      // grid-aligned tint image laid onto this tile
      const sx = img.width / (box[2] - box[0]),
        sy = img.height / (box[3] - box[1]),
        I = (p) => [(p[0] - box[0]) * sx, (box[3] - p[1]) * sy],
        O = I(o),
        A = I(a),
        B = I(b);
      const m = new DOMMatrix([(A[0] - O[0]) / n, (A[1] - O[1]) / n, (B[0] - O[0]) / n, (B[1] - O[1]) / n, O[0], O[1]]).inverse();
      q.setTransform(m);
      q.drawImage(img, 0, 0);
      q.resetTransform();
    };
    lay(wd, [ext[0] - 17000, ext[1] - 17000, ext[2] + 17000, ext[3] + 17000]);
    lay(z > 15 ? fl : nr, ext);
    const u = new OffscreenCanvas(px, px),
      h = u.getContext('2d', { willReadFrequently: true });
    h.imageSmoothingQuality = 'high';
    h.drawImage(t, 0, 0, px, px);
    const D = g.getImageData(0, 0, px, px),
      d = D.data,
      r = h.getImageData(0, 0, px, px).data,
      K = 2.4 / 65025;
    for (let i = 0; i < d.length; i += 4) {
      const a = d[i] * r[i] * r[i] * K,
        b = d[i + 1] * r[i + 1] * r[i + 1] * K,
        e = d[i + 2] * r[i + 2] * r[i + 2] * K,
        k = z > 12 ? SOFT[Math.min(699, Math.max(a, b, e) | 0)] : 1;
      d[i] = a * k;
      d[i + 1] = b * k;
      d[i + 2] = e * k;
    }
    g.putImageData(D, 0, 0);
  }
  if (z >= 16) {
    const q = grainTile(),
      m = (px / (1 << Math.max(0, 18 - z))) * 1;
    g.globalCompositeOperation = 'soft-light';
    g.globalAlpha = z >= 18 ? 0.62 : z === 17 ? 0.5 : 0.3;
    for (let j = 0; j < px; j += m) for (let i = 0; i < px; i += m) g.drawImage(q, i, j, m, m);
  }
  return createImageBitmap(c);
}

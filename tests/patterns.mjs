// Paints a pattern as each of the first materials in a place, for test_patterns.py. A browser refuses a circle that is smaller
// than nothing, and then the whole map stops, so this canvas does too. With `solid` it also refuses a pattern of boards that leaves
// part of the wall unpainted, because the map shows a hole there. The numbers are random, but the same for each position.
import { surfaces } from '../site/public/js/paint.js';

const [name, positions, solid] = process.argv.slice(2);
const refuse = (...sizes) => {
  if (sizes.some((size) => size < 0)) throw new RangeError(`${name} has a circle smaller than nothing: ${sizes}`);
};
const SIZE = 512; // what every pattern is drawn at
const painted = new Uint8Array(SIZE * SIZE);
const known = {
  ellipse: (x, y, wide, high) => refuse(wide, high),
  arc: (x, y, r) => refuse(r),
  clearRect: () => painted.fill(0),
  fillRect: (x, y, wide, high) => {
    for (let row = Math.ceil(y); row < Math.min(y + high, SIZE); row++) painted.fill(1, row * SIZE + Math.ceil(x), row * SIZE + Math.min(Math.ceil(x + wide), SIZE));
  },
  getImageData: (x, y, wide, high) => ({ data: new Uint8ClampedArray(wide * high * 4) }),
};
globalThis.OffscreenCanvas = class {
  getContext = () => new Proxy({ ...known }, { get: (has, what) => has[what] ?? (() => {}) });
};
surfaces(Array(+positions).fill(name), 8);
if (solid && painted.includes(0)) throw new Error(`${name} leaves part of the wall unpainted`);

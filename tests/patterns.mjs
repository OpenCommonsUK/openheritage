// Paints a pattern as each of the first materials in a place, for test_patterns.py. A browser refuses a circle that is smaller
// than nothing, and then the whole map stops, so this canvas does too. The numbers are random, but the same for each position.
import { surfaces } from '../site/public/js/paint.js';

const [name, positions] = process.argv.slice(2);
const refuse = (...sizes) => {
  if (sizes.some((size) => size < 0)) throw new RangeError(`${name} has a circle smaller than nothing: ${sizes}`);
};
const known = {
  ellipse: (x, y, wide, high) => refuse(wide, high),
  arc: (x, y, r) => refuse(r),
  getImageData: (x, y, wide, high) => ({ data: new Uint8ClampedArray(wide * high * 4) }),
};
globalThis.OffscreenCanvas = class {
  getContext = () => new Proxy({ ...known }, { get: (has, what) => has[what] ?? (() => {}) });
};
surfaces(Array(+positions).fill(name), 8);

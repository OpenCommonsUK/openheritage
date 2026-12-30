// Gives broadleaved trees their looks, for test_broadleaves.py. Prints what each tree has afterwards, by its number.
import { LOOKS, varied } from '../site/public/js/broadleaves.js';

const J = { n: 45, cols: 100, step: 0.1, kinds: ['broadleaf', 'oak'], forms: ['round', 'spreading'] },
  trees = Array.from({ length: J.n }, (_, i) => i),
  close = (i) => i >= 5, // the first five stand alone, and the rest are a wood
  each = {
    number: Uint16Array.from(trees),
    x: Uint16Array.from(trees, (i) => (close(i) ? 5000 + (i % 8) * 30 : i * 800)),
    y: Uint16Array.from(trees, (i) => (close(i) ? 5000 + Math.floor(i / 8) * 30 : 0)),
    h: Uint16Array.from(trees, (i) => (i === 0 ? 5 : 16) * 20),
    r: Uint16Array.from(trees, () => 6 * 40),
    kind: Uint8Array.from(trees, (i) => +(i === 4)),
    look: new Uint8Array(J.n),
  },
  runs = varied(J, each, Int32Array.of(7, 1, 0, 5, 9, 2, 5, 40), J.kinds.length),
  found = [];
for (let i = 0; i < runs.length; i += 4)
  for (let k = runs[i + 2]; k < runs[i + 2] + runs[i + 3]; k++) {
    const look = LOOKS[each.look[k] - J.kinds.length];
    found[each.number[k]] = {
      cell: runs[i],
      form: J.forms[Math.floor(runs[i + 1] / 3)],
      variant: runs[i + 1] % 3,
      kind: J.kinds[each.kind[k]],
      look: look ? look.form : null,
      colour: look ? look.colours.summer : null,
      high: each.h[k] / 20,
    };
  }
console.log(JSON.stringify(found));

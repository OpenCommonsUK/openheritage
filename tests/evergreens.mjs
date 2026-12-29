// Gives evergreens their shapes, for test_drawing.py. Prints the form of each plant and the runs that say it, in a short list.
import { reshape } from '../site/public/js/evergreens.js';

const J = { cols: 100, kinds: ['conifer', 'scots-pine', 'oak'], forms: ['round', 'pine'] },
  each = {
    kind: Uint8Array.of(0, 1, 0, 0, 0, 2),
    h: Uint16Array.of(100, 400, 400, 100, 400, 400), // in twentieths of a metre
    x: Uint16Array.of(0, 1, 2, 3, 4, 5),
  },
  // Square 7 has a recorded pine in it, and square 88, far away, hasn't. The last run is an oak
  runs = reshape(J, each, Int32Array.of(7, 5, 0, 3, 88, 4, 3, 2, 88, 1, 5, 1)),
  found = {};
for (let i = 0; i < runs.length; i += 4)
  for (let k = runs[i + 2]; k < runs[i + 2] + runs[i + 3]; k++)
    found[each.x[k]] = [runs[i], J.forms[Math.floor(runs[i + 1] / 3)], runs[i + 1] % 3, each.h[k], J.kinds[each.kind[k]]];
console.log(JSON.stringify(found));

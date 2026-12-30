// Evergreens whose kind nobody has recorded, and the shapes they are drawn with.
const TALL = 12, // metres
  PINES = ['scots-pine', 'corsican-pine'];
// Landscapes give every evergreen whose kind isn't recorded the form of a pine, which has a flat head on a long bare trunk.
// Few of them are pines, so here they get fuller shapes, except for tall ones with recorded pines round them. A run is plants
// of one form, so each such run is sorted by its new forms and split. Returns the new runs.
export function reshape(J, each, runs) {
  const pine = J.forms.indexOf('pine'),
    unknown = J.kinds.indexOf('conifer'),
    pines = PINES.map((id) => J.kinds.indexOf(id)).filter((k) => k >= 0),
    all = Array.from({ length: runs.length / 4 }, (_, i) => runs.subarray(i * 4, i * 4 + 4));
  if (pine < 0 || unknown < 0) return runs;
  const number = (form) => (J.forms.includes(form) ? J.forms.indexOf(form) : J.forms.push(form) - 1),
    evergreen = number('evergreen'),
    fir = number('fir'),
    { kind, h } = each,
    among = new Set(); // squares with recorded pines in them, and those beside
  for (const [cell, , from, many] of all)
    if (kind.subarray(from, from + many).some((k) => pines.includes(k)))
      for (const up of [-J.cols, 0, J.cols]) for (const across of [-1, 0, 1]) among.add(cell + up + across);
  const out = [];
  for (const [cell, shape, from, many] of all) {
    if (Math.floor(shape / 3) !== pine) {
      out.push(cell, shape, from, many);
      continue;
    }
    const groups = new Map([pine, evergreen, fir].map((form) => [form, []]));
    for (let k = from; k < from + many; k++) {
      const tall = h[k] / 20 >= TALL;
      groups.get(kind[k] !== unknown || (tall && among.has(cell)) ? pine : tall ? fir : evergreen).push(k);
    }
    const order = [...groups.values()].flat();
    for (const a of Object.values(each))
      a.set(
        order.map((k) => a[k]),
        from,
      );
    let at = from;
    for (const [form, { length }] of groups) {
      if (length) out.push(cell, form * 3 + (shape % 3), at, length);
      at += length;
    }
  }
  return Int32Array.from(out);
}

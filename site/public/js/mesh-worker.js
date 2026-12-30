// Gets a place's buildings ready to draw, away from the page. built.js starts this.
import { setFrame } from './flat.js';
import { mesh } from './mesh.js';

onmessage = ({ data: { frame, J, data, scale } }) => {
  try {
    setFrame(frame);
    const answer = mesh(J, data, scale),
      { index, pos, uv, look, feature, sets } = answer;
    const lists = [index, pos, uv, look, feature, ...Object.values(sets).flat()];
    postMessage({ answer }, [...new Set(lists.map((list) => list.buffer))]); // handed over, not copied
  } catch (e) {
    postMessage({ error: e.message });
  }
};

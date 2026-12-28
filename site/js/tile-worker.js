// Makes the ground pictures or the hills, away from the page. tiles.js starts these and says what to make.
import { setFrame } from './flat.js';
import { loadGround, groundTile } from './ground.js';
import { readTerrain, setTerrain, demTile } from './terrain.js';

let ready;
const start = {
  async ground({ frame, extent, folder, packs }) {
    setFrame(frame);
    await loadGround(extent, (name) => folder.replace('*', name), packs);
    return { tell: null };
  },
  // The page needs the same heights, but not the nation's, which are only for the map's hills.
  async hills({ frame, extent, folder }) {
    setFrame(frame);
    const grids = await readTerrain(
      ['ground.png', 'ground-around.png', 'ground-nation.png'].map((name) => folder.replace('*', name)),
    );
    setTerrain(extent, grids);
    return { tell: grids.slice(0, 2) };
  },
};
const make = { ground: groundTile, hills: demTile };
onmessage = async ({ data: { id, kind, setup, tile } }) => {
  try {
    if (setup) return postMessage({ id, answer: (await (ready = start[kind](setup))).tell });
    await ready;
    const answer = await make[kind](...tile);
    postMessage({ id, answer }, answer ? [answer] : []);
  } catch (e) {
    postMessage({ id, error: e.message });
  }
};

// The map's own tiles. tile-worker.js makes them, so that the page can carry on drawing in the meantime.
import { F, file } from './frame.js';
import { setTerrain } from './terrain.js';

const AT_ONCE = 2; // jobs each worker is given, so that it has one to do while the other's files arrive
const PACKS = 12; // pictures of four tiles kept ready, shared out between the workers

function hire(kind, setup) {
  const worker = new Worker(new URL('./tile-worker.js', import.meta.url), { type: 'module' }),
    waiting = [],
    busy = new Map();
  let last = 0;
  const next = () => {
    while (busy.size < AT_ONCE && waiting.length) {
      const job = waiting.shift();
      busy.set(++last, job);
      worker.postMessage({ id: last, kind, ...job.what });
    }
  };
  worker.onmessage = ({ data: { id, answer, error } }) => {
    const job = busy.get(id);
    busy.delete(id);
    if (error) job.no(new Error(error));
    else job.yes(answer);
    next();
  };
  worker.onerror = (e) => {
    // it could not start, or it stopped
    for (const job of [...busy.values(), ...waiting.splice(0)]) job.no(new Error(e.message || 'The tile worker stopped'));
    busy.clear();
  };
  // A tile that has gone out of view before its turn is never made.
  const ask = (what, signal) =>
    new Promise((yes, no) => {
      if (signal?.aborted) return no(signal.reason);
      const job = { what, yes, no };
      waiting.push(job);
      signal?.addEventListener('abort', () => {
        const i = waiting.indexOf(job);
        if (i < 0) return;
        waiting.splice(i, 1);
        no(signal.reason);
      });
      next();
    });
  return { ask, started: ask({ setup }) };
}

let painters, surveyor;
export async function startTiles(extent, phone) {
  const n = phone ? 2 : Math.min(3, Math.max(1, (navigator.hardwareConcurrency || 2) - 1)),
    setup = { frame: { ...F }, extent, folder: file('landscape/*') };
  surveyor = hire('hills', setup);
  painters = Array.from({ length: n }, () => hire('ground', { ...setup, packs: Math.ceil(PACKS / n) }));
  const [heights] = await Promise.all([surveyor, ...painters].map((w) => w.started));
  setTerrain(extent, heights);
}
// Four neighbouring tiles come from one picture, so the same worker makes them.
export const groundTile = (z, x, y, season, signal) =>
  painters[((x >> 1) + (y >> 1)) % painters.length].ask({ tile: [z, x, y, season] }, signal);
export const hillTile = (z, x, y, signal) => surveyor.ask({ tile: [z, x, y] }, signal);

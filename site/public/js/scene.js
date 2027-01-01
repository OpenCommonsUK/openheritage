// The 3D layer: shares MapLibre's canvas, depth and camera, so buildings, trees and water sit properly in the map.
import * as THREE from '../lib/three.js';
import { F, toFlat, lngLatToFlat, json } from './frame.js';
import { elevFlat } from './terrain.js';
import { U, GLSL } from './light.js';
import { loadBuilt, castShadows, dropShadows } from './built.js';
import { runClocks } from './clocks.js';
import { loadPlants } from './plants.js';
import { loadGrass } from './grass.js';
import { loadRocks } from './rocks.js';
import { loadCliffs } from './cliffs.js';
import { loadWater } from './water.js';
import { seen } from './streets.js';
export const scene = new THREE.Scene(),
  camera = new THREE.Camera();
export const view = { eye: [0, 0, 1e5], M: new THREE.Matrix4(), I: new THREE.Matrix4(), w: 1, h: 1, ready: false, top: 24 };
let renderer,
  map,
  built,
  plants,
  rocks,
  cliffs,
  grass,
  stopClocks,
  last = '',
  shadowSize = 2048,
  rehearsed; // called after everything has been drawn once
export async function loadScene(opt, place, step) {
  shadowSize = opt.shadow || 2048;
  const az = (place.sun.azimuth * Math.PI) / 180,
    al = (place.sun.altitude * Math.PI) / 180;
  U.uSun.value.set(Math.sin(az) * Math.cos(al), Math.cos(az) * Math.cos(al), Math.sin(al)).normalize();
  const water = await loadWater();
  scene.add(water);
  step();
  built = await loadBuilt(opt.texture);
  scene.add(built.group);
  stopClocks = runClocks(built, () => map.triggerRepaint());
  step();
  if (place.rocks?.includes('cliff')) {
    cliffs = await loadCliffs();
    scene.add(cliffs.group);
  }
  if (place.rocks?.includes('columns')) {
    rocks = await loadRocks(opt);
    scene.add(rocks.group);
  }
  plants = await loadPlants(opt, place.plants);
  scene.add(plants.group);
  step();
  if (opt.grass) {
    grass = loadGrass(built, opt.grass);
    grass.ready = () => map.triggerRepaint();
    scene.add(grass.group);
  }
  // Draw it all once while the place is still loading, and the map may be far away. The graphics card has a lot to get ready
  // the first time, and the map would stop for that just as it arrives, or as somebody first moves it.
  plants.rehearse();
  await new Promise((done) => {
    rehearsed = done;
    view.ready = true;
    map.triggerRepaint();
  });
  return { built, plants, rocks, water, grass };
}
// Takes everything out again, and frees what it used of the graphics card, so that another place can come.
export function unloadScene() {
  view.ready = false;
  stopClocks?.();
  dropShadows();
  grass?.drop();
  for (const group of [...scene.children]) {
    scene.remove(group);
    group.traverse((mesh) => {
      mesh.geometry?.dispose();
      for (const { value } of Object.values(mesh.material?.uniforms || {})) if (value?.isTexture) value.dispose();
      mesh.material?.dispose();
      if (mesh.isInstancedMesh) mesh.dispose();
    });
  }
  built = plants = rocks = cliffs = grass = rehearsed = stopClocks = null;
  last = '';
  fade(1);
}
// Fade the far ground about as much as the trees and buildings on it. MapLibre fades it from a point between the ground that the
// camera looks at, at 0, and the furthest that it draws, at 1, where it is all white. From near the ground that can be only 5 km
// off, and hills there would be white with dark trees on them. So it starts at 6 km, and close to the furthest until that is 14.
const CLEAR = 6000,
  HAZY = 14000;
let clearTo = 1;
function clear({ farZ, fov }) {
  const metre = F.scale * 512 * 2 ** map.getZoom(), // in pixels
    away = view.h / 2 / Math.tan(fov / 2) / metre,
    near = Math.max(away / 2, away + map.getCenterElevation() / Math.cos((map.getPitch() * Math.PI) / 180)),
    far = farZ / metre,
    much = Math.min(1, Math.max(0, (far - CLEAR) / (HAZY - CLEAR))),
    from = Math.max(far - (far - CLEAR) * much, 3 * near),
    to = from > 0 && from < far ? (far * (from - near)) / ((far - near) * from) : 1;
  if (Math.abs(to - clearTo) > 0.03 * (1 - Math.min(to, clearTo))) fade(to);
}
function fade(to) {
  if (to === clearTo) return;
  clearTo = to;
  map.setSky({ ...map.getSky(), 'fog-ground-blend': Math.min(1, Math.max(0, to)) });
}
// The map makes heights from a slightly smaller earth than it does distances. With one scale for both, everything stood a
// thousandth of its height above the sea too low: 11 cm at Stonehenge, and most of a metre on the Mournes.
const ROUND = 2 * Math.PI * 6371008.8; // MapLibre's figure, in metres
export const layer = {
  id: 'models',
  type: 'custom',
  renderingMode: '3d',
  onAdd(m, gl) {
    map = m;
    renderer = new THREE.WebGLRenderer({ canvas: m.getCanvas(), context: gl, antialias: true });
    renderer.autoClear = false;
    renderer.outputColorSpace = THREE.LinearSRGBColorSpace;
    renderer.toneMapping = THREE.NoToneMapping;
  },
  render(gl, args) {
    const S = F.scale,
      high = 1 / (ROUND * Math.cos((map.getCenter().lat * Math.PI) / 180)), // what a metre of height is, as for the ground
      m = new THREE.Matrix4()
        .fromArray(args.defaultProjectionData.mainMatrix)
        .multiply(new THREE.Matrix4().set(S, 0, 0, F.mx, 0, -S, 0, F.my, 0, 0, high, 0, 0, 0, 0, 1));
    view.M.copy(m);
    view.I.copy(m).invert();
    const q = new THREE.Vector4(0, 0, 1, 0).applyMatrix4(view.I);
    view.eye = [q.x / q.w, q.y / q.w, q.z / q.w];
    view.w = map.getCanvas().clientWidth;
    view.h = map.getCanvas().clientHeight;
    if (!view.ready || (map.getZoom() < 11.5 && !rehearsed)) return;
    U.uEye.value.set(...view.eye);
    U.uWater.value = 1 - seen(map.getZoom(), view.top);
    clear(args);
    camera.projectionMatrix.copy(m);
    camera.projectionMatrixInverse.copy(view.I);
    const key =
      view.eye.map((v) => v.toFixed(2)).join() +
      m.elements
        .slice(0, 8)
        .map((v) => v.toFixed(3))
        .join() +
      plants.visible;
    if ((key !== last || plants.changed) && !rehearsed) {
      last = key;
      plants.changed = false;
      const e = m.elements,
        row = (i) => [e[i], e[4 + i], e[8 + i], e[12 + i]],
        w = row(3),
        P = [
          [1, 0],
          [-1, 0],
          [1, 1],
          [-1, 1],
        ].map(([s, a]) => {
          const r = row(a),
            v = w.map((x, i) => x + s * r[i]),
            l = Math.hypot(v[0], v[1], v[2]);
          return v.map((x) => x / l);
        });
      plants.group.visible = plants.visible;
      if (plants.visible) plants.update(P, view.eye);
      cliffs?.update(P);
      if (rocks?.update(P, view.eye)) {
        last = ''; // there is more to make
        map.triggerRepaint();
      }
    }
    const c = map.getCenter(),
      at = lngLatToFlat(c.lng, c.lat);
    renderer.resetState();
    castShadows(renderer, [at[0], at[1], elevFlat(at[0], at[1])], shadowSize, view.eye[2], rocks?.casters);
    if (grass && !rehearsed) {
      const f = rayAt(view.w / 2, view.h / 2).d,
        l = Math.hypot(f[0], f[1]) || 1;
      grass.update(renderer, view.eye, [f[0] / l, f[1] / l]);
    }
    renderer.render(scene, camera);
    renderer.resetState();
    rehearsed?.();
    rehearsed = null;
  },
};
export function screenOf(u, v, z) {
  const q = new THREE.Vector4(u, v, z, 1).applyMatrix4(view.M);
  return q.w <= 0 ? null : [((q.x / q.w) * 0.5 + 0.5) * view.w, (0.5 - (q.y / q.w) * 0.5) * view.h, q.w];
}
export function rayAt(px, py) {
  const x = (px / view.w) * 2 - 1,
    y = 1 - (py / view.h) * 2,
    f = new THREE.Vector4(x, y, 0.5, 1).applyMatrix4(view.I),
    o = view.eye,
    d = [f.x / f.w - o[0], f.y / f.w - o[1], f.z / f.w - o[2]],
    l = Math.hypot(...d);
  return { o, d: d.map((v) => v / l) };
}
export function groundHit(ray, max = 20000, lowest = 0) {
  let a = 0,
    step = 4;
  for (let t = 0; t < max; t += step) {
    const z = ray.o[2] + ray.d[2] * t - Math.max(elevFlat(ray.o[0] + ray.d[0] * t, ray.o[1] + ray.d[1] * t), lowest);
    if (z < 0) {
      let b = t;
      for (let i = 0; i < 14; i++) {
        const m = (a + b) / 2;
        ray.o[2] + ray.d[2] * m - elevFlat(ray.o[0] + ray.d[0] * m, ray.o[1] + ray.d[1] * m) < 0 ? (b = m) : (a = m);
      }
      return { t: b, at: [ray.o[0] + ray.d[0] * b, ray.o[1] + ray.d[1] * b] };
    }
    a = t;
    step = Math.max(1.5, z * 0.35);
  }
  return null;
}
export const seasonFade = (t) => {
  U.uMix.value = t;
  map?.triggerRepaint();
};
export const snowFade = (t) => {
  U.uSnow.value = t;
  map?.triggerRepaint();
};
export const deepSnow = (is) => (U.uDeepSnow.value = +is);
export const seasonFrom = (a, b) => {
  U.uS0.value = a;
  U.uS1.value = b;
  U.uMix.value = 0;
};

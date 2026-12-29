// The 3D layer: shares MapLibre's canvas, depth and camera, so buildings, trees and water sit properly in the map.
import * as THREE from '../lib/three.js';
import { F, toFlat, lngLatToFlat, json } from './frame.js';
import { elevFlat } from './terrain.js';
import { U, GLSL } from './light.js';
import { loadBuilt, castShadows, dropShadows } from './built.js';
import { loadPlants } from './plants.js';
import { loadRocks } from './rocks.js';
import { loadCliffs } from './cliffs.js';
import { loadWater } from './water.js';
export const scene = new THREE.Scene(),
  camera = new THREE.Camera();
export const view = { eye: [0, 0, 1e5], M: new THREE.Matrix4(), I: new THREE.Matrix4(), w: 1, h: 1, ready: false };
let renderer,
  map,
  built,
  plants,
  rocks,
  cliffs,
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
  // Draw it all once while the map is still far away. The graphics card has a lot to get ready the first time, and
  // the map would stop for that just as it arrives.
  plants.rehearse();
  await new Promise((done) => {
    rehearsed = done;
    view.ready = true;
    map.triggerRepaint();
  });
  return { built, plants, rocks, water };
}
// Takes everything out again, and frees what it used of the graphics card, so that another place can come.
export function unloadScene() {
  view.ready = false;
  dropShadows();
  for (const group of [...scene.children]) {
    scene.remove(group);
    group.traverse((mesh) => {
      mesh.geometry?.dispose();
      for (const { value } of Object.values(mesh.material?.uniforms || {})) if (value?.isTexture) value.dispose();
      mesh.material?.dispose();
      if (mesh.isInstancedMesh) mesh.dispose();
    });
  }
  built = plants = rocks = cliffs = rehearsed = null;
  last = '';
}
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
      m = new THREE.Matrix4()
        .fromArray(args.defaultProjectionData.mainMatrix)
        .multiply(new THREE.Matrix4().set(S, 0, 0, F.mx, 0, -S, 0, F.my, 0, 0, S, 0, 0, 0, 0, 1));
    view.M.copy(m);
    view.I.copy(m).invert();
    const q = new THREE.Vector4(0, 0, 1, 0).applyMatrix4(view.I);
    view.eye = [q.x / q.w, q.y / q.w, q.z / q.w];
    view.w = map.getCanvas().clientWidth;
    view.h = map.getCanvas().clientHeight;
    if (!view.ready || (map.getZoom() < 11.5 && !rehearsed)) return;
    U.uEye.value.set(...view.eye);
    camera.projectionMatrix.copy(m);
    camera.projectionMatrixInverse.copy(view.I);
    const key =
      view.eye.map((v) => v.toFixed(1)).join() +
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
export function groundHit(ray, max = 20000) {
  let a = 0,
    step = 4;
  for (let t = 0; t < max; t += step) {
    const z = ray.o[2] + ray.d[2] * t - Math.max(elevFlat(ray.o[0] + ray.d[0] * t, ray.o[1] + ray.d[1] * t), 0);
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
export const seasonFrom = (a, b) => {
  U.uS0.value = a;
  U.uS1.value = b;
  U.uMix.value = 0;
};

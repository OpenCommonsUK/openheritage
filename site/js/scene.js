// The 3D layer: shares MapLibre's canvas, depth and camera, so buildings, trees and water sit properly in the map.
import * as THREE from '../lib/three.js';
import { F, toFlat, lngLatToFlat, json } from './frame.js';
import { elevFlat } from './terrain.js';
import { U, GLSL } from './light.js';
import { loadBuilt, castShadows } from './built.js';
import { loadPlants } from './plants.js';
import { loadRocks } from './rocks.js';
export const scene = new THREE.Scene(),
  camera = new THREE.Camera();
export const view = { eye: [0, 0, 1e5], M: new THREE.Matrix4(), I: new THREE.Matrix4(), w: 1, h: 1, ready: false };
let renderer,
  map,
  built,
  plants,
  rocks,
  last = '',
  shadowSize = 2048,
  rehearsed; // called after everything has been drawn once
export async function loadScene(opt, place, step) {
  shadowSize = opt.shadow || 2048;
  const az = (place.sun.azimuth * Math.PI) / 180,
    al = (place.sun.altitude * Math.PI) / 180;
  U.uSun.value.set(Math.sin(az) * Math.cos(al), Math.cos(az) * Math.cos(al), Math.sin(al)).normalize();
  const lake = await json('landscape/water.json'),
    g = new THREE.BufferGeometry(),
    p = new Float32Array((lake.v.length / 2) * 3);
  for (let i = 0; i < lake.v.length / 2; i++) {
    const [u, v] = toFlat(lake.v[i * 2], lake.v[i * 2 + 1]);
    p[i * 3] = u;
    p[i * 3 + 1] = v;
    p[i * 3 + 2] = lake.level;
  }
  g.setAttribute('position', new THREE.BufferAttribute(p, 3));
  g.setIndex(lake.i);
  const water = new THREE.Mesh(
    g,
    new THREE.ShaderMaterial({
      glslVersion: THREE.GLSL3,
      transparent: true,
      depthWrite: false,
      side: THREE.DoubleSide,
      uniforms: { ...U },
      vertexShader: 'out vec3 vP; void main(){ vP=position; gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.); }',
      fragmentShader: `precision highp float; in vec3 vP; out vec4 o; ${GLSL}
      float h(vec2 p){ return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453); }
      float n(vec2 p){ vec2 i=floor(p),f=fract(p); f=f*f*(3.-2.*f); return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y); }
      float w(vec2 p){ return n(p*vec2(.55,.8))*.5+n(p*vec2(1.7,1.3)+7.)*.3+n(p*.06)*1.2; }
      void main(){ vec3 v=normalize(uEye-vP); float d=distance(uEye,vP), k=.16/(1.+d*.0035); vec2 e=vec2(.25,0.); float a=w(vP.xy); vec3 N=normalize(vec3((a-w(vP.xy+e))*k/.25*1.2,(a-w(vP.xy+e.yx))*k/.25*1.2,1.));
        float f=.03+.97*pow(1.-max(dot(N,v),0.),5.); vec3 r=reflect(-v,N); vec3 sky=mix(vec3(.74,.82,.87),vec3(.38,.55,.72),clamp(r.z*1.3,0.,1.)); float s=pow(max(dot(r,uSun),0.),240.)*1.6+pow(max(dot(r,uSun),0.),24.)*.10;
        vec3 deep=vec3(.085,.135,.125)+.02*n(vP.xy*.03); vec3 c=mix(deep,sky,clamp(f,0.,.92))+vec3(1.,.95,.85)*s; o=vec4(haze(c,vP),.93); }`,
    }),
  );
  water.frustumCulled = false;
  water.renderOrder = 4;
  scene.add(water);
  step();
  built = await loadBuilt(opt.texture);
  scene.add(built.group);
  step();
  if (place.rocks) {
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
    if (key !== last && !rehearsed) {
      last = key;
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

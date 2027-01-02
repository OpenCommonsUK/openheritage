// The building that the tool show_in_3d shows in a chat, to turn round. It is a small .glb with only that building in it, which
// site/worker/building.js makes. Its materials are drawn by the same code as on the map.
import * as THREE from '../lib/three.js';
import { begin, bigger, button, el, link, say } from './chat.js';
import { repeats, surfaces } from './paint.js';

const TEXTURE_SIZE = 512;
const KINDS = { SCALAR: 1, VEC2: 2, VEC3: 3 };
const SKY = { light: '#dfe6e4', dark: '#2b3330' },
  GROUND = { light: '#b9c4ac', dark: '#4c5646' };
const stage = document.getElementById('stage'),
  words = document.getElementById('words');
let scene3d; // what is showing

function openGlb(buffer) {
  const size = new DataView(buffer).getUint32(12, true);
  const gltf = JSON.parse(new TextDecoder().decode(new Uint8Array(buffer, 20, size)));
  const part = (index) => {
    const { byteOffset = 0, byteLength } = gltf.bufferViews[index];
    return buffer.slice(28 + size + byteOffset, 28 + size + byteOffset + byteLength);
  };
  const values = (index) => {
    const { bufferView, count, type } = gltf.accessors[index];
    return new Float32Array(part(bufferView), 0, count * KINDS[type]);
  };
  return { gltf, part, values };
}

// The pattern in paint.js for a material, the picture of one that was scanned, or its plain colour.
async function makeMaterial({ gltf, part }, { pbrMetallicRoughness: look, alphaMode, extras = {} }) {
  const [red, green, blue, opacity] = look.baseColorFactor || [1, 1, 1, 1];
  const material = new THREE.MeshLambertMaterial({ side: THREE.DoubleSide });
  let uv = (v) => v;
  if (extras.paint) {
    const drawn = surfaces([extras.paint], TEXTURE_SIZE);
    const map = new THREE.DataTexture(drawn.map.image.data, TEXTURE_SIZE, TEXTURE_SIZE);
    const scale = repeats([extras.paint])[0];
    uv = (v, i) => (i % 2 ? 1 - v : v) * scale[i % 2];
    map.wrapS = map.wrapT = THREE.RepeatWrapping;
    Object.assign(material, { map, alphaTest: 0.4 });
  } else if (look.baseColorTexture) {
    const { bufferView, mimeType } = gltf.images[gltf.textures[look.baseColorTexture.index].source];
    material.map = new THREE.Texture(await createImageBitmap(new Blob([part(bufferView)], { type: mimeType })));
    material.map.flipY = false;
  } else material.color.setRGB(red, green, blue);
  if (material.map) {
    Object.assign(material.map, { colorSpace: THREE.SRGBColorSpace, generateMipmaps: true, anisotropy: 8, needsUpdate: true });
    Object.assign(material.map, { minFilter: THREE.LinearMipmapLinearFilter, magFilter: THREE.LinearFilter });
  }
  if (alphaMode === 'BLEND') Object.assign(material, { transparent: true, opacity, alphaTest: 0, depthWrite: false });
  return { material, uv };
}

async function build(file) {
  const { gltf, values } = file;
  const looks = await Promise.all(gltf.materials.map((one) => makeMaterial(file, one)));
  const group = new THREE.Group();
  for (const node of gltf.nodes) {
    for (const { attributes, material } of gltf.meshes[node.mesh].primitives) {
      const look = looks[material];
      const geometry = new THREE.BufferGeometry();
      geometry.setAttribute('position', new THREE.BufferAttribute(values(attributes.POSITION), 3));
      geometry.setAttribute('normal', new THREE.BufferAttribute(values(attributes.NORMAL), 3));
      if (attributes.TEXCOORD_0 !== undefined) geometry.setAttribute('uv', new THREE.BufferAttribute(values(attributes.TEXCOORD_0).map(look.uv), 2));
      const mesh = new THREE.Mesh(geometry, look.material);
      mesh.castShadow = mesh.receiveShadow = true;
      group.add(mesh);
    }
  }
  return group;
}

function view(group) {
  const box = new THREE.Box3().setFromObject(group);
  box.min.y = Math.max(box.min.y, 0); // footings are out of sight
  const reach = Math.max(box.getSize(new THREE.Vector3()).length() / 2, 0.5);
  const middle = box.getCenter(new THREE.Vector3());
  const scene = new THREE.Scene();
  const sun = new THREE.DirectionalLight('#fff3dd', 2.6);
  sun.position.copy(middle).add(new THREE.Vector3(-0.55, 0.85, 0.65).multiplyScalar(reach * 3));
  sun.target.position.copy(middle);
  sun.castShadow = true;
  sun.shadow.mapSize.set(2048, 2048);
  const wide = reach * 1.5;
  Object.assign(sun.shadow.camera, { left: -wide, right: wide, top: wide, bottom: -wide, near: reach * 0.5, far: reach * 7 });
  sun.shadow.normalBias = 0.05;
  const ground = new THREE.Mesh(new THREE.CircleGeometry(reach * 12, 64), new THREE.MeshLambertMaterial());
  ground.rotation.x = -Math.PI / 2;
  ground.position.set(middle.x, 0, middle.z);
  ground.receiveShadow = true;
  scene.add(group, new THREE.HemisphereLight('#e8f0f5', '#8d9480', 1.7), sun, sun.target, ground);

  const canvas = el('canvas', { tabIndex: 0 });
  canvas.style.cssText = 'display:block;width:100%;height:100%;touch-action:pan-y;cursor:grab';
  canvas.setAttribute('role', 'img');
  const renderer = new THREE.WebGLRenderer({ canvas, antialias: true });
  renderer.shadowMap.enabled = true;
  const camera = new THREE.PerspectiveCamera(35, 1, reach / 100, reach * 40);
  const start = { bearing: 30, pitch: 16, zoom: 1 };
  const state = { ...start };
  let due = false;
  const draw = () => {
    due = false;
    const { clientWidth: width, clientHeight: height } = stage;
    if (!width || !height) return;
    const theme = document.documentElement.dataset.theme;
    scene.background = new THREE.Color(SKY[theme]);
    ground.material.color.set(GROUND[theme]);
    renderer.setPixelRatio(Math.min(devicePixelRatio, 2));
    renderer.setSize(width, height, false);
    camera.aspect = width / height;
    camera.updateProjectionMatrix();
    const up = THREE.MathUtils.degToRad(camera.fov / 2);
    const across = Math.atan(Math.tan(up) * camera.aspect);
    const distance = (reach / Math.sin(Math.min(up, across))) * state.zoom; // all of it fits, whichever way it is turned
    const [turn, tilt] = [state.bearing, state.pitch].map(THREE.MathUtils.degToRad);
    camera.position.copy(middle).add(new THREE.Vector3(-Math.sin(turn) * Math.cos(tilt), Math.sin(tilt), Math.cos(turn) * Math.cos(tilt)).multiplyScalar(distance));
    camera.position.y = Math.max(camera.position.y, 0.3);
    camera.lookAt(middle);
    renderer.render(scene, camera);
  };
  const change = (by) => {
    state.bearing += by.bearing || 0;
    state.pitch = THREE.MathUtils.clamp(state.pitch + (by.pitch || 0), -5, 89);
    state.zoom = THREE.MathUtils.clamp(state.zoom * (by.zoom || 1), 0.15, 2.5);
    if (!due) requestAnimationFrame(draw);
    due = true;
  };
  const fingers = new Map();
  canvas.addEventListener('pointerdown', (event) => {
    canvas.setPointerCapture(event.pointerId);
    fingers.set(event.pointerId, event);
  });
  for (const name of ['pointerup', 'pointercancel']) canvas.addEventListener(name, (event) => fingers.delete(event.pointerId));
  canvas.addEventListener('pointermove', (event) => {
    const before = fingers.get(event.pointerId);
    if (!before) return;
    const other = [...fingers.values()].find((finger) => finger.pointerId !== event.pointerId);
    const gap = (finger) => Math.hypot(finger.clientX - other.clientX, finger.clientY - other.clientY);
    if (other) change({ zoom: gap(before) / Math.max(gap(event), 1) });
    else change({ bearing: (event.clientX - before.clientX) * 0.4, pitch: (event.clientY - before.clientY) * 0.4 });
    fingers.set(event.pointerId, event);
  });
  // The wheel scrolls the chat until somebody has clicked on the building
  canvas.addEventListener(
    'wheel',
    (event) => {
      if (document.activeElement !== canvas) return;
      event.preventDefault();
      change({ zoom: Math.exp(event.deltaY * 0.001) });
    },
    { passive: false },
  );
  const KEYS = { ArrowLeft: { bearing: -10 }, ArrowRight: { bearing: 10 }, ArrowUp: { pitch: 5 }, ArrowDown: { pitch: -5 }, '+': { zoom: 0.85 }, '=': { zoom: 0.85 }, '-': { zoom: 1.18 } };
  canvas.addEventListener('keydown', (event) => {
    if (!KEYS[event.key]) return;
    event.preventDefault();
    change(KEYS[event.key]);
  });
  const seen = new ResizeObserver(draw);
  seen.observe(stage);
  const controls = el(
    'div',
    { className: 'tools' },
    button('+', 'Closer', () => change({ zoom: 0.8 })),
    button('−', 'Further away', () => change({ zoom: 1.25 })),
    button('↺', 'Turn it left', () => change({ bearing: -30 })),
    button('↻', 'Turn it right', () => change({ bearing: 30 })),
    bigger(),
  );
  return {
    canvas,
    controls,
    draw,
    stop() {
      seen.disconnect();
      renderer.dispose();
      renderer.forceContextLoss();
      canvas.remove();
      controls.remove();
    },
  };
}

async function show({ thing, model_url, today, guessed = [], attribution }) {
  scene3d?.stop();
  scene3d = null;
  say('Getting the model');
  const caption = (credit) => [
    el('h1', { textContent: `${thing.name}${thing.place.name === thing.name ? '' : `, ${thing.place.name}`}` }),
    thing.former && el('p', { className: 'gone', textContent: `${thing.former}. It is no longer there.` }),
    today && el('p', { textContent: today }),
    guessed.length > 0 && el('p', { className: 'quiet', textContent: 'Parts of this are guessed. Its page says which.' }),
    el('p', {}, link(thing.url, 'Open its page and 3D map')),
    el('p', { className: 'quiet', textContent: credit }),
  ];
  words.replaceChildren(...caption(attribution).filter(Boolean));
  const answer = await fetch(model_url);
  if (!answer.ok) throw new Error(`${model_url} is ${answer.status}`);
  const file = openGlb(await answer.arrayBuffer());
  const own = file.gltf.nodes[0].extras?.copyright; // a scan by somebody else has a licence of its own
  if (own) words.replaceChildren(...caption(own).filter(Boolean));
  say('Drawing it');
  await new Promise((resolve) => setTimeout(resolve)); // so that the words show before the long work begins
  scene3d = view(await build(file));
  scene3d.canvas.setAttribute('aria-label', `3D model of ${thing.name}. Drag or use the arrow keys to turn it, and + and - to zoom.`);
  stage.prepend(scene3d.canvas);
  stage.append(scene3d.controls);
  scene3d.draw();
  say('');
}

begin('OpenHeritage building', show, () => scene3d?.draw());

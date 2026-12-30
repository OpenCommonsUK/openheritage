// Shows one model from a .glb file. `python3 -m pipeline preview` puts this, the model and its libraries in a single page.
import * as THREE from 'three';
import { repeats, surfaces } from 'paint';

const TEXTURE_SIZE = 512;
const KINDS = { SCALAR: 1, VEC2: 2, VEC3: 3 };
const page = JSON.parse(document.getElementById('model').textContent);
const [asked, shape] = location.hash.slice(1).split('@'); // such as pictures@1500x1100, or from-0@900x1200
const pictures = asked === 'pictures';
const stand = page.seenFrom?.[asked.match(/^from-(\d+)$/)?.[1]]; // where a photographer stood
// A browser that takes a picture first opens a window that is less high, and would stretch what was drawn for that.
const [wide, high] = shape?.split('x').map(Number) ?? [innerWidth, innerHeight];

function openGlb(text) {
  const bytes = Uint8Array.from(atob(text), (c) => c.charCodeAt(0));
  const size = new DataView(bytes.buffer).getUint32(12, true);
  const gltf = JSON.parse(new TextDecoder().decode(bytes.subarray(20, 20 + size)));
  const start = 28 + size;
  const values = (index) => {
    const accessor = gltf.accessors[index];
    const at = start + gltf.bufferViews[accessor.bufferView].byteOffset;
    return new Float32Array(bytes.buffer.slice(at, at + accessor.count * KINDS[accessor.type] * 4));
  };
  return { gltf, values };
}

// The pattern in paint.js for a material, or its plain colour if it has none.
function makeMaterial({ pbrMetallicRoughness: look, alphaMode, extras = {} }) {
  const [red, green, blue, opacity] = look.baseColorFactor;
  const material = new THREE.MeshLambertMaterial({ side: THREE.DoubleSide });
  let scale = [1, 1];
  if (extras.paint) {
    const drawn = surfaces([extras.paint], TEXTURE_SIZE);
    const map = new THREE.DataTexture(drawn.map.image.data, TEXTURE_SIZE, TEXTURE_SIZE);
    map.colorSpace = THREE.SRGBColorSpace;
    map.wrapS = map.wrapT = THREE.RepeatWrapping;
    map.generateMipmaps = true;
    map.minFilter = THREE.LinearMipmapLinearFilter;
    map.magFilter = THREE.LinearFilter;
    map.anisotropy = 8;
    map.needsUpdate = true;
    Object.assign(material, { map, alphaTest: 0.4 });
    scale = repeats([extras.paint])[0];
  } else {
    material.color.setRGB(red, green, blue);
  }
  if (alphaMode === 'BLEND') Object.assign(material, { transparent: true, opacity, alphaTest: 0, depthWrite: false });
  return { material, scale };
}

function build() {
  const { gltf, values } = openGlb(page.glb);
  const cache = {};
  const mine = new THREE.Group();
  const around = new THREE.Group();
  const grey = new THREE.MeshLambertMaterial({ color: '#c3c8c2', side: THREE.DoubleSide });
  for (const node of gltf.nodes) {
    const main = page.show.includes(node.name);
    for (const { attributes, material } of gltf.meshes[node.mesh].primitives) {
      const look = main ? (cache[material] ??= makeMaterial(gltf.materials[material])) : { material: grey, scale: [1, 1] };
      const uv = values(attributes.TEXCOORD_0).map((v, i) => (i % 2 ? 1 - v : v) * look.scale[i % 2]);
      const geometry = new THREE.BufferGeometry();
      geometry.setAttribute('position', new THREE.BufferAttribute(values(attributes.POSITION), 3));
      geometry.setAttribute('normal', new THREE.BufferAttribute(values(attributes.NORMAL), 3));
      geometry.setAttribute('uv', new THREE.BufferAttribute(uv, 2));
      const mesh = new THREE.Mesh(geometry, look.material);
      mesh.position.fromArray(node.translation);
      mesh.castShadow = mesh.receiveShadow = true;
      (main ? mine : around).add(mesh);
    }
  }
  return { mine, around };
}

const { mine, around } = build();
const box = new THREE.Box3().setFromObject(mine);
box.min.y = Math.max(box.min.y, page.ground); // footings are out of sight
const size = box.getSize(new THREE.Vector3());
const reach = Math.max(size.length() / 2, 2);
const middle = box.getCenter(new THREE.Vector3());

const scene = new THREE.Scene();
scene.background = new THREE.Color('#dfe6e4');
scene.add(mine, around, new THREE.HemisphereLight('#e8f0f5', '#8d9480', 1.7));

const sun = new THREE.DirectionalLight('#fff3dd', 2.6);
sun.position.copy(middle).add(new THREE.Vector3(-0.55, 0.85, 0.65).multiplyScalar(reach * 3));
sun.target.position.copy(middle);
sun.castShadow = true;
sun.shadow.mapSize.set(2048, 2048);
Object.assign(sun.shadow.camera, { left: -reach * 1.5, right: reach * 1.5, top: reach * 1.5, bottom: -reach * 1.5 });
Object.assign(sun.shadow.camera, { near: reach * 0.5, far: reach * 7 });
sun.shadow.normalBias = 0.05;
scene.add(sun, sun.target);

const ground = new THREE.Mesh(new THREE.CircleGeometry(reach * 6, 64), new THREE.MeshLambertMaterial({ color: '#b9c4ac' }));
ground.rotation.x = -Math.PI / 2;
ground.position.set(middle.x, page.ground, middle.z);
ground.receiveShadow = true;
scene.add(ground);

const person = new THREE.Mesh(new THREE.CapsuleGeometry(0.22, 1.26, 4, 12), new THREE.MeshLambertMaterial({ color: '#c2410c' }));
const left = THREE.MathUtils.degToRad(page.bearing - 90); // of the first view
const [east, south] = [Math.sin(left), -Math.cos(left)];
const beside = (Math.abs(size.x * east) + Math.abs(size.z * south)) / 2 + 0.9;
person.position.set(middle.x + east * beside, page.ground + 0.85, middle.z + south * beside);
person.castShadow = true;
scene.add(person);

const canvas = document.querySelector('canvas');
const renderer = new THREE.WebGLRenderer({ canvas, antialias: true });
renderer.shadowMap.enabled = true;
const camera = new THREE.PerspectiveCamera(35, 1, reach / 100, reach * 30);

// Bearing is the way the camera looks, in degrees clockwise from north, as on the map.
function look(bearing, pitch, distance, target = middle) {
  const turn = THREE.MathUtils.degToRad(bearing);
  const tilt = THREE.MathUtils.degToRad(pitch);
  const away = new THREE.Vector3(-Math.sin(turn) * Math.cos(tilt), Math.sin(tilt), Math.cos(turn) * Math.cos(tilt));
  camera.position.copy(target).addScaledVector(away, distance);
  camera.position.y = Math.max(camera.position.y, page.ground + 0.5);
  camera.lookAt(target);
}

// How far away the camera must be for the whole model to fit.
function fit(bearing, pitch) {
  const up = Math.tan(THREE.MathUtils.degToRad(camera.fov / 2)) * 0.9;
  const across = up * camera.aspect;
  look(bearing, pitch, reach * 10);
  const toCamera = camera.quaternion.clone().invert();
  let distance = 0;
  for (const x of [box.min.x, box.max.x]) {
    for (const y of [box.min.y, box.max.y]) {
      for (const z of [box.min.z, box.max.z]) {
        const corner = new THREE.Vector3(x, y, z).sub(middle).applyQuaternion(toCamera);
        distance = Math.max(distance, corner.z + Math.abs(corner.x) / across, corner.z + Math.abs(corner.y) / up);
      }
    }
  }
  return distance;
}

function drawPictures() {
  const width = wide / 2;
  const height = high / 2;
  camera.aspect = width / height;
  camera.updateProjectionMatrix();
  renderer.setPixelRatio(devicePixelRatio);
  renderer.setSize(wide, high, false);
  renderer.setScissorTest(true);
  const views = [
    [page.bearing, 14],
    [page.bearing + 180, 14],
    [page.bearing + 45, 30],
    [page.bearing, 75],
  ];
  views.forEach(([bearing, pitch], i) => {
    const corner = [(i % 2) * width, i < 2 ? height : 0, width - 2, height - 2];
    renderer.setViewport(...corner);
    renderer.setScissor(...corner);
    look(bearing, pitch, fit(bearing, pitch));
    around.visible = i !== 1; // whatever it backs on to would hide it from behind
    renderer.render(scene, camera);
  });
}

// What somebody would see from one spot, looking at the building and zoomed in so that it fills the picture.
function drawFrom(spot) {
  camera.position.fromArray(spot);
  camera.aspect = wide / high;
  const target = middle.clone();
  const corner = new THREE.Vector3();
  let up;
  for (let i = 0; i < 4; i++) {
    camera.lookAt(target); // each time nearer to the middle of what can be seen, because the near end looks larger
    camera.updateMatrixWorld();
    const seen = new THREE.Box2();
    for (const { geometry, position } of mine.children) {
      const points = geometry.attributes.position;
      for (let j = 0; j < points.count; j++) {
        corner.fromBufferAttribute(points, j).add(position);
        corner.y = Math.max(corner.y, page.ground);
        camera.worldToLocal(corner);
        const away = Math.max(-corner.z, 0.1);
        seen.expandByPoint(new THREE.Vector2(corner.x / away, corner.y / away));
      }
    }
    const [half, centre] = [seen.getSize(new THREE.Vector2()).divideScalar(2), seen.getCenter(new THREE.Vector2())];
    up = Math.max(half.y, half.x / camera.aspect);
    target.copy(camera.localToWorld(new THREE.Vector3(centre.x, centre.y, -1).multiplyScalar(camera.position.distanceTo(middle))));
  }
  camera.fov = Math.min(THREE.MathUtils.radToDeg(2 * Math.atan(up * 1.2)), 100);
  camera.near = 0.1;
  camera.far = camera.position.distanceTo(middle) + reach * 12;
  camera.updateProjectionMatrix();
  renderer.setPixelRatio(devicePixelRatio);
  renderer.setSize(wide, high, false);
  renderer.clippingPlanes = [new THREE.Plane(new THREE.Vector3(0, 1, 0), 0.05 - page.ground)]; // footings, seen from lower down
  person.visible = false;
  renderer.render(scene, camera);
}

function drawLive() {
  camera.aspect = innerWidth / innerHeight;
  const start = { bearing: page.bearing + 25, pitch: 18 };
  const far = fit(start.bearing, start.pitch);
  const state = { ...start, distance: far, target: middle.clone() };
  const draw = () => {
    renderer.setPixelRatio(Math.min(devicePixelRatio, 2));
    renderer.setSize(innerWidth, innerHeight, false);
    camera.aspect = innerWidth / innerHeight;
    camera.updateProjectionMatrix();
    look(state.bearing, state.pitch, state.distance, state.target);
    renderer.render(scene, camera);
  };
  const zoom = (by) => (state.distance = THREE.MathUtils.clamp(state.distance * by, reach / 8, far * 5));
  const move = (dx, dy) => {
    const step = (state.distance / innerHeight) * 0.63;
    state.target.addScaledVector(new THREE.Vector3(1, 0, 0).applyQuaternion(camera.quaternion), -dx * step);
    state.target.addScaledVector(new THREE.Vector3(0, 1, 0).applyQuaternion(camera.quaternion), dy * step);
  };
  const fingers = new Map();
  canvas.addEventListener('contextmenu', (event) => event.preventDefault());
  canvas.addEventListener('pointerdown', (event) => {
    canvas.setPointerCapture(event.pointerId);
    fingers.set(event.pointerId, event);
  });
  for (const name of ['pointerup', 'pointercancel']) canvas.addEventListener(name, (event) => fingers.delete(event.pointerId));
  canvas.addEventListener('pointermove', (event) => {
    const before = fingers.get(event.pointerId);
    if (!before) return;
    const dx = event.clientX - before.clientX;
    const dy = event.clientY - before.clientY;
    if (fingers.size === 2) {
      const other = [...fingers.values()].find((f) => f.pointerId !== event.pointerId);
      const gap = (f) => Math.hypot(f.clientX - other.clientX, f.clientY - other.clientY);
      zoom(gap(before) / Math.max(gap(event), 1));
      move(dx / 2, dy / 2);
    } else if (event.buttons & 2 || event.shiftKey) {
      move(dx, dy);
    } else {
      state.bearing += dx * 0.35;
      state.pitch = THREE.MathUtils.clamp(state.pitch + dy * 0.35, -5, 89);
    }
    fingers.set(event.pointerId, event);
    draw();
  });
  canvas.addEventListener(
    'wheel',
    (event) => {
      event.preventDefault();
      zoom(Math.exp(event.deltaY * 0.001));
      draw();
    },
    { passive: false },
  );
  document.getElementById('around').addEventListener('change', (event) => {
    around.visible = event.target.checked;
    draw();
  });
  addEventListener('resize', draw);
  draw();
}

const metres = (value) => `${value.toFixed(1)} m`;
document.title = page.name;
document.querySelector('h1').textContent = page.name;
document.getElementById('size').textContent =
  `${metres(size.x)} west to east, ${metres(size.z)} north to south, ${metres(box.max.y - page.ground)} high, ` +
  `${page.triangles.toLocaleString('en-GB')} triangles`;
document.getElementById('how').innerHTML = page.how;
document.getElementById('guessed').hidden = !page.guessed.length;
for (const text of page.guessed)
  document.querySelector('#guessed ul').append(Object.assign(document.createElement('li'), { innerHTML: text }));
document.body.classList.toggle('pictures', pictures);
document.getElementById('about').hidden = Boolean(stand);
if (stand) drawFrom(stand);
else (pictures ? drawPictures : drawLive)();

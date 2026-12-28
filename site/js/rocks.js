// Rocks stone by stone. The file has the middle, height and colour of each column. A side stands halfway between two middles,
// and shows only as far as one column is higher than the next.
import * as THREE from '../lib/three.js';
import { toFlat, unpack, json } from './frame.js';
import { elevGrid } from './terrain.js';
import { U, GLSL } from './light.js';
import { SHADOW, SHADE } from './built.js';

const SIDES = 7, // of the shape that each stone is cut from
  REACH = 0.95, // how far that goes from its middle, in widths of a stone
  JOINT = 0.5, // metres from one crack across a column to the next
  BEVEL = 0.022; // metres that the edge of a top is worn down
const VS = `
in vec3 aN; in vec4 aC,aK; out vec3 vP,vN; out vec4 vC,vK; out vec3 vS; uniform mat4 uShM;
void main(){ vP=position; vN=aN; vC=aC; vK=aK; vS=(uShM*vec4(position+aN*.12,1.)).xyz*.5+.5; gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.); }`;
const FS = `precision highp float;
${GLSL} ${SHADE}
in vec3 vP,vN; in vec4 vC,vK; out vec4 o;
float h3(vec3 p){ p=fract(p*.1031); p+=dot(p,p.zyx+31.32); return fract((p.x+p.y)*p.z); }
float n3(vec3 p){ vec3 i=floor(p),f=fract(p); f=f*f*(3.-2.*f); vec2 e=vec2(0.,1.);
  return mix(mix(mix(h3(i),h3(i+e.yxx),f.x),mix(h3(i+e.xyx),h3(i+e.yyx),f.x),f.y),mix(mix(h3(i+e.xxy),h3(i+e.yxy),f.x),mix(h3(i+e.xyy),h3(i+e.yyy),f.x),f.y),f.z); }
void main(){
  float dist=distance(uEye,vP), far=.85*smoothstep(90.,420.,dist); // from afar, stones smaller than a pixel would glitter
  vec3 n=normalize(mix(normalize(vN),vec3(0.,0.,1.),far)); float side=vK.x*(1.-far), ao=mix(vC.a,.66,far); vec3 c=mix(vC.rgb,vec3(dot(vC.rgb,vec3(.333)))*vec3(1.02,1.,.95),far*.5);
  float fine=smoothstep(60.,12.,dist), a=n3(vP*3.1), b=mix(.5,n3(vP*23.),fine), d=mix(.5,n3(vP*80.),smoothstep(22.,5.,dist));
  c=mix(c,vec3(dot(c,vec3(.3,.55,.15))),.3);
  c*=.80+.22*a+.24*(b-.5)+.20*(d-.5)+.10;
  c=mix(c,c*vec3(.78,.76,.75),side);                                              // a fresh face is darker than a worn top
  float pale=smoothstep(.62,.80,n3(vP*9.+7.))*fine*(1.-side); c=mix(c,vec3(.70,.70,.64)*(.55+.6*dot(c,vec3(.333))),pale*.42);  // lichen
  float q=fract(vP.z/JOINT_M+vK.y), w=fwidth(vP.z/JOINT_M)+.03, crack=1.-smoothstep(0.,w,min(q,1.-q)); c*=1.-.55*crack*side*smoothstep(1.2,.3,w);
  float l=max(dot(n,uSun),0.), s=.5+.5*n.z; vec3 L=uSunCol*l*.86*mix(shade(),.8,far)*(.55+.45*ao)+uSky*(.46+.34*s)*ao+uSunCol*.10*(.5+.5*dot(n,normalize(vec3(-uSun.xy,.4))))*ao;  // the last is light thrown back by the ground
  o=vec4(haze(c*L*1.12,vP),1.);
}`;

export let rocks;

export async function loadRocks(opt) {
  const J = await json('landscape/rocks.json'),
    n = J.n,
    at = unpack(J.at, Uint16Array),
    height = unpack(J.height, Int16Array),
    colour = unpack(J.colour, Uint8Array),
    of = unpack(J.rock, Uint8Array),
    x = new Float32Array(n), // metres from the south-west corner of the first square
    y = new Float32Array(n),
    z = new Float32Array(n),
    wide = Math.max(...J.rocks.map((r) => r.width)),
    squares = J.squares.map(([square, first, count]) => ({ square, first, count }));
  for (const { square, first, count } of squares)
    for (let i = first; i < first + count; i++) {
      x[i] = (square % J.cols) * J.cell + at[i * 2] / 1000;
      y[i] = Math.floor(square / J.cols) * J.cell + at[i * 2 + 1] / 1000;
      z[i] = height[i] / 100;
    }

  // Which stones are near, by boxes as wide as a stone
  const across = Math.ceil((J.cols * J.cell) / wide) + 1,
    rows = Math.ceil(Math.max(...y) / wide) + 1,
    starts = new Uint32Array(across * rows + 1),
    listed = new Uint32Array(n),
    boxOf = (i) => Math.floor(y[i] / wide) * across + Math.floor(x[i] / wide);
  for (let i = 0; i < n; i++) starts[boxOf(i) + 1]++;
  for (let i = 0; i < across * rows; i++) starts[i + 1] += starts[i];
  const next = starts.slice();
  for (let i = 0; i < n; i++) listed[next[boxOf(i)]++] = i;

  const roll = (i, k) => {
    const v = Math.sin((i % 9973) * 12.9898 + k * 78.233) * 43758.5453;
    return v - Math.floor(v);
  };
  // The top of a stone is a plane that leans a little. How it leans is made up.
  const leanX = new Float32Array(n),
    leanY = new Float32Array(n);
  for (let i = 0; i < n; i++) {
    const turn = roll(i, 1) * 6.283,
      lean = 0.015 + 0.07 * roll(i, 2) ** 2;
    leanX[i] = Math.cos(turn) * lean;
    leanY[i] = Math.sin(turn) * lean;
  }
  const top = (i, px, py) => z[i] + leanX[i] * (px - x[i]) + leanY[i] * (py - y[i]);

  // The part of a shape that is nearer than a line. Each corner has the number of the stone beyond the side that starts there.
  function cut(ring, dx, dy, limit, beyond) {
    const left = [];
    for (let k = 0; k < ring.length; k++) {
      const a = ring[k],
        b = ring[(k + 1) % ring.length],
        da = a[0] * dx + a[1] * dy - limit,
        db = b[0] * dx + b[1] * dy - limit,
        t = da / (da - db),
        edge = [a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t];
      if (da <= 0) {
        left.push(a);
        if (db > 0) left.push([...edge, beyond]);
      } else if (db <= 0) left.push([...edge, a[2]]);
    }
    return left;
  }
  // The corners of a stone, from its middle: everything that is nearer to it than to any other.
  const near = [],
    known = new Map(); // those of the square that is being drawn
  function corners(i) {
    if (!known.has(i)) known.set(i, cornersOf(i));
    return known.get(i);
  }
  function cornersOf(i) {
    const w = J.rocks[of[i]].width,
      bx = Math.floor(x[i] / wide),
      by = Math.floor(y[i] / wide);
    near.length = 0;
    for (let r = Math.max(0, by - 2); r <= Math.min(rows - 1, by + 2); r++)
      for (let c = Math.max(0, bx - 2); c <= Math.min(across - 1, bx + 2); c++)
        for (let k = starts[r * across + c]; k < starts[r * across + c + 1]; k++) {
          const j = listed[k],
            dx = x[j] - x[i],
            dy = y[j] - y[i],
            far = dx * dx + dy * dy;
          if (j !== i && far < (w * REACH * 2) ** 2) near.push([far, j, dx, dy]);
        }
    near.sort((a, b) => a[0] - b[0]);
    let ring = Array.from({ length: SIDES }, (_, k) => {
      const a = ((k + roll(i, 3)) / SIDES) * 6.283;
      return [Math.cos(a) * w * REACH, Math.sin(a) * w * REACH, -1];
    });
    for (const [far, j, dx, dy] of near) ring = cut(ring, dx, dy, far / 2, j);
    // A stone at the edge has nothing beyond it to end it, so it ends where another stone would have.
    const open = ring;
    for (const [k, a] of open.entries())
      if (a[2] < 0) {
        const b = open[(k + 1) % open.length],
          l = Math.hypot(b[0] - a[0], b[1] - a[1]) || 1;
        ring = cut(ring, (b[1] - a[1]) / l, (a[0] - b[0]) / l, w * 0.56, -1);
      }
    ring = ring.filter((a, k) => {
      const b = ring[(k + 1) % ring.length];
      return Math.hypot(a[0] - b[0], a[1] - b[1]) > 0.012;
    });
    ring = ring.map(([px, py, beyond]) => [px + x[i], py + y[i], beyond]);
    ring.outer = open.some((a) => a[2] < 0);
    return ring;
  }

  // One square of stones as triangles. Close by, the edges of the tops are worn.
  function draw({ first, count }, close) {
    const P = [],
      N = [],
      C = [],
      K = [],
      I = [];
    let phase = 0;
    const point = (px, py, pz, nx, ny, nz, i, shade, ao, side) => {
      const [u, v] = toFlat(J.west + px, J.south + py);
      P.push(u, v, pz);
      const l = 127 / Math.hypot(nx, ny, nz);
      N.push(nx * l, ny * l, nz * l, 0);
      C.push(...[0, 1, 2].map((k) => Math.min(255, colour[i * 3 + k] * shade)), ao * 255);
      K.push(side * 255, phase, 0, 0);
      return P.length / 3 - 1;
    };
    for (let i = first; i < first + count; i++) {
      const ring = corners(i),
        m = ring.length;
      if (m < 3) continue;
      phase = roll(i, 4) * 255;
      const higher = ring.reduce((sum, r) => sum + (r[2] < 0 ? 0 : Math.max(0, Math.min(1.2, z[r[2]] - z[i]))), 0) / m,
        ao = 1 - 0.6 * Math.min(1, higher * 1.6), // a stone among higher ones sees less of the sky
        shade = 0.93 + 0.16 * roll(i, 5),
        dome = [0.02, 0.012, -0.014, 0.004][Math.floor(roll(i, 6) * 4)],
        nx = -leanX[i],
        ny = -leanY[i],
        middle = point(x[i], y[i], z[i] + dome, nx, ny, 1, i, shade, ao, 0),
        edge = close ? BEVEL : 0;
      let inner = [];
      if (close)
        inner = ring.map(([px, py]) => {
          const qx = x[i] + (px - x[i]) * 0.87,
            qy = y[i] + (py - y[i]) * 0.87;
          return point(qx, qy, top(i, qx, qy), nx + (px - x[i]) * dome * 9, ny + (py - y[i]) * dome * 9, 1, i, shade, ao, 0);
        });
      const rim = ring.map(([px, py]) =>
        point(
          px,
          py,
          top(i, px, py) - edge,
          nx + (px - x[i]) * (close ? 3.6 : 0.5),
          ny + (py - y[i]) * (close ? 3.6 : 0.5),
          1,
          i,
          shade * (close ? 0.82 : 0.86),
          ao * 0.8,
          0,
        ),
      );
      for (let k = 0; k < m; k++) {
        const l = (k + 1) % m;
        if (close) I.push(middle, inner[k], inner[l], inner[k], rim[k], rim[l], inner[k], rim[l], inner[l]);
        else I.push(middle, rim[k], rim[l]);
      }
      for (let k = 0; k < m; k++) {
        const a = ring[k],
          b = ring[(k + 1) % m],
          j = a[2],
          // Stones at the edge don't always meet, so there a side goes all the way down
          bare = j < 0 || ring.outer || corners(j).outer,
          foot = (q) => (bare ? Math.min(z[i] - 0.4, elevGrid(J.west + q[0], J.south + q[1]) - 1) : top(j, q[0], q[1]) - edge),
          ta = top(i, a[0], a[1]) - edge,
          tb = top(i, b[0], b[1]) - edge,
          fa = Math.min(ta, foot(a)),
          fb = Math.min(tb, foot(b));
        if (Math.max(ta - fa, tb - fb) < 0.006) continue;
        const sx = b[1] - a[1],
          sy = a[0] - b[0],
          low = Math.max(0.35, 0.8 - 0.4 * Math.max(ta - fa, tb - fb)),
          q = [
            point(a[0], a[1], ta, sx, sy, 0, i, shade, 0.9 * ao, 1),
            point(a[0], a[1], fa, sx, sy, 0, i, shade * 0.9, low * ao, 1),
            point(b[0], b[1], fb, sx, sy, 0, i, shade * 0.9, low * ao, 1),
            point(b[0], b[1], tb, sx, sy, 0, i, shade, 0.9 * ao, 1),
          ];
        I.push(q[0], q[1], q[2], q[0], q[2], q[3]);
      }
    }
    known.clear();
    const g = new THREE.BufferGeometry();
    g.setAttribute('position', new THREE.BufferAttribute(new Float32Array(P), 3));
    g.setAttribute('aN', new THREE.BufferAttribute(new Int8Array(N), 4, true));
    g.setAttribute('aC', new THREE.BufferAttribute(new Uint8Array(C), 4, true));
    g.setAttribute('aK', new THREE.BufferAttribute(new Uint8Array(K), 4, true));
    g.setIndex(I);
    return g;
  }

  const mat = new THREE.ShaderMaterial({
    glslVersion: THREE.GLSL3,
    vertexShader: VS,
    fragmentShader: FS.replaceAll('JOINT_M', JOINT.toFixed(2)),
    side: THREE.DoubleSide,
    uniforms: { ...U, ...SHADOW },
  });
  const group = new THREE.Group(),
    mesh = (geometry) => {
      const m = new THREE.Mesh(geometry, mat);
      m.frustumCulled = false; // the camera is MapLibre's, so three.js can't tell what is in view
      m.renderOrder = 1;
      group.add(m);
      return m;
    };
  let slept = performance.now();
  for (const q of squares) {
    const [u, v] = toFlat(
      J.west + ((q.square % J.cols) + 0.5) * J.cell,
      J.south + (Math.floor(q.square / J.cols) + 0.5) * J.cell,
    );
    q.u = u;
    q.v = v;
    q.z = z[q.first + (q.count >> 1)];
    q.far = mesh(draw(q, false));
    if (performance.now() - slept > 15) {
      await new Promise((done) => setTimeout(done)); // lets the page answer in between
      slept = performance.now();
    }
  }
  const R = J.cell * 0.75 + 4;
  rocks = {
    group,
    n,
    casters: squares.map((q) => q.far.geometry),
    // Chooses what to draw. Returns true if there are squares close by that are still to be made.
    update(planes, eye) {
      let waiting = null,
        best = 1e9;
      for (const q of squares) {
        const d = Math.hypot(q.u - eye[0], q.v - eye[1], q.z - eye[2]) - R,
          seen = d < opt.far && planes.every((p) => p[0] * q.u + p[1] * q.v + p[2] * q.z + p[3] > -R),
          close = seen && d < opt.near * 0.4;
        if (close && !q.close && d < best) {
          best = d;
          waiting = q;
        }
        if (q.close && d > opt.near) {
          group.remove(q.close);
          q.close.geometry.dispose();
          q.close = null;
        }
        q.far.visible = seen && !(close && q.close);
        if (q.close) q.close.visible = close;
      }
      if (!waiting) return false;
      waiting.close = mesh(draw(waiting, true));
      waiting.far.visible = false;
      return true;
    },
  };
  return rocks;
}

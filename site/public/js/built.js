// Buildings, walls, bridge, benches: one mesh, every face knows which feature it belongs to.
import * as THREE from '../lib/three.js';
import { toFlat, unpack, json, file } from './frame.js';
import { numbered } from './numbers.js';
import { surfaces } from './paint.js';
import { elevFlat } from './terrain.js';
import { U, GLSL } from './light.js';
export let built;
// How much sun gets to a place that needs `vS`, its place in the shadow picture.
export const SHADE = `
uniform highp sampler2DShadow uSh; uniform float uShOn; in vec3 vS;
float shade(){ if(uShOn<.5) return 1.; vec3 q=vS; vec2 e=abs(q.xy-.5); float k=smoothstep(.5,.44,max(e.x,e.y)); if(k<=0.) return 1.; float s=0.,t=1./float(textureSize(uSh,0).x); for(int i=0;i<4;i++){ vec2 d=vec2(float(i&1)-.5,float(i>>1)-.5)*1.3*t; s+=texture(uSh,vec3(q.xy+d,q.z-.0006)); } return mix(1.,s*.25,k); }`;
const VS = `
in vec2 aUv; in float aMat; out vec3 vP; out vec2 vUv; flat out float vMat; out vec3 vN; in vec3 aN; out vec3 vS;
uniform float uLift; uniform mat4 uShM;
void main(){ vP=position; vUv=aUv; vMat=aMat; vN=aN; vS=(uShM*vec4(position+aN*.09,1.)).xyz*.5+.5; gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.); gl_Position.z-=uLift*gl_Position.w; }`;
// Words in capitals such as GLASS are materials, listed in numbers.js.
const FS = `precision highp float; precision highp sampler2DArray;
${GLSL}
${SHADE}
uniform sampler2DArray uMap; uniform float uHot,uInside; in vec3 vP; in vec2 vUv; flat in float vMat; in vec3 vN; out vec4 o;
float h1(vec2 p){ return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453); }
float n1(vec2 p){ vec2 i=floor(p),f=fract(p); f=f*f*(3.-2.*f); return mix(mix(h1(i),h1(i+vec2(1,0)),f.x),mix(h1(i+vec2(0,1)),h1(i+vec2(1,1)),f.x),f.y); }
void main(){
  vec4 t=texture(uMap,vec3(vUv,vMat)); if(t.a<.4) discard;
  vec3 n=normalize(vN); if(!gl_FrontFacing) n=-n; vec3 v=normalize(uEye-vP); float dist=distance(uEye,vP), isG=step(abs(vMat-GLASS),.5), l=dot(t.rgb,vec3(.333));
  bool pane=(abs(vMat-SASH)<.5||abs(vMat-CASEMENT)<.5||abs(vMat-WIDE)<.5||abs(vMat-LEADED)<.5||abs(vMat-TRACERY)<.5)&&l<.40;
  if(dist<90.&&isG<.5&&!pane&&abs(vMat-LONG)>.5&&abs(vMat-DRY)>.5){                                 // joints and courses catch the light
    vec3 dx=dFdx(vP),dy=dFdy(vP); float hx=dFdx(l),hy=dFdy(l); vec3 r1=cross(dy,n),r2=cross(n,dx); float det=dot(dx,r1); vec3 g=sign(det)*(hx*r1+hy*r2); float k=.030*smoothstep(.05,.012,(length(dx)+length(dy))*.5); vec3 m=abs(det)*n-g*k; if(dot(m,m)>1e-12) n=normalize(mix(n,normalize(m),.8));
  }
  float d=max(dot(n,uSun),0.); float s=.5+.5*n.z, sh=shade();
  bool tuft=abs(vMat-LONG)<.5||abs(vMat-DRY)<.5; if(tuft) sh=.35+.65*sh;
  vec3 c=pow(t.rgb,vec3(1.05)); if(tuft) c*=mix(.5,1.12,smoothstep(0.,.7,vUv.y));   // dark down among the stems
  if(!pane&&isG<.5){ float w=n1(vec2(vP.x+vP.y,vP.z)*.55)*.6+n1(vec2(vP.x-vP.y,vP.z*.35)*2.3)*.4; c*=.88+.22*w; }   // weathering
  if(abs(vMat-GRASS)<.5){ float w=n1(vP.xy*.09)*.5+n1(vP.xy*.4+7.)*.3+n1(vP.xy*1.9+3.)*.2; c*=mix(vec3(.80,.92,.70),vec3(1.12,1.04,.88),w); }   // no lawn is one green
  vec3 L=uSunCol*d*.86*sh+uSky*(.42+.38*s)+uSunCol*.24*l*l*(1.-abs(n.z)); c*=L; float a=1.;
  if(uInside>.5) c=pow(t.rgb,vec3(1.05))*vec3(1.02,1.,.97)*(.98+.16*n.z+.16*dot(n.xy,vec2(.8,.6)));   // lamps, not the sun
  if(pane){ vec3 r=reflect(-v,n); float f=.10+.75*pow(1.-max(dot(n,v),0.),4.); vec3 sky=mix(vec3(.42,.47,.42),vec3(.70,.80,.90),smoothstep(-.05,.35,r.z)); c=mix(c*.8,sky,f)+pow(max(dot(r,uSun),0.),90.)*.7*sh; }
  if(isG>.5){ float f=pow(1.-abs(dot(n,v)),3.); vec3 r=reflect(-v,n); float sp=pow(max(dot(r,uSun),0.),60.); float bar=smoothstep(.775,.9,l); c=mix(mix(vec3(.60,.70,.74),vec3(.86,.92,.95),f)*(.55+.5*d),c*1.1,bar)+sp*.8; a=mix(.46+.45*f,1.,bar); }
  if(uHot>.5) c=mix(c,vec3(.93,1.,.40),.30);
  o=vec4(haze(c,vP),a);
}`;
// A scan by somebody else. Its photograph has the light of the day it was taken in it already, so none is added.
const SCAN = `precision highp float;
${GLSL}
uniform sampler2D uPhoto; uniform float uHot; in vec3 vP; in vec2 vUv; out vec4 o;
void main(){ vec3 c=texture(uPhoto,vUv).rgb; if(uHot>.5) c=mix(c,vec3(.93,1.,.40),.30); o=vec4(haze(c,vP),1.); }`;
async function photograph(name) {
  const r = await fetch(file(name));
  if (!r.ok) throw new Error(`${name} ${r.status}`);
  // Turned over here, because a picture that is ready to draw can't be turned over later
  const t = new THREE.Texture(await createImageBitmap(await r.blob(), { imageOrientation: 'flipY' }));
  t.flipY = false;
  t.generateMipmaps = true;
  t.minFilter = THREE.LinearMipmapLinearFilter;
  t.anisotropy = 8;
  t.needsUpdate = true;
  return t;
}
export const SHADOW = { uSh: { value: null }, uShM: { value: new THREE.Matrix4() }, uShOn: { value: 0 } };
// What the sun sees of some shapes, as a picture of how far away they are. `R` is how far it reaches from its middle, in metres.
function sunPicture(geometries, R, size) {
  const rt = new THREE.WebGLRenderTarget(size, size, { depthBuffer: true, stencilBuffer: false });
  rt.depthTexture = new THREE.DepthTexture(size, size, THREE.UnsignedIntType);
  rt.depthTexture.compareFunction = THREE.LessEqualCompare;
  rt.depthTexture.minFilter = rt.depthTexture.magFilter = THREE.LinearFilter;
  const cam = new THREE.OrthographicCamera(-R, R, R, -R, 1, 700),
    sc = new THREE.Scene(),
    mat = new THREE.ShaderMaterial({
      glslVersion: THREE.GLSL3,
      side: THREE.DoubleSide,
      vertexShader: 'void main(){ gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.); }',
      fragmentShader: 'precision highp float; out vec4 o; void main(){ o=vec4(1.); }',
    }),
    meshes = geometries.map((geometry) => {
      const m = new THREE.Mesh(geometry, mat);
      m.frustumCulled = false;
      sc.add(m);
      return m;
    });
  return {
    meshes,
    drop() {
      rt.depthTexture.dispose();
      rt.dispose();
      mat.dispose();
    },
    // Draws it round a point, and puts the picture and where it is into these uniforms.
    draw(renderer, at, picture, matrix) {
      const s = U.uSun.value;
      cam.up.set(0, 0, 1);
      cam.position.set(at[0] + s.x * 350, at[1] + s.y * 350, at[2] + s.z * 350);
      cam.lookAt(at[0], at[1], at[2]);
      cam.updateMatrixWorld(true);
      cam.updateProjectionMatrix();
      const old = renderer.getRenderTarget(),
        gl = renderer.getContext(),
        dr = gl.getParameter(gl.DEPTH_RANGE);
      gl.depthRange(0, 1);
      gl.clearDepth(1);
      renderer.setRenderTarget(rt);
      renderer.clear(true, true, false);
      renderer.render(sc, cam);
      renderer.setRenderTarget(old);
      gl.depthRange(dr[0], dr[1]);
      picture.value = rt.depthTexture;
      matrix.value.multiplyMatrices(cam.projectionMatrix, cam.matrixWorldInverse);
    },
  };
}
let shadow = null;
// Lets go of the shadows when another place takes over the map.
export function dropShadows() {
  for (const one of [shadow, ...(built?.grounds || [])]) one?.drop();
  shadow = SHADOW.uSh.value = null;
}
// One sun shadow picture of the buildings, and of anything in `others`, round the middle of the view. It is drawn again
// only when the view has moved on.
export function castShadows(renderer, at, size, H, others = []) {
  if (built.past) for (const g of built.grounds) g.draw(renderer, size);
  if (H > 1500) {
    SHADOW.uShOn.value = 0;
    return;
  }
  shadow ||= {
    ...sunPicture(
      [built.solid, built.former, built.since, ...built.scans].map((m) => m.geometry).concat(others),
      170,
      size,
    ),
    at: null,
  };
  SHADOW.uShOn.value = 1;
  if (shadow.at && shadow.past === built.past && Math.hypot(at[0] - shadow.at[0], at[1] - shadow.at[1]) < 45) return;
  shadow.meshes[1].visible = built.past;
  shadow.meshes[2].visible = !built.past;
  shadow.draw(renderer, at, SHADOW.uSh, SHADOW.uShM);
  shadow.at = at;
  shadow.past = built.past;
}
// The shadow of a former building on the ground. The ground is a picture with today's shadows already in it, so this is laid
// over it, and darkens it as much as pipeline/landscape/ground.py does.
function groundShadow(geometry, box) {
  const s = U.uSun.value,
    long = (box[5] - box[2]) / s.z, // how far the shadow reaches, for each unit of the sun's direction
    ends = [0, 1].map((k) => [
      box[k] - Math.max(0, s.getComponent(k) * long) - 2,
      box[k + 3] - Math.min(0, s.getComponent(k) * long) + 2,
    ]),
    [nx, ny] = ends.map(([a, b]) => Math.ceil((b - a) / 2)),
    at = [],
    ix = [];
  for (let j = 0; j <= ny; j++)
    for (let i = 0; i <= nx; i++) {
      const x = ends[0][0] + ((ends[0][1] - ends[0][0]) * i) / nx,
        y = ends[1][0] + ((ends[1][1] - ends[1][0]) * j) / ny;
      at.push(x, y, elevFlat(x, y));
      if (i < nx && j < ny) {
        const q = j * (nx + 1) + i;
        ix.push(q, q + 1, q + nx + 2, q, q + nx + 2, q + nx + 1);
      }
    }
  const g = new THREE.BufferGeometry();
  g.setAttribute('position', new THREE.Float32BufferAttribute(at, 3));
  g.setIndex(ix);
  const middle = [0, 1, 2].map((k) => (box[k] + box[k + 3]) / 2),
    R = Math.hypot(...[0, 1, 2].map((k) => box[k + 3] - box[k])) / 2 + 1,
    uniforms = { ...U, uOwn: { value: null }, uOwnM: { value: new THREE.Matrix4() }, uSoft: { value: 0.35 / R } },
    mesh = new THREE.Mesh(
      g,
      new THREE.ShaderMaterial({
        glslVersion: THREE.GLSL3,
        vertexShader: `uniform mat4 uOwnM; out vec3 vP,vQ;
void main(){ vP=position; vQ=(uOwnM*vec4(position,1.)).xyz*.5+.5; gl_Position=projectionMatrix*modelViewMatrix*vec4(position+vec3(0.,0.,.06),1.); gl_Position.z-=.00006*gl_Position.w; }`,
        fragmentShader: `precision highp float; precision highp sampler2DShadow;
${GLSL}
uniform sampler2DShadow uOwn; uniform float uSoft; in vec3 vP,vQ; out vec4 o;
void main(){
  if(max(abs(vQ.x-.5),abs(vQ.y-.5))>.5) discard;
  float s=0.; for(int i=0;i<16;i++){ float a=float(i)*2.4; s+=1.-texture(uOwn,vec3(vQ.xy+vec2(cos(a),sin(a))*sqrt((float(i)+.5)/16.)*uSoft,vQ.z-.0004)); }
  vec3 sun=uSunCol*.72, sky=uSky*.52, dark=(sun*.34+sky)/(sun+sky); float d=distance(vP,uEye)/uHazeD;
  o=vec4(mix(vec3(1.),dark,s/16.*exp(-d*d)),1.);
}`,
        transparent: true,
        depthWrite: false,
        blending: THREE.CustomBlending, // what is there already, times this
        blendSrc: THREE.ZeroFactor,
        blendDst: THREE.SrcColorFactor,
        blendSrcAlpha: THREE.ZeroFactor,
        blendDstAlpha: THREE.OneFactor,
        uniforms,
      }),
    );
  mesh.frustumCulled = false;
  mesh.name = 'ground-shadow';
  mesh.visible = false;
  let own = null;
  return {
    mesh,
    draw(renderer, size) {
      if (own) return;
      own = sunPicture([geometry], R, size);
      own.draw(renderer, middle, uniforms.uOwn, uniforms.uOwnM);
    },
    drop: () => own?.drop(),
  };
}
// The smallest shape without dents that goes round some points, and whether a point is in it.
function around(points) {
  const cross = (o, a, b) => (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0]),
    side = (list) => {
      const r = [];
      for (const p of list) {
        while (r.length > 1 && cross(r.at(-2), r.at(-1), p) <= 0) r.pop();
        r.push(p);
      }
      return r.slice(0, -1);
    },
    sorted = points.sort((a, b) => a[0] - b[0] || a[1] - b[1]),
    ring = [...side(sorted), ...side(sorted.toReversed())];
  return (x, y) => ring.every((p, i) => cross(p, ring[(i + 1) % ring.length], [x, y]) >= 0);
}
// Worn stone has no flat faces, and nor has a model that was shaded smooth (`rounded`), so light runs smoothly over every edge
// but a sharp one. Long grass is lit from above, or half of every tuft would be black.
const WORN = ['carved', 'carvedred', 'weathered', 'palegranite', 'wetrock'],
  BLADES = ['longgrass', 'drygrass'],
  SHARP = Math.cos((50 * Math.PI) / 180);
function soften(mats, mat, fid, rounded, pos, nor, n) {
  const worn = new Set(WORN.map((k) => mats.indexOf(k))),
    smooth = (t) => worn.has(mat[t]) || rounded.has(fid[t]),
    blades = new Set(BLADES.map((k) => mats.indexOf(k))),
    corners = new Map(); // every face at each point, to the nearest half millimetre
  const key = (i) => `${Math.round(pos[i] * 2000)},${Math.round(pos[i + 1] * 2000)},${Math.round(pos[i + 2] * 2000)}`;
  for (let t = 0; t < n; t++)
    if (blades.has(mat[t]))
      for (let i = t * 9; i < t * 9 + 9; i += 3) {
        const x = nor[i] * 0.45,
          y = nor[i + 1] * 0.45,
          l = Math.hypot(x, y, 0.9);
        nor.set([x / l, y / l, 0.9 / l], i);
      }
    else if (smooth(t))
      for (let i = t * 9; i < t * 9 + 9; i += 3) {
        const k = key(i),
          at = corners.get(k);
        if (at) at.push(t);
        else corners.set(k, [t]);
      }
  const flat = nor.slice(),
    size = (t) => {
      const [a, b, c, d, e, f] = [3, 4, 5, 6, 7, 8].map((k) => pos[t * 9 + k] - pos[t * 9 + (k % 3)]);
      return Math.hypot(b * f - c * e, c * d - a * f, a * e - b * d);
    };
  for (let t = 0; t < n; t++) {
    if (!smooth(t) || blades.has(mat[t])) continue; // grass beside a rounded stone is lit from above already
    const [x, y, z] = flat.subarray(t * 9, t * 9 + 3);
    for (let i = t * 9; i < t * 9 + 9; i += 3) {
      const sum = [0, 0, 0];
      for (const o of corners.get(key(i))) {
        const [u, v, w] = flat.subarray(o * 9, o * 9 + 3);
        if (x * u + y * v + z * w < SHARP) continue;
        const k = size(o);
        sum[0] += u * k;
        sum[1] += v * k;
        sum[2] += w * k;
      }
      const l = Math.hypot(...sum);
      if (l > 0) nor.set([sum[0] / l, sum[1] / l, sum[2] / l], i);
    }
  }
}
export async function loadBuilt(size) {
  const J = await json('built.json'),
    pi = unpack(J.pos, Int16Array),
    uv = unpack(J.uv, Int16Array),
    org = J.org,
    mat = unpack(J.mat, Uint8Array),
    fid = unpack(J.fid, Uint16Array),
    n = J.n,
    photographs = await Promise.all((J.pictures || []).map(photograph));
  const S = surfaces(J.mats, size),
    pos = new Float32Array(n * 9),
    U2 = new Float32Array(n * 6),
    nor = new Float32Array(n * 9),
    mm = new Float32Array(n * 3);
  for (let i = 0; i < n * 3; i++) {
    const q = org[fid[(i / 3) | 0]],
      [a, b] = toFlat(q[0] + pi[i * 3] / q[3], q[1] + pi[i * 3 + 1] / q[3]);
    pos[i * 3] = a;
    pos[i * 3 + 1] = b;
    pos[i * 3 + 2] = q[2] + pi[i * 3 + 2] / q[3];
    const s = S.scale[mat[(i / 3) | 0]] || [1, 1];
    U2[i * 2] = (uv[i * 2] / q[4]) * s[0];
    U2[i * 2 + 1] = (uv[i * 2 + 1] / q[4]) * s[1];
    mm[i] = mat[(i / 3) | 0];
  }
  const a = new THREE.Vector3(),
    b = new THREE.Vector3(),
    c = new THREE.Vector3();
  for (let t = 0; t < n; t++) {
    a.fromArray(pos, t * 9);
    b.fromArray(pos, t * 9 + 3).sub(a);
    c.fromArray(pos, t * 9 + 6).sub(a);
    b.cross(c).normalize();
    for (let k = 0; k < 3; k++) b.toArray(nor, t * 9 + k * 3);
  }
  soften(J.mats, mat, fid, new Set(J.rounded), pos, nor, n);
  const glass = J.mats.indexOf('glass'),
    inside = new Set(J.ids.map((k, i) => (k.startsWith('inside-') ? i : -1))),
    former = new Set(J.ids.map((k, i) => (k.startsWith('former-') ? i : -1))),
    idx = { solid: [], glass: [], former: [], formerGlass: [], since: [], scans: photographs.map(() => []) },
    box = J.ids.map(() => [1e9, 1e9, 1e9, -1e9, -1e9, -1e9]);
  for (let t = 0; t < n; t++) {
    const q = box[fid[t]];
    for (let k = 0; k < 9; k++) {
      const v = pos[t * 9 + k],
        m = k % 3;
      if (v < q[m]) q[m] = v;
      if (v > q[m + 3]) q[m + 3] = v;
    }
  }
  // Where each former building stood. Benches, signs and plants that are there now can't have been there with it.
  const stood = [...former]
      .filter((f) => f >= 0)
      .map((f) => {
        const ends = new Map(); // the lowest and highest point in each half metre from west to east, as there are very many
        for (let t = 0; t < n; t++)
          if (fid[t] === f)
            for (let k = t * 9; k < t * 9 + 9; k += 3) {
              const x = Math.floor(pos[k] * 2),
                e = ends.get(x);
              if (!e) ends.set(x, [k, k]);
              else if (pos[k + 1] < pos[e[0] + 1]) e[0] = k;
              else if (pos[k + 1] > pos[e[1] + 1]) e[1] = k;
            }
        return { box: box[f], has: around([...ends.values()].flat().map((k) => [pos[k], pos[k + 1]])) };
      }),
    inFormer = (x, y) => stood.some((f) => f.has(x, y)),
    since = new Set(
      J.ids.map((k, i) => {
        const [w, s, , e, n] = box[i];
        return /^n\d+$/.test(k) && !J.info[k] && inFormer((w + e) / 2, (s + n) / 2) ? i : -1; // furniture has no facts
      }),
    );
  for (let t = 0; t < n; t++) {
    if (inside.has(fid[t])) continue;
    const pane = glass >= 0 && mat[t] === glass,
      standing = since.has(fid[t]) ? idx.since : pane ? idx.glass : idx.solid,
      ours = former.has(fid[t]) ? (pane ? idx.formerGlass : idx.former) : standing,
      ix = idx.scans[mat[t] - J.mats.length] || ours; // the numbers after the materials are the pictures of scans
    ix.push(t * 3, t * 3 + 1, t * 3 + 2);
  }
  const attr = {
    position: new THREE.BufferAttribute(pos, 3),
    aUv: new THREE.BufferAttribute(U2, 2),
    aN: new THREE.BufferAttribute(nor, 3),
    aMat: new THREE.BufferAttribute(mm, 1),
  };
  const group = new THREE.Group(),
    mk = (ix, o, name) => {
      const g = new THREE.BufferGeometry();
      for (const k in attr) g.setAttribute(k, attr[k]);
      g.setIndex(ix);
      const m = new THREE.ShaderMaterial({
        glslVersion: THREE.GLSL3,
        vertexShader: VS,
        fragmentShader: o.photo ? SCAN : numbered(FS, J.mats),
        side: o.side ?? THREE.FrontSide,
        transparent: !!o.t,
        depthWrite: !o.t || !!o.w,
        uniforms: {
          ...U,
          ...SHADOW,
          uMap: { value: S.map },
          uPhoto: { value: o.photo ?? null },
          uHot: { value: 0 },
          uInside: { value: o.i ? 1 : 0 },
          uLift: { value: o.l ?? 0 },
        },
      });
      const M = new THREE.Mesh(g, m);
      M.frustumCulled = false;
      M.name = name;
      M.renderOrder = o.r ?? 1;
      group.add(M);
      return M;
    };
  const solid = mk(idx.solid, {}, 'solid'),
    gl = mk(idx.glass, { t: 1, side: THREE.DoubleSide, r: 6 }, 'glass'),
    gone = mk(idx.former, {}, 'former'),
    goneGlass = mk(idx.formerGlass, { t: 1, side: THREE.DoubleSide, r: 6 }, 'former-glass'),
    now = mk(idx.since, {}, 'since'),
    hot = mk([], { l: 0.00002, r: 3 }, 'hot'),
    side = THREE.DoubleSide, // a scan is only a skin, with holes in it
    scans = photographs.map((photo, i) => mk(idx.scans[i], { photo, side }, 'scan')),
    hotScan = photographs.length ? mk([], { photo: photographs[0], side, l: 0.00002, r: 3 }, 'hot-scan') : null;
  // Rooms go over everything else, which a veil makes faint. They only hide each other.
  const veil = new THREE.Mesh(
      new THREE.PlaneGeometry(2, 2),
      new THREE.ShaderMaterial({
        glslVersion: THREE.GLSL3,
        vertexShader: 'void main(){ gl_Position=vec4(position.xy,0.,1.); }',
        fragmentShader: 'precision highp float; out vec4 o; void main(){ o=vec4(.93,.94,.92,.62); }',
        transparent: true,
        depthTest: false,
        depthWrite: false,
      }),
    ),
    rooms = mk([], { t: 1, w: 1, i: 1, r: 21 }, 'rooms');
  veil.frustumCulled = veil.visible = rooms.visible = false;
  veil.renderOrder = 20;
  group.add(veil);
  rooms.onBeforeRender = (renderer) => {
    renderer.state.buffers.depth.setMask(true);
    renderer.clearDepth();
  };
  for (const m of [hot, hotScan]) if (m) m.material.uniforms.uHot.value = 1;
  gone.visible = goneGlass.visible = false;
  const grounds = stood.map((f) => groundShadow(gone.geometry, f.box));
  for (const { mesh } of grounds) group.add(mesh);
  // How far a face is along a ray, less than 0 if the ray meets its back, or infinity if it misses
  const strike = (t, o, d) => {
    const p = pos,
      i = t * 9,
      e1 = [p[i + 3] - p[i], p[i + 4] - p[i + 1], p[i + 5] - p[i + 2]],
      e2 = [p[i + 6] - p[i], p[i + 7] - p[i + 1], p[i + 8] - p[i + 2]],
      h = [d[1] * e2[2] - d[2] * e2[1], d[2] * e2[0] - d[0] * e2[2], d[0] * e2[1] - d[1] * e2[0]],
      A = e1[0] * h[0] + e1[1] * h[1] + e1[2] * h[2];
    if (Math.abs(A) < 1e-9) return Infinity;
    const s = [o[0] - p[i], o[1] - p[i + 1], o[2] - p[i + 2]],
      u = (s[0] * h[0] + s[1] * h[1] + s[2] * h[2]) / A;
    if (u < 0 || u > 1) return Infinity;
    const Q = [s[1] * e1[2] - s[2] * e1[1], s[2] * e1[0] - s[0] * e1[2], s[0] * e1[1] - s[1] * e1[0]],
      v = (d[0] * Q[0] + d[1] * Q[1] + d[2] * Q[2]) / A;
    if (v < 0 || u + v > 1) return Infinity;
    const T = (e2[0] * Q[0] + e2[1] * Q[1] + e2[2] * Q[2]) / A;
    return T <= 0 ? Infinity : A < 0 ? -T : T;
  };
  built = {
    group,
    ids: J.ids,
    info: J.info,
    box,
    pos,
    fid,
    former: gone,
    since: now,
    solid,
    scans,
    grounds,
    inFormer,
    n,
    past: false,
    // Former buildings as they were, or what is there now
    showPast(on) {
      this.past = gone.visible = goneGlass.visible = on;
      now.visible = !on;
      for (const { mesh } of grounds) mesh.visible = on;
    },
    highlight(id) {
      const s = [];
      if (id)
        for (let t = 0; t < n; t++) {
          const k = J.ids[fid[t]];
          if (k === id || k.startsWith(id + '/')) s.push(t * 3, t * 3 + 1, t * 3 + 2);
        }
      const photo = photographs[mat[(s[0] / 3) | 0] - J.mats.length]; // a scan is a feature by itself
      hot.geometry.setIndex(photo ? [] : s);
      hotScan?.geometry.setIndex(photo ? s : []);
      if (photo) hotScan.material.uniforms.uPhoto.value = photo;
    },
    // The rooms with this name, or none
    showInside(id) {
      const s = [];
      if (id) for (let t = 0; t < n; t++) if (J.ids[fid[t]] === id) s.push(t * 3, t * 3 + 1, t * 3 + 2);
      rooms.geometry.setIndex(s);
      veil.visible = rooms.visible = s.length > 0;
    },
    pick(o, d, max) {
      // nearest face along a ray
      let best = max,
        hit = -1;
      for (let f = 0; f < J.ids.length; f++) {
        if (hidden(f)) continue;
        const q = box[f];
        let lo = 0,
          hi = best;
        for (let k = 0; k < 3; k++) {
          const i = 1 / d[k],
            a1 = (q[k] - 0.3 - o[k]) * i,
            b1 = (q[k + 3] + 0.3 - o[k]) * i;
          lo = Math.max(lo, Math.min(a1, b1));
          hi = Math.min(hi, Math.max(a1, b1));
        }
        if (lo > hi) continue;
        for (let t = first[f]; t < last[f]; t++) {
          if (fid[t] !== f) continue;
          const T = Math.abs(strike(t, o, d));
          if (T > 0.5 && T < best) {
            best = T;
            hit = f;
          }
        }
      }
      return hit < 0 ? null : { id: J.ids[hit], t: best };
    },
    // How far to go from a point that is inside of a building to have `clear` metres between it and the last wall, or 0
    wayOut(o, d, clear) {
      let far = 0;
      for (let tries = 0; tries < 60; tries++) {
        const at = o.map((v, k) => v + d[k] * far),
          f = J.ids.findIndex((_, i) => !hidden(i) && at.every((v, k) => v > box[i][k] && v < box[i][k + 3]) && within(i, at));
        if (f < 0) {
          if (
            !far ||
            this.wayOut(
              at.map((v, k) => v + d[k] * clear),
              d,
              0,
            ) === 0
          )
            return far && far + clear;
          far += clear; // it is in the next wall
          continue;
        }
        let next = Infinity;
        for (let t = first[f]; t < last[f]; t++) if (fid[t] === f) next = Math.min(next, Math.abs(strike(t, at, d)));
        if (next === Infinity) break;
        far += next + 0.01;
      }
      return far;
    },
  };
  const hidden = (f) => inside.has(f) || (built.past ? since : former).has(f);
  // Whether a point is in the solid part of a building: more faces above it show their backs than their fronts. So the
  // space under an arch isn't, and it doesn't matter that parts of a building can overlap.
  function within(f, o) {
    let backs = 0;
    for (let t = first[f]; t < last[f]; t++) {
      if (fid[t] !== f) continue;
      const T = strike(t, o, [0, 0, 1]);
      if (T !== Infinity) backs -= Math.sign(T);
    }
    return backs > 0;
  }
  const first = J.ids.map(() => n),
    last = J.ids.map(() => 0);
  for (let t = 0; t < n; t++) {
    const f = fid[t];
    if (t < first[f]) first[f] = t;
    if (t + 1 > last[f]) last[f] = t + 1;
  }
  return built;
}

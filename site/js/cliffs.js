// Cliffs, drawn from a height every metre over ground that is kept below them. The survey has nothing smaller, so the
// cracks between columns, and the lines where one flow of lava lies on another, are made up.
import * as THREE from '../lib/three.js';
import { toFlat, unpack, json } from './frame.js';
import { U, GLSL } from './light.js';

const VS = `in vec3 aN; in vec4 aC; out vec3 vP,vN; out vec4 vC; out float vSplit;
void main(){ vP=position; vN=vec3(aN.xy,sqrt(max(.02,1.-dot(aN.xy,aN.xy)))); vC=aC; vSplit=aN.z; gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.); }`;
// `vC` is the colour of the ground with sunlight already on it, and how much of it is rock. `vSplit` is 1 where the rock splits
// into columns.
const FS = `precision highp float; in vec3 vP,vN; in vec4 vC; in float vSplit; out vec4 o;
${GLSL}
float h3(vec3 p){ p=fract(p*.1031); p+=dot(p,p.zyx+31.32); return fract((p.x+p.y)*p.z); }
float n3(vec3 p){ vec3 i=floor(p),f=fract(p); f=f*f*(3.-2.*f); vec2 e=vec2(0.,1.);
  return mix(mix(mix(h3(i),h3(i+e.yxx),f.x),mix(h3(i+e.xyx),h3(i+e.yyx),f.x),f.y),mix(mix(h3(i+e.xxy),h3(i+e.yxy),f.x),mix(h3(i+e.xyy),h3(i+e.yyy),f.x),f.y),f.z); }
float j(float i,float k){ return i+.42*h3(vec3(i,k,3.)); }
float lie(float i){ return i+.8*h3(vec3(i,6.,4.)); }
void main(){
  vec3 n=normalize(vN); float d=distance(uEye,vP), wild=n3(vP*.9)*.6+n3(vP*.23)*.8-.7, rock=smoothstep(.10,.38,vC.a+wild*.3);
  if(vC.a+wild*.2<.10) discard;
  float near=smoothstep(520.,150.,d)*mix(.12,1.,smoothstep(.74,.55,n.z)), close=smoothstep(110.,30.,d);
  // One flow lies on another, and some are many times as thick as others. Grass grows along some of the lines between them
  float flow=(vP.z+5.*n3(vec3(vP.xy*.012,1.))+.8*n3(vP*.21))/11., layer=floor(flow), low=lie(layer), high=lie(layer+1.);
  if(flow<low){ layer-=1.; high=low; low=lie(layer); }
  float kind=h3(vec3(layer,2.,9.)), gap=min(flow-low,high-flow)*11., grassy=h3(vec3(flow-low<high-flow?layer:layer+1.,8.,1.));
  // Columns stand side by side along the face, which is taken to look one of eight ways
  float turn=floor((atan(n.y,n.x)+.5*(n3(vP*.11)-.5))/.7854+.5)*.7854, wide=mix(.55,1.25,kind); vec2 along=vec2(-sin(turn),cos(turn));
  float s=dot(vP.xy,along)/wide+layer*17.3+mix(1.6,.5,kind)*(n3(vP*vec3(.35,.35,.22))-.5), i=floor(s), left=j(i,layer), right=j(i+1.,layer);
  if(s<left){ i-=1.; right=left; left=j(i,layer); }
  float who=h3(vec3(i,layer,5.)), over=(s-left)/(right-left)*2.-1., crack=smoothstep(.13,.0,min(s-left,right-s)*wide)*near;
  float block=vP.z/mix(.7,1.9,who)+who*31., split=min(fract(block),1.-fract(block)), which=mix(.5,h3(vec3(i,layer,floor(block))),vSplit);
  crack=max(crack,.6*smoothstep(.05,.0,split)*near*step(.3,which))*vSplit;
  vec3 t=normalize(n+vec3(along*over*.55*vSplit+n.xy*(which-.5)*.5,0.)*near*rock+(vec3(n3(vP*2.3),n3(vP*2.3+9.),n3(vP*2.3+4.))-.5)*.7*near*rock+(vec3(n3(vP*9.),n3(vP*9.+9.),n3(vP*9.+4.))-.5)*.5*close*rock);
  float lit=(.6+max(dot(t,uSun),0.))/(.6+max(dot(n,uSun),0.));
  vec3 c=vC.rgb*mix(1.,clamp(lit,.5,1.6),rock);
  c*=mix(1.,(.88+.24*which)*(1.-.42*crack),rock*near);
  c*=mix(1.,(.3+.62*n3(vP*vec3(.6,.6,.09))+.62*n3(vP*vec3(.08,.08,.2)))*(.8+.4*kind),rock*.9); // stains down the face, and flows of different shades
  float ledge=smoothstep(1.,.1,gap+1.1*n3(vP*.5)-.4)*rock*smoothstep(.3,.5,n.z+.25*wild)*smoothstep(.35,.6,grassy)*vSplit; // soil and grass where two flows meet
  c=mix(c,vec3(.33,.345,.20)*(.35+dot(vC.rgb,vec3(1.))),ledge*(.25+.5*n3(vP*1.7)));
  o=vec4(haze(c,vP),1.);
}`;

export async function loadCliffs() {
  const J = await json('landscape/cliffs.json'),
    at = unpack(J.at, Uint8Array),
    height = unpack(J.height, Uint16Array),
    lean = unpack(J.lean, Int8Array),
    colour = unpack(J.colour, Uint8Array),
    rock = unpack(J.rock, Uint8Array),
    columns = unpack(J.columns ?? J.rock, Uint8Array), // a landscape made before 29 December 2026 has none
    group = new THREE.Group(),
    side = J.square + 1,
    mat = new THREE.ShaderMaterial({
      glslVersion: THREE.GLSL3,
      vertexShader: VS,
      fragmentShader: FS,
      side: THREE.DoubleSide,
      polygonOffset: true, // in front of the ground where the two run into each other
      polygonOffsetFactor: -1,
      polygonOffsetUnits: -4,
      uniforms: U,
    }),
    squares = J.squares.map(([left, up, first, count]) => {
      const p = new Float32Array(count * 3),
        n = new Int8Array(count * 4),
        c = new Uint8Array(count * 4),
        index = [],
        place = new Int32Array(side * side).fill(-1); // which height is at each corner of the square, if any
      let low = Infinity,
        high = -Infinity;
      for (let k = 0; k < count; k++) {
        const i = first + k,
          x = at[i * 2],
          y = at[i * 2 + 1],
          z = J.low + height[i] / 100;
        p.set([...toFlat(J.west + (left + x) * J.size, J.north + (up - y) * J.size), z], k * 3);
        n.set([lean[i * 2], lean[i * 2 + 1], columns[i] >> 1, 0], k * 4);
        c.set([colour[i * 3], colour[i * 3 + 1], colour[i * 3 + 2], rock[i]], k * 4);
        place[y * side + x] = k;
        low = Math.min(low, z);
        high = Math.max(high, z);
      }
      for (let y = 0; y < side - 1; y++)
        for (let x = 0; x < side - 1; x++) {
          const a = place[y * side + x],
            b = place[y * side + x + 1],
            e = place[(y + 1) * side + x],
            f = place[(y + 1) * side + x + 1];
          if (a < 0 || b < 0 || e < 0 || f < 0) continue;
          // The way across that is more level keeps the edge of a cliff straight
          if (Math.abs(p[a * 3 + 2] - p[f * 3 + 2]) < Math.abs(p[b * 3 + 2] - p[e * 3 + 2])) index.push(a, e, f, a, f, b);
          else index.push(a, e, b, b, e, f);
        }
      const g = new THREE.BufferGeometry();
      g.setAttribute('position', new THREE.BufferAttribute(p, 3));
      g.setAttribute('aN', new THREE.BufferAttribute(n, 4, true));
      g.setAttribute('aC', new THREE.BufferAttribute(c, 4, true));
      g.setIndex(index);
      const mesh = new THREE.Mesh(g, mat),
        half = J.square / 2;
      mesh.frustumCulled = false; // the camera is MapLibre's, so three.js can't tell what is in view
      group.add(mesh);
      const [u, v] = toFlat(J.west + (left + half) * J.size, J.north + (up - half) * J.size);
      return { mesh, u, v, z: (low + high) / 2, reach: Math.hypot(half * 1.5, (high - low) / 2) };
    });
  return {
    group,
    update(planes) {
      for (const { mesh, u, v, z, reach } of squares)
        mesh.visible = planes.every((p) => p[0] * u + p[1] * v + p[2] * z + p[3] > -reach);
    },
  };
}

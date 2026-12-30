// Cliffs, drawn from a height every metre over ground that is kept below them. The survey has nothing smaller, so the columns,
// the broken rock between them, the stains and the ledges of grass are made up, to look like photographs of basalt.
// So are the layers of mudstone, sandstone and the like, which look like photographs of the red cliffs of Devon.
import * as THREE from '../lib/three.js';
import { toFlat, unpack, json } from './frame.js';
import { U, GLSL } from './light.js';

const VS = `in vec4 aN,aC; in vec3 aE; uniform float uReach; out vec3 vP,vN,vE; out vec4 vC; out float vSplit,vBelow;
void main(){ vP=position; vN=vec3(aN.xy,sqrt(max(.02,1.-dot(aN.xy,aN.xy)))); vC=aC; vE=aE; vSplit=aN.z; vBelow=aN.w*uReach; gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.); }`;
// `vC` is the colour of the rock with sunlight already on it, and how much of the ground is rock. `vE` is the colour of the earth
// and grass there. `vSplit` is 1 where the rock is all upright columns, about a half where some layers are,
// a tenth where the rock lies in level beds and has no columns, and 0 where it is only broken.
// `vBelow` is how many metres it is up to the top of a row of tall columns.
const FS = `precision highp float; uniform float uWide; uniform vec2 uLean; in vec3 vP,vN,vE; in vec4 vC; in float vSplit,vBelow; out vec4 o;
${GLSL}
float h3(vec3 p){ p=fract(p*.1031); p+=dot(p,p.zyx+31.32); return fract((p.x+p.y)*p.z); }
vec3 h33(vec3 p){ p=fract(p*vec3(.1031,.1030,.0973)); p+=dot(p,p.yxz+33.33); return fract((p.xxy+p.yxx)*p.zyx); }
float n3(vec3 p){ vec3 i=floor(p),f=fract(p); f=f*f*(3.-2.*f); vec2 e=vec2(0.,1.);
  return mix(mix(mix(h3(i),h3(i+e.yxx),f.x),mix(h3(i+e.xyx),h3(i+e.yyx),f.x),f.y),mix(mix(h3(i+e.xxy),h3(i+e.yxy),f.x),mix(h3(i+e.xyy),h3(i+e.yyy),f.x),f.y),f.z); }
// Broken rock: which way the block here leans, and how close its edge is.
vec4 block(vec3 p){ vec3 i=floor(p-.5), f=p-i, who=vec3(0.); float a=9.,b=9.;
  for(int k=0;k<8;k++){ vec3 g=vec3(k&1,(k>>1)&1,k>>2), r=h33(i+g), v=g+.15+.7*r-f; float d=dot(v,v); if(d<a){ b=a; a=d; who=r; } else b=min(b,d); }
  return vec4(who-.5,sqrt(b)-sqrt(a)); }
float j(float i,float k){ return i+.42*h3(vec3(i,k,3.)); }
float lie(float i){ return i+.8*h3(vec3(i,6.,4.)); }
void main(){
  vec3 n=normalize(vN); float d=distance(uEye,vP), far=smoothstep(900.,250.,d), near=smoothstep(420.,140.,d), close=smoothstep(110.,30.,d);
  float big=n3(vP*.21), mid=n3(vP*.8), fine=n3(vP*2.9), ledges=n3(vP*vec3(.13,.13,.55)+7.);
  // Rock shows where it is steep. Grass takes hold wherever it is less so, in tongues and along ledges, with a ragged edge
  float hair=n3(vP*vec3(4.,4.,.9)), bare=vC.a+(big-.5)*.55+(mid-.5)*.5+(fine-.5)*.35*far+(hair-.5)*.4*near-smoothstep(.52,.8,ledges+(mid-.5)*.3)*smoothstep(.15,.6,n.z)*.6*(1.-smoothstep(.75,1.,vSplit));
  if(vC.a+(big-.5)*.3+(mid-.5)*.2<.12) discard;
  float rock=smoothstep(.36,.36+mix(.22,.07,near),bare);
  // One flow lies on another. The lower part of a flow cooled slowly into columns, and the rest of it into broken rock
  float flow=(vP.z+4.*n3(vec3(vP.xy*.012,1.))+.8*n3(vP*.17))/13., layer=floor(flow), low=lie(layer), high=lie(layer+1.);
  if(flow<low){ layer-=1.; high=low; low=lie(layer); }
  if(vSplit>.75) layer=0.;                                                                  // tall columns stand in one flow
  float kind=h3(vec3(layer,2.,9.)), up=(flow-low)/(high-low), some=n3(vec3(vP.xy*.022,layer*3.7));
  float reach=mix(.15,.7,kind)*smoothstep(.25,.6,some)+(vSplit-.55)*2.2*step(.75,vSplit), columns=smoothstep(.04,-.04,up-reach+(mid-.5)*.14)*step(.2,vSplit);
  // Columns stand side by side along the face, which is taken to look one of eight ways
  float turn=floor((atan(n.y,n.x)+.4*(n3(vP*.09)-.5))/.7854+.5)*.7854, wide=vSplit>.75?uWide*1.05:mix(.55,.95,kind); vec2 along=vec2(-sin(turn),cos(turn));
  vec2 foot=vP.xy-vP.z*(vSplit>.75?uLean:vec2(h3(vec3(layer,4.,1.)),h3(vec3(layer,5.,1.)))*.24-.12);   // they lean by about six degrees
  float s=dot(foot,along)/wide+layer*17.3+.22*n3(vec3(vP.xy*.5,vP.z*.12)), i=floor(s), left=j(i,layer), right=j(i+1.,layer);
  if(s<left){ i-=1.; right=left; left=j(i,layer); }
  if(vSplit>.75) columns=smoothstep(-.2,.2,vBelow+(h3(vec3(i,8.,2.))-.5)*1.4+(mid-.5)*1.2);   // broken rock lies on their uneven tops
  float side=min(s-left,right-s)*wide, over=(s-left)/(right-left)*2.-1.;
  // Pieces have fallen out of many columns, so some stand further back than their neighbours, and in their shade
  float piece=floor(vP.z/6.+h3(vec3(i,layer,5.))*9.), back=h3(vec3(i,piece,layer)), beside=h3(vec3(i+sign(over),floor(vP.z/6.+h3(vec3(i+sign(over),layer,5.))*9.),layer));
  float gap=smoothstep(.16,.0,side)*mix(.55,1.,back), shade=smoothstep(.0,.5,back-beside)*smoothstep(-.2,1.,abs(over));
  float joint=smoothstep(.035,.0,abs(fract(vP.z/mix(.35,.6,back)+back*31.)-.5)*mix(.35,.6,back))*close*.4;
  float bands=vSplit>.75?n3(vec3(i*7.,layer,vP.z*9.+n3(vP*2.)*2.))*close:0.; joint*=vSplit>.75?step(.75,h3(vec3(i,floor(vP.z/mix(.35,.6,back)+back*31.),4.))):1.;
  vec3 bent=vP+(vec3(n3(vP*1.3),n3(vP*1.3+5.),n3(vP*1.3+9.))-.5)*1.1; vec4 large=block(bent*vec3(.55,.55,.33)), small=block(bent*vec3(1.7,1.7,1.05)+large.xyz), chips=close>0.?block(mix(vP,bent,.12)*vec3(4.6,4.6,3.4)):vec4(0.,0.,0.,1.);
  float cracks=max(smoothstep(.2,.0,large.w)*.8,smoothstep(.22,.0,small.w)*.55*smoothstep(.3,.6,n3(vP*.6+2.))*mix(1.,.6,close)); cracks=max(cracks,smoothstep(.2,.0,chips.w)*.5*close);
  // Rock with no columns and no layers breaks into slanting shards. Only some of their edges show, or it would look like paving
  float broken=1.-smoothstep(.02,.06,vSplit); vec3 way=mix(vP,bent,.3), slant=vec3(dot(way,vec3(.8,.5,.35)),dot(way,vec3(-.5,.8,.1)),dot(way,vec3(-.3,-.2,.93)));
  vec4 shard=broken>0.?block(slant*vec3(.4,1.1,2.2)+3.):vec4(0.,0.,0.,1.), flake=broken*close>0.?block(slant.zxy*vec3(1.4,3.3,5.)):vec4(0.,0.,0.,1.);
  cracks=mix(cracks,max(max(smoothstep(.12,.0,large.w)*.8*smoothstep(.35,.6,n3(vP*.4+2.)),smoothstep(.1,.0,shard.w)*.65*smoothstep(.45,.65,n3(vP*.9+12.))),smoothstep(.12,.0,flake.w)*.45*close*smoothstep(.5,.7,n3(vP*1.9+7.))),broken);
  vec3 rough=(large.xyz*1.3+small.xyz*1.4+chips.xyz*1.5*close)*near+(vec3(fine,n3(vP*2.9+9.),n3(vP*2.9+4.))-.5)*.7*near+(vec3(n3(vP*9.),n3(vP*9.+9.),n3(vP*9.+4.))-.5)*.5*close;
  rough+=broken*(shard.xyz*1.5*near+flake.xyz*.9*close-chips.xyz*1.5*close-small.xyz*.8*near);
  vec3 upright=vec3(along*over*1.1*near+n.xy*(back-.5)*.4*near,0.)+(vec3(n3(vP*5.),n3(vP*5.+9.),n3(vP*5.+4.))-.5)*.35*close;
  vec3 t=normalize(n+mix(rough,upright,columns));
  float lit=clamp((.42+max(dot(t,uSun),0.))/(.42+max(dot(n,uSun),0.)),.35,1.7);
  // Weather: dark and rusty streaks run down the face, and pale lichen grows in spots
  float streak=n3(vP*vec3(.7,.7,.05)), rust=smoothstep(.5,.85,n3(vP*vec3(.5,.5,.05)+11.))*smoothstep(.45,.75,n3(vP*.045+3.)), pale=smoothstep(.55,.75,fine*.55+mid*.45+(n3(vP*7.)-.5)*.3*close);
  // Mud and sand settled in level layers. Soft ones wear back and leave a line of shade below the hard ones
  float soft=smoothstep(.04,.08,vSplit)*(1.-smoothstep(.12,.2,vSplit)), level=vP.z+2.5*n3(vec3(vP.xy*.015,3.))+.35*(mid-.5);
  float thick=n3(vec3(vP.xy*.012,level*.75)), thin=n3(vec3(vP.xy*.03,level*2.6+20.)), under=n3(vec3(vP.xy*.03,level*2.6+20.45)), hairline=n3(vec3(vP.xy*.05,level*9.));
  float runnel=n3(vec3(vP.xy*.45,level*.05)), wear=n3(vP*1.7+3.);
  float bed=.62+.36*thick+.3*thin+.16*(hairline-.5)*near, slot=smoothstep(.05,.4,under-thin)*smoothstep(.3,.65,n3(vP*vec3(.12,.12,.4)+9.))*near;
  vec3 worn=normalize(n+vec3(-n.y,n.x,0.)*(runnel-.5)*.7+vec3(0.,0.,(thin-under)*1.1)*near+(large.xyz*.45+(vec3(fine,wear,hairline)-.5)*.5)*near+small.xyz*.35*close);
  lit=mix(lit,clamp((.42+max(dot(worn,uSun),0.))/(.42+max(dot(n,uSun),0.)),.45,1.5),soft); cracks*=1.-.85*soft; pale*=1.-.8*soft;
  vec3 c=vC.rgb*mix(1.,lit,far)*mix(.62+.45*streak+.35*big,bed*(.86+.28*runnel)*(1.-.3*slot),soft);
  c*=mix(1.,mix((1.-.5*cracks)*(1.+mix(mix(.3,.1,close),.22,broken)*(large.x+small.y)+broken*(shard.y*.35+flake.x*.2*close)),(1.-.72*gap)*(1.-.42*shade)*(1.-joint)*(.82+.4*back)*(1.-.2*smoothstep(.45,.85,bands)),columns),near);
  c=mix(c,c*vec3(1.2,.98,.82),rust*mix(.8,.3,soft)); c=mix(c,dot(vC.rgb,vec3(.42))*vec3(1.18,1.17,1.1)*lit,pale*mix(.42,.3,columns));
  // Grass is tufted, and hangs over the rock below it with a line of shade. Soft rock with no grass on it goes on as it is
  float green=smoothstep(-.02,.05,vE.g-vE.r); rock=mix(rock,1.,soft*(1.-green)*smoothstep(.12,.45,vC.a));
  // Weeds and tufts of grass grow on the small ledges of broken rock
  float weed=broken*smoothstep(.55,.68,n3(vP*1.5+60.)*.45+n3(vP*5.5+70.)*.4+(big-.5)*.35+(t.z-n.z)*.15+.06)*smoothstep(.05,.3,t.z)*.8;
  c=mix(c,dot(vE,vec3(.33))*(.6+.6*n3(vP*11.))*mix(vec3(.95,1.,.5),vec3(1.2,1.05,.68),mid),weed);
  float tuft=n3(vP*vec3(1.7,1.7,1.1))*.6+n3(vP*5.5)*.4; vec3 grass=vE*(.72+.5*tuft)*mix(1.,.72,smoothstep(.12,.32,bare)*near);
  float snow=snowOn(normalize(mix(n,t,.5)),vP); grass=mix(grass,snowLit(n,1.)*(.8+.2*tuft),max(snow,uSnow*.85*smoothstep(0.,.35,n.z)));
  o=vec4(haze(mix(grass,mix(c,snowLit(n,1.),snow),rock),vP),1.);
}`;

export async function loadCliffs() {
  const J = await json('landscape/cliffs.json'),
    at = unpack(J.at, Uint8Array),
    height = unpack(J.height, Uint16Array),
    lean = unpack(J.lean, Int8Array),
    colour = unpack(J.colour, Uint8Array),
    earth = unpack(J.earth ?? J.colour, Uint8Array), // a landscape made before 29 December 2026 has none
    rock = unpack(J.rock, Uint8Array),
    columns = unpack(J.columns ?? J.rock, Uint8Array),
    below = J.below && unpack(J.below, Int8Array),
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
      uniforms: {
        ...U,
        uReach: { value: J.reach ?? 1 },
        uWide: { value: J.wide ?? 0.7 },
        uLean: { value: new THREE.Vector2(0, -0.1) },
      },
    }),
    squares = J.squares.map(([left, up, first, count]) => {
      const p = new Float32Array(count * 3),
        n = new Int8Array(count * 4),
        c = new Uint8Array(count * 4),
        e = earth.subarray(first * 3, (first + count) * 3),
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
        n.set([lean[i * 2], lean[i * 2 + 1], columns[i] >> 1, below ? below[i] : 127], k * 4);
        c.set([colour[i * 3], colour[i * 3 + 1], colour[i * 3 + 2], rock[i]], k * 4);
        place[y * side + x] = k;
        low = Math.min(low, z);
        high = Math.max(high, z);
      }
      for (let y = 0; y < side - 1; y++)
        for (let x = 0; x < side - 1; x++) {
          const a = place[y * side + x],
            b = place[y * side + x + 1],
            d = place[(y + 1) * side + x],
            f = place[(y + 1) * side + x + 1];
          if (a < 0 || b < 0 || d < 0 || f < 0) continue;
          // The way across that is more level keeps the edge of a cliff straight
          if (Math.abs(p[a * 3 + 2] - p[f * 3 + 2]) < Math.abs(p[b * 3 + 2] - p[d * 3 + 2])) index.push(a, d, f, a, f, b);
          else index.push(a, d, b, b, d, f);
        }
      const g = new THREE.BufferGeometry();
      g.setAttribute('position', new THREE.BufferAttribute(p, 3));
      g.setAttribute('aN', new THREE.BufferAttribute(n, 4, true));
      g.setAttribute('aC', new THREE.BufferAttribute(c, 4, true));
      g.setAttribute('aE', new THREE.BufferAttribute(e, 3, true));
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

// One light and one haze shared by everything drawn in 3D.
import * as THREE from '../lib/three.js';
export const U = {
  uSun: { value: new THREE.Vector3(-0.5, -0.6, 0.64) },
  uEye: { value: new THREE.Vector3() },
  uHaze: { value: new THREE.Color('#b4c6d3') },
  uHazeD: { value: 14000 },
  uS0: { value: 1 },
  uS1: { value: 1 },
  uMix: { value: 0 },
  uSunCol: { value: new THREE.Color(1.12, 1.05, 0.94) },
  uSky: { value: new THREE.Color(0.5, 0.56, 0.64) },
  uSnow: { value: 0 }, // 1 when it lies, and between while it comes and goes
  uDeepSnow: { value: 0 }, // 1 where the snow is deeper than usual
  uTime: { value: 0 },
  uWater: { value: 1 }, // how solid lakes, rivers and the sea are, because the map has its own from far off
};
export const GLSL = `
uniform vec3 uSun,uEye,uHaze,uSunCol,uSky; uniform float uHazeD,uSnow,uDeepSnow;
vec3 haze(vec3 c, vec3 p){ float d=distance(p,uEye)/uHazeD; return mix(c,uHaze,clamp(1.-exp(-d*d),0.,.9)); }
float snowHash(vec2 p){ p=fract(p*vec2(.1031,.1030)); p+=dot(p,p.yx+33.33); return fract((p.x+p.y)*p.x*43.7); }
float snowDrift(vec2 p){ vec2 i=floor(p),f=fract(p); f=f*f*(3.-2.*f); return mix(mix(snowHash(i),snowHash(i+vec2(1,0)),f.x),mix(snowHash(i+vec2(0,1)),snowHash(i+vec2(1,1)),f.x),f.y); }
// How much of a surface that faces n is white. Snow slides off what is steep, and goes first from what faces the sun.
float snowOn(vec3 n, vec3 p){ if(uSnow<=0.) return 0.; float w=snowDrift(p.xy*.4)*.6+snowDrift((p.xy+p.z)*2.1)*.4, warm=max(0.,dot(n.xy,normalize(uSun.xy)));
  return uSnow*smoothstep(.50,.72,n.z+uDeepSnow*.12-warm*mix(.16,.08,uDeepSnow)+(w-.5)*mix(.22,.12,uDeepSnow)); }
// Snow with the light on it: nearly white in the sun, and blue in the shade. ground.js has the same two colours.
vec3 snowLit(vec3 n, float sun){ return min(uSky*(.90+.12*n.z)+vec3(.58,.53,.45)*pow(max(dot(n,uSun),0.),.7)*sun,vec3(.975,.985,1.)); }
`;

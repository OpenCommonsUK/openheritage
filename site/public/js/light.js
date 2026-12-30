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
  uTime: { value: 0 },
  uWater: { value: 1 }, // how solid lakes, rivers and the sea are, because the map has its own from far off
};
export const GLSL = `
uniform vec3 uSun,uEye,uHaze,uSunCol,uSky; uniform float uHazeD;
vec3 haze(vec3 c, vec3 p){ float d=distance(p,uEye)/uHazeD; return mix(c,uHaze,clamp(1.-exp(-d*d),0.,.9)); }
`;

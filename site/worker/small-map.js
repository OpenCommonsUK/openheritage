// The small map on the front page: every place as a dot on the coast, as one light picture.
import { NEARBY, UK } from './land.js';

const WEST = -8.9,
  NORTH = 61,
  SCALE = 100 / 3; // units to a degree of longitude
const down = (latitude) => (Math.log(Math.tan(Math.PI / 4 + (latitude * Math.PI) / 360)) * 180) / Math.PI;
const at = ([longitude, latitude]) =>
  [(longitude - WEST) * SCALE, (down(NORTH) - down(latitude)) * SCALE].map((n) => Math.round(n)).join(' ');

export function smallMap(places) {
  const spots = new Set(places.filter((p) => !p.modelled).map((p) => at(p.at))); // many are too close to tell apart
  const modelled = places.filter((p) => p.modelled).map((p) => at(p.at));
  const dots = (all) => all.map((spot) => `M${spot}h0`).join(''); // a line with no length and round ends is a dot
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 362 700" fill="none" stroke-linecap="round">
<rect width="362" height="700" fill="#dfe9f1"/>
<path fill="#eceff1" d="${NEARBY}"/>
<path fill="#fff" d="${UK}"/>
<path stroke="#1a5fb4" stroke-opacity=".75" stroke-width="4.5" d="${dots([...spots])}"/>
<path stroke="#fff" stroke-width="24" d="${dots(modelled)}"/>
<path stroke="#d9480f" stroke-width="17" d="${dots(modelled)}"/>
</svg>
`;
}

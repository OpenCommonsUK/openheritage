// Clocks on buildings, which show the time where they stand. map-model.json says where each dial is, which features are its hands
// and what time they were drawn at.
import { toFlat } from './flat.js';

// Hours and minutes in the United Kingdom, wherever the visitor is. The Isle of Man and the Channel Islands keep the same time.
const LONDON = new Intl.DateTimeFormat('en-GB', { timeZone: 'Europe/London', hour: '2-digit', minute: '2-digit', hourCycle: 'h23' });
export const timeAt = (date) => LONDON.format(date).split(':').map(Number);

const MINUTE = 60_000;

// `position` is where every corner is, which the clocks change, and `box` the space that each feature takes. A place that was
// built before clocks could move has none.
export function clocksOf(J, position, feature, box) {
  const pos = position.array;
  return (J.clocks || []).map(({ hour, minute, shows, at: [x, y, z], three: [e, n] }) => {
    const [u, v] = toFlat(x, y),
      [a, b] = toFlat(x + e, y + n),
      long = Math.hypot(a - u, b - v),
      east = (a - u) / long, // towards three o'clock, as drawn
      north = (b - v) / long,
      [h, m] = shows.split(':').map(Number);
    const hand = (id, drawn) => {
      const f = J.ids.indexOf(id),
        from = feature.indexOf(f),
        to = feature.lastIndexOf(f) + 1,
        rest = pos.slice(from * 3, to * 3);
      let reach = 0;
      for (let k = 0; k < rest.length; k += 3)
        reach = Math.max(reach, Math.hypot(rest[k] - u, rest[k + 1] - v, rest[k + 2] - z));
      box[f] = [u - reach, v - reach, z - reach, u + reach, v + reach, z + reach]; // wherever it points
      // Always from where it was drawn, so that small errors don't add up. Its front and its edges would need their directions
      // turned too, but on something so flat nobody could tell.
      return (degrees) => {
        const turn = ((degrees - drawn) * Math.PI) / 180,
          c = Math.cos(turn),
          s = Math.sin(turn);
        for (let k = 0; k < rest.length; k += 3) {
          const du = rest[k] - u,
            dv = rest[k + 1] - v,
            up = rest[k + 2] - z,
            along = du * east + dv * north,
            more = along * c + up * s - along;
          pos[from * 3 + k] = rest[k] + more * east;
          pos[from * 3 + k + 1] = rest[k + 1] + more * north;
          pos[from * 3 + k + 2] = z + up * c - along * s;
        }
        position.addUpdateRange(from * 3, rest.length);
        position.needsUpdate = true;
      };
    };
    const hands = [hand(hour, 30 * h + m / 2), hand(minute, 6 * m)];
    return ([h, m]) => {
      hands[0](30 * h + m / 2);
      hands[1](6 * m);
    };
  });
}

// Sets the clocks now and on every minute, and then has the map draw one frame. There is no timer at a place with no clock, or
// while nobody can see the page. Returns what stops it.
export function runClocks({ clocks }, draw) {
  if (!clocks.length) return () => {};
  let timer;
  const set = () => {
    clearTimeout(timer);
    if (document.hidden) return;
    const time = timeAt(new Date());
    for (const clock of clocks) clock(time);
    draw();
    timer = setTimeout(set, MINUTE - (Date.now() % MINUTE) + 5);
  };
  document.addEventListener('visibilitychange', set);
  set();
  return () => {
    clearTimeout(timer);
    document.removeEventListener('visibilitychange', set);
  };
}

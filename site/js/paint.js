// Every surface is drawn here in code: no photographs are used as textures.
import * as THREE from '../lib/three.js';
let seed = 1;
export const rnd = () => (seed = (seed * 16807) % 2147483647) / 2147483647;
export const reseed = (s) => {
  seed = s;
};
const hex = (h) => [1, 3, 5].map((i) => parseInt(h.slice(i, i + 2), 16));
const shade = (h, k) =>
  `rgb(${hex(h)
    .map((v) => Math.max(0, Math.min(255, (v * k) | 0)))
    .join()})`;
function speckle(g, n, a, amt) {
  const d = g.getImageData(0, 0, n, n),
    p = d.data;
  for (let i = 0; i < p.length; i += 4) {
    const k = 1 + (rnd() - 0.5) * amt;
    p[i] *= k;
    p[i + 1] *= k;
    p[i + 2] *= k;
  }
  g.putImageData(d, 0, 0);
}
function bricks(g, n, cols, mortar, rows, per) {
  g.fillStyle = mortar;
  g.fillRect(0, 0, n, n);
  const h = n / rows,
    w = n / per;
  for (let r = 0; r < rows; r++)
    for (let c = -1; c <= per; c++) {
      g.fillStyle = shade(cols[(rnd() * cols.length) | 0], 0.88 + rnd() * 0.24);
      g.fillRect((c + (r % 2) * 0.5) * w + 0.7, r * h + 0.7, w - 1.4, h - 1.4);
    }
}
function ashlar(g, n, base, rows, per, line = 0.86) {
  const h = n / rows,
    w = n / per;
  g.fillStyle = shade(base, line);
  g.fillRect(0, 0, n, n);
  for (let r = 0; r < rows; r++)
    for (let c = -1; c <= per; c++) {
      g.fillStyle = shade(base, 0.93 + rnd() * 0.13);
      g.fillRect((c + (r % 2) * 0.5) * w + 1, r * h + 1, w - 1.5, h - 1.5);
    }
}
function slates(g, n, base, rows, per) {
  const h = n / rows,
    w = n / per;
  for (let r = 0; r < rows; r++)
    for (let c = -1; c <= per; c++) {
      const x = (c + (r % 2) * 0.5) * w;
      g.fillStyle = shade(base, 0.8 + rnd() * 0.34);
      g.fillRect(x, r * h, w, h);
      g.fillStyle = 'rgba(0,0,0,.28)';
      g.fillRect(x, (r + 1) * h - 1.6, w, 1.6);
      g.fillRect(x, r * h, 1, h);
    }
}
// Rock without courses or joints. Whatever goes over one edge comes back at the other, so that it repeats without a seam.
function rock(g, n, base, patches, marks) {
  g.fillStyle = base;
  g.fillRect(0, 0, n, n);
  const wrapped = (x, y, draw) => {
    for (const a of [-n, 0, n])
      for (const b of [-n, 0, n]) {
        g.save();
        g.translate(x + a, y + b);
        draw();
        g.restore();
      }
  };
  for (const [colour, count, size, alpha] of patches)
    for (let i = 0; i < count; i++) {
      const w = n * size * (0.4 + rnd()),
        h = w * (0.4 + rnd() * 0.6),
        turn = rnd() * 3.14;
      g.globalAlpha = alpha * (0.5 + rnd() * 0.5);
      g.fillStyle = colour;
      wrapped(rnd() * n, rnd() * n, () => {
        g.beginPath();
        g.ellipse(0, 0, w, h, turn, 0, 6.3);
        g.fill();
      });
    }
  g.globalAlpha = 1;
  if (marks) {
    g.strokeStyle = 'rgba(70,50,25,.22)'; // where a pick has been
    g.lineWidth = n / 300;
    for (let i = 0; i < 420; i++) {
      const l = n * (0.02 + rnd() * 0.03);
      wrapped(rnd() * n, rnd() * n, () => {
        g.beginPath();
        g.moveTo(0, 0);
        g.lineTo(l * 0.6, l);
        g.stroke();
      });
    }
  }
  speckle(g, n, 0, 0.14);
}
// A tuft of long grass, seen from the side. Its blades fan out from the bottom, and `dry` of them are bent over.
function tuft(g, n, colours, dry) {
  g.clearRect(0, 0, n, n);
  g.lineCap = 'round';
  for (let i = 0; i < 190; i++) {
    const back = i < 70, // the ones behind are darker
      lean = (rnd() - 0.5) * 1.9,
      x = n * (0.5 + (rnd() - 0.5) * 0.5 + lean * 0.06),
      long = n * (0.5 + rnd() * 0.5) * (1 - 0.22 * Math.abs(lean)),
      over = rnd() < dry ? 0.5 + rnd() * 0.5 : rnd() * 0.35, // how far its end hangs
      side = Math.sign(lean) || 1,
      to = [x + lean * long * 0.62 + side * over * n * 0.13, n - long * (1 - over * 0.4)],
      by = [x + lean * long * 0.22, n - long * 0.72];
    g.strokeStyle = shade(colours[(rnd() * colours.length) | 0], (back ? 0.62 : 0.9) + rnd() * 0.25);
    for (let k = 0; k < 3; k++) {
      g.lineWidth = [7, 4.5, 2.5][k];
      const t = [0.45, 0.75, 1][k], // it gets thinner towards its end
        p = (a, b, c) => (1 - t) * (1 - t) * a + 2 * t * (1 - t) * b + t * t * c;
      g.beginPath();
      g.moveTo(x, n);
      g.quadraticCurveTo(x + (by[0] - x) * t, n + (by[1] - n) * t, p(x, by[0], to[0]), p(n, by[1], to[1]));
      g.stroke();
    }
  }
}
function sash(g, x, y, w, h, frame, cols, rows, sill) {
  g.fillStyle = 'rgba(0,0,0,.35)';
  g.fillRect(x - 3, y - 3, w + 6, h + 5);
  g.fillStyle = frame;
  g.fillRect(x, y, w, h);
  const cw = w / cols,
    ch = h / rows;
  for (let i = 0; i < cols; i++)
    for (let j = 0; j < rows; j++) {
      const k = 0.7 + 0.5 * (1 - j / rows) + rnd() * 0.12;
      g.fillStyle = `rgb(${(52 * k) | 0},${(64 * k) | 0},${(74 * k) | 0})`;
      g.fillRect(x + i * cw + 2.5, y + j * ch + 2.5, cw - 5, ch - 5);
    }
  if (sill) {
    g.fillStyle = sill;
    g.fillRect(x - 6, y + h, w + 12, 8);
    g.fillRect(x - 6, y - 14, w + 12, 11);
  }
}
function blocks(g, n, cols, rows, per) {
  // squared stone, each block its own shade
  const h = n / rows,
    w = n / per;
  g.fillStyle = shade(cols[1], 0.82);
  g.fillRect(0, 0, n, n);
  for (let r = 0; r < rows; r++)
    for (let c = -1; c <= per; c++) {
      g.fillStyle = shade(cols[(rnd() * cols.length) | 0], 0.92 + rnd() * 0.16);
      g.fillRect((c + (r % 2) * 0.5) * w + 1.2, r * h + 1.2, w - 2.4, h - 2.4);
    }
}
// Old work, where no two courses or stones are the same size. Each of the `cols` is as likely as the others, and `round`
// is how much the corners have worn. Whatever goes over one edge comes back at the other.
function uneven(g, n, cols, joint, rows, per, { gap = 2, round = 4, vary = 0.4, wander = 0.25 } = {}) {
  g.fillStyle = joint;
  g.fillRect(0, 0, n, n);
  const heights = Array.from({ length: rows }, () => 1 + (rnd() - 0.5) * wander * 2),
    tall = heights.reduce((a, b) => a + b);
  let y = 0;
  for (const height of heights) {
    const h = (height / tall) * n,
      widths = Array.from({ length: per }, () => 1 + (rnd() - 0.5) * vary * 2),
      wide = widths.reduce((a, b) => a + b);
    let x = rnd() * n;
    for (const width of widths) {
      const w = (width / wide) * n;
      g.fillStyle = shade(cols[(rnd() * cols.length) | 0], 0.88 + rnd() * 0.22);
      const lift = rnd() * gap * 0.6;
      for (const at of [x, x - n]) {
        g.beginPath();
        g.roundRect(at + gap / 2, y + gap / 2 + lift, w - gap, h - gap - lift, round);
        g.fill();
      }
      x = (x + w) % n;
    }
    y += h;
  }
}
// Soft marks that the weather has left, over whatever is there already
function stains(g, n, cols, count, size, alpha) {
  for (let i = 0; i < count; i++) {
    const w = n * size * (0.3 + rnd()),
      h = w * (0.6 + rnd() * 1.6),
      x = rnd() * n,
      y = rnd() * n;
    g.globalAlpha = alpha * (0.4 + rnd() * 0.6);
    g.fillStyle = cols[(rnd() * cols.length) | 0];
    for (const a of [-n, 0, n])
      for (const b of [-n, 0, n]) {
        g.beginPath();
        g.ellipse(x + a, y + b, w, h, 0, 0, 6.3);
        g.fill();
      }
  }
  g.globalAlpha = 1;
}
function tracery(g, n, lights) {
  // pointed lights and foils cut through red stone, leaded glass behind
  g.fillStyle = '#93553f';
  g.fillRect(0, 0, n, n);
  const pane = (path) => {
    g.save();
    g.beginPath();
    path();
    g.clip();
    g.fillStyle = '#39444d';
    g.fillRect(0, 0, n, n);
    for (let i = 0; i < 260; i++) {
      g.fillStyle = ['#46606c', '#5b4a4c', '#3b5148', '#6a6550', '#33414e', '#574057'][(rnd() * 6) | 0];
      g.globalAlpha = 0.5;
      g.fillRect(rnd() * n, rnd() * n, 22, 16);
    }
    g.globalAlpha = 1;
    g.strokeStyle = 'rgba(16,18,20,.7)';
    g.lineWidth = 2;
    for (let y = 0; y < n; y += 24) {
      g.beginPath();
      g.moveTo(0, y);
      g.lineTo(n, y);
      g.stroke();
    }
    g.strokeStyle = '#2a2a28';
    g.lineWidth = 5;
    for (let y = 90; y < n; y += 92) {
      g.beginPath();
      g.moveTo(0, y);
      g.lineTo(n, y);
      g.stroke();
    }
    g.restore();
  };
  const m = n * 0.035,
    W = (n - m) / lights,
    top = lights > 2 ? 0.4 : 0.3;
  for (let i = 0; i < lights; i++) {
    const x0 = m / 2 + i * W + m / 2,
      x1 = x0 + W - m,
      c = (x0 + x1) / 2,
      w = (x1 - x0) / 2,
      t = n * (top + (lights > 2 ? 0.05 * Math.abs(i - 1.5) - 0.025 : 0));
    pane(() => {
      g.moveTo(x0, n * 0.99);
      g.lineTo(x0, t + w * 1.1);
      g.quadraticCurveTo(x0 + w * 0.1, t + w * 0.3, c, t - w * 0.25);
      g.quadraticCurveTo(x1 - w * 0.1, t + w * 0.3, x1, t + w * 1.1);
      g.lineTo(x1, n * 0.99);
    });
  }
  const foil = (x, y, r) => {
    for (let k = 0; k < 4; k++)
      pane(() => {
        const a = (k * Math.PI) / 2 + Math.PI / 4;
        g.arc(x + Math.cos(a) * r * 0.55, y + Math.sin(a) * r * 0.55 * 0.8, r * 0.52, 0, 7);
      });
  };
  if (lights > 2) {
    foil(n * 0.5, n * 0.15, n * 0.1);
    foil(n * 0.27, n * 0.3, n * 0.075);
    foil(n * 0.73, n * 0.3, n * 0.075);
  } else foil(n * 0.5, n * 0.17, n * 0.12);
}
const P = {
  // [metres per repeat across, up] or 'bay' when the mesh supplies whole window bays
  brick: [2.7, 1.8, (g, n) => bricks(g, n, ['#a4573d', '#94492f', '#ae6547', '#8b4a36', '#a55c40'], '#a08c7a', 24, 12)],
  brickwin: [
    'bay',
    0,
    (g, n) => {
      bricks(g, n, ['#a4573d', '#94492f', '#ae6547', '#8b4a36', '#a55c40'], '#a08c7a', 38, 14);
      sash(g, n * 0.34, n * 0.24, n * 0.32, n * 0.52, '#efece2', 3, 4, '#c9bda4');
    },
  ],
  stone: [3.2, 3.2, (g, n) => ashlar(g, n, '#d3c6a6', 10, 5)],
  stonewin: [
    'bay',
    0,
    (g, n) => {
      ashlar(g, n, '#cfc2a4', 10, 5);
      sash(g, n * 0.34, n * 0.24, n * 0.32, n * 0.5, '#f0ede4', 3, 4, '#ded3b8');
    },
  ],
  ashlar: [2.4, 2.4, (g, n) => ashlar(g, n, '#cfc4a8', 6, 3, 0.93)],
  redstone: [2.4, 2.4, (g, n) => blocks(g, n, ['#9c5a43', '#8e4f3b', '#a7654c', '#7f4a3a', '#a86a50'], 8, 4)],
  darkred: [2.4, 2.4, (g, n) => blocks(g, n, ['#76503f', '#6a4638', '#805a48', '#5e4035', '#875f4b'], 8, 4)],
  steetley: [3.6, 2.8, (g, n) => blocks(g, n, ['#e2d1a4', '#dac897', '#e8dab2', '#d3bf90', '#dfd0a6'], 8, 5)],
  rock: [
    2.4,
    2.4,
    (g, n) =>
      rock(g, n, '#8f8c84', [
        ['#6f6d68', 90, 0.07, 0.35],
        ['#aaa69b', 90, 0.06, 0.4],
        ['#c3c3b4', 70, 0.018, 0.6], // lichen
        ['#5d5c55', 60, 0.012, 0.5],
      ]),
  ],
  cutrock: [
    2.4,
    2.4,
    (g, n) =>
      rock(
        g,
        n,
        '#b9a27c',
        [
          ['#a38b63', 60, 0.1, 0.3],
          ['#cbb894', 60, 0.09, 0.35],
          ['#8f7a58', 40, 0.03, 0.25],
        ],
        true,
      ),
  ],
  carved: [
    2.4,
    2.4,
    (g, n) =>
      rock(g, n, '#c2b08c', [
        ['#a9966f', 70, 0.08, 0.3],
        ['#d3c4a3', 70, 0.07, 0.35],
        ['#8d8268', 60, 0.02, 0.4],
        ['#c9c9b6', 40, 0.016, 0.5], // lichen
      ]),
  ],
  carvedred: [
    1.4,
    1.4,
    (g, n) =>
      rock(g, n, '#7f6d4f', [
        ['#86523f', 45, 0.08, 0.3], // where the red stone shows
        ['#5e6239', 130, 0.06, 0.3], // moss
        ['#92835f', 90, 0.05, 0.3],
        ['#959b80', 420, 0.02, 0.24], // grey lichen, and orange
        ['#a8842f', 170, 0.02, 0.26],
        ['#b0b59c', 1300, 0.006, 0.36],
        ['#3d382b', 3000, 0.0035, 0.42], // pits
      ]),
  ],
  vermic: [
    1.6,
    1.6,
    (g, n) => {
      g.fillStyle = '#a89f8c';
      g.fillRect(0, 0, n, n);
      for (let i = 0; i < 900; i++) {
        const x = rnd() * n,
          y = rnd() * n,
          r = n * (0.008 + rnd() * 0.018);
        g.fillStyle = shade(rnd() < 0.55 ? '#5d5749' : '#d2cab6', 0.85 + rnd() * 0.3);
        g.globalAlpha = 0.8;
        g.beginPath();
        g.ellipse(x, y, r, r * (0.5 + rnd() * 0.5), rnd() * 3, 0, 7);
        g.fill();
      }
      g.globalAlpha = 1;
    },
  ],
  thatch: [
    3,
    3,
    (g, n) => {
      g.fillStyle = '#7d705a';
      g.fillRect(0, 0, n, n);
      for (let i = 0; i < 5200; i++) {
        const x = rnd() * n,
          y = rnd() * n;
        g.strokeStyle = shade(['#6b5f4b', '#8f8168', '#5a513f', '#a19376', '#75694f'][(rnd() * 5) | 0], 0.85 + rnd() * 0.3);
        g.globalAlpha = 0.7;
        g.lineWidth = 1 + rnd();
        g.beginPath();
        g.moveTo(x, y);
        g.lineTo(x + (rnd() - 0.5) * 5, y + 12 + rnd() * 26);
        g.stroke();
      }
      g.globalAlpha = 1;
    },
  ],
  whitewater: [
    3,
    3,
    (g, n) => {
      g.fillStyle = '#a9b4b2';
      g.fillRect(0, 0, n, n);
      for (let i = 0; i < 3400; i++) {
        const x = rnd() * n,
          y = rnd() * n;
        g.strokeStyle = ['#ffffff', '#f1f5f4', '#dfe7e6', '#7f8d8b', '#c6d0ce'][(rnd() * 5) | 0];
        g.globalAlpha = 0.35 + rnd() * 0.4;
        g.lineWidth = 1 + rnd() * 3;
        g.beginPath();
        g.moveTo(x, y);
        g.lineTo(x + (rnd() - 0.5) * 7, y + 6 + rnd() * 24);
        g.stroke();
      }
      g.globalAlpha = 1;
    },
  ],
  chequer: [
    1.9,
    1.9,
    (g, n) => {
      const c = n / 2;
      for (let a = 0; a < 2; a++)
        for (let b = 0; b < 2; b++) {
          const dark = (a + b) % 2;
          g.save();
          g.beginPath();
          g.rect(a * c, b * c, c, c);
          g.clip();
          g.fillStyle = dark ? '#33241a' : '#84694f';
          g.fillRect(a * c, b * c, c, c);
          for (let i = -c; i < c * 2; i += 9) {
            g.strokeStyle = shade(dark ? '#4a3526' : '#a88a6b', 0.75 + rnd() * 0.45);
            g.lineWidth = 6;
            g.beginPath();
            if (dark) {
              g.moveTo(a * c + i, b * c);
              g.lineTo(a * c + i - c, b * c + c);
            } else {
              g.moveTo(a * c + i - c, b * c);
              g.lineTo(a * c + i, b * c + c);
            }
            g.stroke();
          }
          g.restore();
        }
    },
  ],
  slats: [
    'bay',
    0,
    (g, n) => {
      g.fillStyle = '#2b2421';
      g.fillRect(0, 0, n, n);
      for (let i = 0; i < 16; i++) {
        g.fillStyle = shade('#6d5648', 0.8 + rnd() * 0.3);
        g.fillRect(0, (i * n) / 16, n, n / 34);
      }
      g.fillStyle = '#8e4f3b';
      g.fillRect(n * 0.47, 0, n * 0.06, n);
    },
  ],
  tracery: [
    'bay',
    0,
    (g, n) => {
      tracery(g, n, 4);
    },
  ],
  slate: [4, 4, (g, n) => slates(g, n, '#737577', 18, 13)],
  tile: [3.2, 3.2, (g, n) => slates(g, n, '#9a5a40', 20, 16)],
  browntile: [3.2, 3.2, (g, n) => slates(g, n, '#7d6a58', 20, 16)],
  lead: [
    3,
    3,
    (g, n) => {
      g.fillStyle = '#8f959a';
      g.fillRect(0, 0, n, n);
      for (let i = 0; i < 5; i++) {
        g.fillStyle = 'rgba(255,255,255,.18)';
        g.fillRect((i * n) / 5, 0, 3, n);
        g.fillStyle = 'rgba(0,0,0,.22)';
        g.fillRect((i * n) / 5 + 3, 0, 3, n);
      }
    },
  ],
  glass: [
    'bay',
    0,
    (g, n) => {
      g.fillStyle = '#b4c9cc';
      g.fillRect(0, 0, n, n);
      g.fillStyle = '#f4f4ee';
      for (const q of [0, 0.5]) {
        g.fillRect(q * n - 5, 0, 10, n);
      }
      g.fillRect(n - 5, 0, 5, n);
      g.fillRect(0, 0, n, 9);
      g.fillRect(0, n - 6, n, 6);
    },
  ],
  white: [
    2,
    2,
    (g, n) => {
      g.fillStyle = '#ece8dc';
      g.fillRect(0, 0, n, n);
    },
  ],
  clock: [
    'bay',
    0,
    (g, n) => {
      g.fillStyle = '#ece8dc';
      g.fillRect(0, 0, n, n);
      g.fillStyle = '#c9b78d';
      for (let i = 0; i < 7; i++)
        for (const x of [0, n - 56]) g.fillRect(x + (x && i % 2 ? 16 : 0), (i * n) / 7 + 2, i % 2 ? 40 : 56, n / 7 - 4);
      g.save();
      g.translate(n / 2, n / 2);
      g.fillStyle = '#a9c6d2';
      g.beginPath();
      g.arc(0, 0, n * 0.33, 0, 7);
      g.fill();
      g.strokeStyle = '#8d7a45';
      g.lineWidth = 7;
      g.stroke();
      g.fillStyle = '#7d6a35';
      for (let i = 0; i < 12; i++) {
        g.rotate(Math.PI / 6);
        g.fillRect(-4, -n * 0.31, 8, i % 3 == 2 ? 34 : 22);
      }
      g.strokeStyle = '#5d5030';
      g.lineCap = 'round';
      for (const [a, l, w] of [
        [-1.05, 0.17, 10],
        [0.55, 0.26, 7],
      ]) {
        g.lineWidth = w;
        g.beginPath();
        g.moveTo(0, 0);
        g.lineTo(Math.sin(a) * l * n, -Math.cos(a) * l * n);
        g.stroke();
      }
      g.restore();
    },
  ],
  timber: [
    2,
    2,
    (g, n) => {
      for (let i = 0; i < 12; i++) {
        g.fillStyle = shade('#80684c', 0.8 + rnd() * 0.35);
        g.fillRect(0, (i * n) / 12, n, n / 12 - 2);
      }
    },
  ],
  clad: [
    6,
    6,
    (g, n) => {
      g.fillStyle = '#a4a9ab';
      g.fillRect(0, 0, n, n);
      for (let i = 0; i < 24; i++) {
        g.fillStyle = `rgba(0,0,0,${i % 2 ? 0.1 : 0.02})`;
        g.fillRect((i * n) / 24, 0, n / 24, n);
      }
    },
  ],
  concrete: [
    4,
    4,
    (g, n) => {
      g.fillStyle = '#b1ada3';
      g.fillRect(0, 0, n, n);
    },
  ],
  lancet: [
    'bay',
    0,
    (g, n) => {
      // paired pointed lights in red dressings
      ashlar(g, n, '#d3c6a6', 24, 5);
      const top = n * 0.16,
        bot = n * 0.66,
        w = n * 0.13;
      const light = (x, k, c) => {
        g.fillStyle = c;
        g.beginPath();
        g.moveTo(x - k, bot);
        g.lineTo(x - k, top + k * 2.1);
        g.quadraticCurveTo(x - k, top + k * 0.7, x, top);
        g.quadraticCurveTo(x + k, top + k * 0.7, x + k, top + k * 2.1);
        g.lineTo(x + k, bot);
        g.fill();
      };
      g.fillStyle = '#a3634a';
      g.beginPath();
      g.moveTo(n * 0.2, bot + 12);
      g.lineTo(n * 0.2, n * 0.26);
      g.quadraticCurveTo(n * 0.2, n * 0.13, n * 0.5, n * 0.06);
      g.quadraticCurveTo(n * 0.8, n * 0.13, n * 0.8, n * 0.26);
      g.lineTo(n * 0.8, bot + 12);
      g.fill();
      for (const x of [0.36, 0.64]) {
        light(n * x, w + 6, '#e0d3b2');
        light(n * x, w - 4, '#39424c');
        g.strokeStyle = '#7f7a70';
        g.lineWidth = 2;
        for (let y = top + 60; y < bot; y += 26) {
          g.beginPath();
          g.moveTo(n * x - w + 5, y);
          g.lineTo(n * x + w - 5, y);
          g.stroke();
        }
      }
      g.fillStyle = '#39424c';
      g.beginPath();
      g.arc(n * 0.5, n * 0.155, n * 0.045, 0, 7);
      g.fill();
    },
  ],
  dark: [
    2,
    2,
    (g, n) => {
      g.fillStyle = '#2d2a27';
      g.fillRect(0, 0, n, n);
    },
  ],
  greenbronze: [
    1.5,
    1.5,
    (g, n) =>
      rock(g, n, '#7fb09a', [
        ['#6a9c86', 70, 0.07, 0.4],
        ['#98c4ae', 60, 0.05, 0.35],
        ['#4f7566', 40, 0.02, 0.35],
      ]),
  ],
  pane: [
    'bay',
    0,
    (g, n) => {
      const sky = g.createLinearGradient(0, 0, n * 0.35, n);
      for (const [at, colour] of [
        [0, '#8c9aa3'],
        [0.35, '#5d6a72'],
        [0.7, '#39434a'],
        [1, '#2b3338'],
      ])
        sky.addColorStop(at, colour);
      g.fillStyle = sky;
      g.fillRect(0, 0, n, n);
      g.fillStyle = 'rgba(214,226,232,.16)'; // the sky, slanting across it
      g.beginPath();
      g.moveTo(n * 0.1, n);
      g.lineTo(n * 0.55, 0);
      g.lineTo(n * 0.85, 0);
      g.lineTo(n * 0.4, n);
      g.fill();
    },
  ],
  diamonds: [
    0.6,
    0.9,
    (g, n) => {
      const cols = ['#2f363b', '#3a4349', '#272d31', '#454e52', '#33393a', '#4c5455'],
        k = n / 6;
      g.fillStyle = '#767b7c';
      g.fillRect(0, 0, n, n);
      for (let r = 0; r < 12; r++) {
        for (let c = 0; c < 6; c++) {
          const x = (c + (r % 2) / 2) * k,
            y = (r * k) / 2;
          g.fillStyle = cols[(rnd() * cols.length) | 0];
          for (const a of [x, x - n])
            for (const b of [y, y - n]) {
              g.beginPath();
              g.moveTo(a + k / 2, b + 5);
              g.lineTo(a + k - 5, b + k / 2);
              g.lineTo(a + k / 2, b + k - 5);
              g.lineTo(a + 5, b + k / 2);
              g.fill();
            }
        }
      }
    },
  ],
  oldredbrick: [
    1.5,
    1.5,
    (g, n) => {
      const cols = ['#a85e42', '#b0664a', '#a05a42', '#a9604a', '#b46f50', '#98543f'];
      uneven(g, n, cols, '#a38a76', 22, 7, { gap: 2.2, round: 3, vary: 0.2, wander: 0.14 });
      stains(g, n, ['#4e3b34', '#5e463c', '#6b5a50'], 40, 0.08, 0.22); // soot
      stains(g, n, ['#c0a892', '#bb7a58'], 60, 0.03, 0.3); // where the face or the mortar has gone
      speckle(g, n, 0, 0.18);
    },
  ],
  fadedbrick: [
    1.8,
    1.8,
    (g, n) => {
      const cols = ['#a98a78', '#b09482', '#a18270', '#b39c8c', '#a48b7e', '#987a6a'];
      uneven(g, n, cols, '#bdb2a2', 26, 8, { gap: 3, round: 3, vary: 0.2, wander: 0.14 });
      stains(g, n, ['#6b5f56', '#c9bfb0', '#857468'], 90, 0.06, 0.26);
      speckle(g, n, 0, 0.16);
    },
  ],
  limewash: [
    3,
    3,
    (g, n) => {
      g.fillStyle = '#ddd8ca';
      g.fillRect(0, 0, n, n);
      stains(g, n, ['#cdc6b4', '#e9e5da', '#c4bda9', '#e4dfd2'], 120, 0.09, 0.2);
      stains(g, n, ['#a79f8b', '#b5ad99'], 16, 0.02, 0.16); // where it has come away
      g.strokeStyle = 'rgba(96,90,76,.4)'; // cracks
      for (let i = 0; i < 9; i++) {
        let x = n * (0.1 + rnd() * 0.8),
          y = n * (0.1 + rnd() * 0.6);
        g.lineWidth = 0.8 + rnd();
        g.beginPath();
        g.moveTo(x, y);
        for (let k = 0; k < 7; k++) g.lineTo((x += (rnd() - 0.5) * n * 0.05), (y += rnd() * n * 0.04));
        g.stroke();
      }
      speckle(g, n, 0, 0.08);
    },
  ],
  darkblue: [
    2,
    2,
    (g, n) => {
      g.fillStyle = '#1f4a66';
      g.fillRect(0, 0, n, n);
      speckle(g, n, 0, 0.06);
    },
  ],
  flagstone: [
    2.4,
    2.4,
    (g, n) => {
      g.fillStyle = '#94836f';
      g.fillRect(0, 0, n, n);
      stains(g, n, ['#857563', '#a2917c', '#8c8072', '#9c8871'], 160, 0.06, 0.35);
      stains(g, n, ['#6c6154', '#b0a18d'], 90, 0.012, 0.35);
      speckle(g, n, 0, 0.16);
    },
  ],
  yellow: [
    2,
    2,
    (g, n) => {
      g.fillStyle = '#e3bd4a';
      g.fillRect(0, 0, n, n);
      speckle(g, n, 0, 0.05);
    },
  ],
  limerubble: [
    3.2,
    3.2,
    (g, n) => {
      const cols = ['#ddd4bf', '#d9cfb9', '#e0d8c4', '#d5cab1', '#dbd1ba', '#cfc4aa'];
      uneven(g, n, cols, '#aa9e82', 17, 8, { gap: 2, round: 7, vary: 0.6, wander: 0.4 });
      stains(g, n, ['#e6dcc6', '#cbbfa4', '#d8ccb2', '#b9ad93'], 170, 0.05, 0.3); // one stone runs into the next
      stains(g, n, ['#5f5a4c', '#6f6853', '#7f7762'], 120, 0.012, 0.36); // pits
      stains(g, n, ['#8a8069', '#777060'], 22, 0.12, 0.14);
      speckle(g, n, 0, 0.18);
    },
  ],
  stainedrubble: [
    3.2,
    3.2,
    (g, n) => {
      const cols = ['#cbb78f', '#c5b088', '#d6c6a2', '#b7a27c', '#c8b590', '#a3937a', '#ddd2b8', '#b3a68e', '#c2a67a'];
      uneven(g, n, cols, '#8e7e5e', 14, 7, { gap: 2.2, round: 7, vary: 0.6, wander: 0.35 });
      stains(g, n, ['#d6c6a2', '#b7a57f', '#c9b792', '#a59676'], 180, 0.055, 0.3); // one stone runs into the next
      stains(g, n, ['#3f3a30', '#544c3c', '#696049'], 120, 0.013, 0.36); // pits
      stains(g, n, ['#5a5344', '#6d6350'], 26, 0.12, 0.17); // black where the rain doesn't wash it
      speckle(g, n, 0, 0.2);
    },
  ],
  oldtile: [
    2.4,
    2.4,
    (g, n) => {
      const cols = ['#5a463b', '#524038', '#614838', '#4c3f39', '#6d4a3c', '#59483c', '#54463f'];
      uneven(g, n, cols, '#2c211d', 20, 14, { gap: 2.4, round: 2, vary: 0.12, wander: 0.05 });
      speckle(g, n, 0, 0.16);
    },
  ],
  headstone: [
    1.6,
    1.6,
    (g, n) => {
      g.fillStyle = '#c0b9a2';
      g.fillRect(0, 0, n, n);
      stains(g, n, ['#a49e87', '#d0cab4', '#9ba071', '#8b9066', '#d6d1bf'], 240, 0.05, 0.36); // green, and pale where it is dry
      stains(g, n, ['#6b6b52', '#5d5c4c', '#e2dfd0', '#a8a45e'], 150, 0.01, 0.34); // lichen
      speckle(g, n, 0, 0.22);
    },
  ],
  oldstone: [3.2, 3.2, (g, n) => ashlar(g, n, '#c2b89e', 9, 4)],
  granite: [3.2, 3.2, (g, n) => ashlar(g, n, '#8b8a84', 10, 5, 0.72)],
  oldwin: [
    'bay',
    0,
    (g, n) => {
      ashlar(g, n, '#cbbfa5', 9, 4);
      sash(g, n * 0.33, n * 0.22, n * 0.34, n * 0.52, '#e9e4d6', 2, 4, '#dcd0b4');
    },
  ],
  render: [
    3,
    3,
    (g, n) => {
      g.fillStyle = '#d9cfba';
      g.fillRect(0, 0, n, n);
    },
  ],
  balustrade: [
    'bay',
    0,
    (g, n) => {
      g.clearRect(0, 0, n, n);
      g.fillStyle = '#cfc4a8';
      g.fillRect(0, 0, n, n * 0.17);
      g.fillRect(0, n * 0.86, n, n * 0.14);
      for (let i = 0; i < 4; i++) {
        const x = ((i + 0.5) * n) / 4;
        g.beginPath();
        g.moveTo(x - 17, n * 0.16);
        g.quadraticCurveTo(x - 12, n * 0.36, x - 34, n * 0.58);
        g.quadraticCurveTo(x - 38, n * 0.74, x - 14, n * 0.87);
        g.lineTo(x + 14, n * 0.87);
        g.quadraticCurveTo(x + 38, n * 0.74, x + 34, n * 0.58);
        g.quadraticCurveTo(x + 12, n * 0.36, x + 17, n * 0.16);
        g.fill();
      }
    },
  ],
  hedge: [
    1.6,
    1.6,
    (g, n) => {
      g.fillStyle = '#2c3d22';
      g.fillRect(0, 0, n, n);
      for (let i = 0; i < 5200; i++) {
        g.fillStyle = shade('#4c6636', 0.6 + rnd() * 0.75);
        g.beginPath();
        g.ellipse(rnd() * n, rnd() * n, 5, 2.6, rnd() * 3, 0, 7);
        g.fill();
      }
    },
  ],
  grass: [
    4,
    4,
    (g, n) => {
      g.fillStyle = '#8b9862';
      g.fillRect(0, 0, n, n);
      for (let i = 0; i < 14000; i++) {
        g.fillStyle = shade(rnd() < 0.3 ? '#a8a474' : '#84945a', 0.84 + rnd() * 0.32);
        const long = 2 + rnd() * 3; // both ways round, or from afar the blades join up into stripes
        g.fillRect(rnd() * n, rnd() * n, i % 2 ? 2 : long, i % 2 ? long : 2);
      }
    },
  ],
  shortgrass: [
    4,
    4,
    (g, n) => {
      g.fillStyle = '#6d7e4b';
      g.fillRect(0, 0, n, n);
      for (let i = 0; i < 14000; i++) {
        g.fillStyle = shade(rnd() < 0.3 ? '#868c59' : '#677a48', 0.86 + rnd() * 0.28);
        const long = 2 + rnd() * 3;
        g.fillRect(rnd() * n, rnd() * n, i % 2 ? 2 : long, i % 2 ? long : 2);
      }
    },
  ],
  longgrass: [
    'bay',
    0,
    (g, n) => tuft(g, n, ['#5d7536', '#6f8840', '#83994f', '#4c622b', '#94a35f'], 0.12),
  ],
  drygrass: ['bay', 0, (g, n) => tuft(g, n, ['#a5a05f', '#b9ad78', '#8f8c50', '#7b8545', '#c9bf8e'], 0.7)],
  roughturf: [
    1.5,
    1.5,
    (g, n) => {
      g.fillStyle = '#4b5b29';
      g.fillRect(0, 0, n, n);
      for (let i = 0; i < 9000; i++) {
        const x = rnd() * n,
          y = rnd() * n,
          a = rnd() * 6.3,
          l = 8 + rnd() * 16;
        g.strokeStyle = shade(['#5f7238', '#6f8142', '#48562a', '#8b8a50'][(rnd() * 4) | 0], 0.8 + rnd() * 0.35);
        g.lineWidth = 1 + rnd() * 1.6;
        g.beginPath();
        g.moveTo(x, y);
        g.lineTo(x + Math.cos(a) * l, y + Math.sin(a) * l);
        g.stroke();
      }
    },
  ],
  blackiron: [
    1,
    1,
    (g, n) => {
      g.fillStyle = '#232627';
      g.fillRect(0, 0, n, n);
    },
  ],
  weathered: [
    1.6,
    1.6,
    (g, n) =>
      rock(g, n, '#c2ab8c', [
        ['#a9866a', 80, 0.06, 0.35],
        ['#d3bb9b', 70, 0.05, 0.4],
        ['#7a6c54', 600, 0.005, 0.45],
        ['#80814e', 110, 0.03, 0.4], // moss
      ]),
  ],
  louvre: [
    'bay',
    0,
    (g, n) => {
      g.fillStyle = '#ebe7db';
      g.fillRect(0, 0, n, n);
      g.fillStyle = '#33312d';
      g.beginPath();
      g.moveTo(n * 0.26, n * 0.86);
      g.lineTo(n * 0.26, n * 0.42);
      g.arc(n * 0.5, n * 0.42, n * 0.24, Math.PI, 0);
      g.lineTo(n * 0.74, n * 0.86);
      g.fill();
    },
  ],
  iron: [
    1,
    1,
    (g, n) => {
      g.fillStyle = '#4d5a50';
      g.fillRect(0, 0, n, n);
    },
  ],
  rose: [
    1,
    1,
    (g, n) => {
      g.fillStyle = '#d8697f';
      g.fillRect(0, 0, n, n);
    },
  ],
  // openings: real holes in the walls, these are what sits at the back of them
  sash: [
    'bay',
    0,
    (g, n) => {
      g.fillStyle = '#f1eee4';
      g.fillRect(0, 0, n, n);
      const m = n * 0.055,
        mid = n * 0.5;
      for (const [y0, y1] of [
        [m, mid - n * 0.018],
        [mid + n * 0.018, n - m * 1.3],
      ])
        for (let i = 0; i < 3; i++)
          for (let j = 0; j < 2; j++) {
            const w = (n - 2 * m) / 3,
              h = (y1 - y0) / 2,
              x = m + i * w,
              y = y0 + j * h,
              k = 0.8 + rnd() * 0.45,
              q = g.createLinearGradient(x, y, x + w, y + h);
            q.addColorStop(0, `rgb(${(62 * k) | 0},${(76 * k) | 0},${(88 * k) | 0})`);
            q.addColorStop(1, `rgb(${(30 * k) | 0},${(37 * k) | 0},${(43 * k) | 0})`);
            g.fillStyle = q;
            g.fillRect(x + 5, y + 4, w - 10, h - 8);
          }
      g.fillStyle = 'rgba(0,0,0,.28)';
      g.fillRect(0, 0, n, 9);
      g.fillRect(0, mid + n * 0.016, n, 4);
    },
  ],
  door: [
    'bay',
    0,
    (g, n) => {
      g.fillStyle = '#2f4a3c';
      g.fillRect(0, 0, n, n);
      for (const [x, y, w, h] of [
        [0.12, 0.06, 0.32, 0.22],
        [0.56, 0.06, 0.32, 0.22],
        [0.12, 0.34, 0.32, 0.3],
        [0.56, 0.34, 0.32, 0.3],
        [0.12, 0.7, 0.32, 0.22],
        [0.56, 0.7, 0.32, 0.22],
      ]) {
        g.fillStyle = y < 0.1 ? '#3c464a' : '#263d32';
        g.fillRect(x * n, y * n, w * n, h * n);
        g.strokeStyle = 'rgba(255,255,255,.16)';
        g.lineWidth = 4;
        g.strokeRect(x * n, y * n, w * n, h * n);
      }
      g.fillStyle = '#c9b46a';
      g.beginPath();
      g.arc(n * 0.9, n * 0.55, 9, 0, 7);
      g.fill();
    },
  ],
  brickarch: [
    'bay',
    0,
    (g, n) => {
      g.fillStyle = '#b9a48e';
      g.fillRect(0, 0, n, n);
      for (let i = 0; i < 15; i++) {
        g.fillStyle = shade(['#b2583a', '#a94f34', '#bb6341'][(rnd() * 3) | 0], 0.92 + rnd() * 0.16);
        const a = (i / 15) * n,
          lean = (i / 14 - 0.5) * n * 0.22;
        g.beginPath();
        g.moveTo(a - lean * 0.5 + 2, 0);
        g.lineTo(a + n / 15 - lean * 0.5 - 1, 0);
        g.lineTo(a + n / 15 + lean * 0.5 - 1, n);
        g.lineTo(a + lean * 0.5 + 2, n);
        g.fill();
      }
    },
  ],
  pot: [
    1,
    1,
    (g, n) => {
      g.fillStyle = '#c07a52';
      g.fillRect(0, 0, n, n);
    },
  ],
  cream: [
    2,
    2,
    (g, n) => {
      g.fillStyle = '#e9e4d5';
      g.fillRect(0, 0, n, n);
    },
  ],
  darkwood: [
    2,
    2,
    (g, n) => {
      for (let i = 0; i < 10; i++) {
        g.fillStyle = shade('#4a3524', 0.8 + rnd() * 0.4);
        g.fillRect((i * n) / 10, 0, n / 10 - 3, n);
      }
    },
  ],
  leaded: [
    'bay',
    0,
    (g, n) => {
      tracery(g, n, 2);
    },
  ],
  xx: [
    'bay',
    0,
    (g, n) => {
      // two lights and a quatrefoil in stone tracery, with leaded glass
      g.fillStyle = '#cdbf9f';
      g.fillRect(0, 0, n, n);
      const pane = (path) => {
        g.save();
        path();
        g.clip();
        g.fillStyle = '#39444d';
        g.fillRect(0, 0, n, n);
        for (let i = 0; i < 260; i++) {
          g.fillStyle = ['#46606c', '#5b4a4c', '#3b5148', '#6a6550', '#33414e', '#574057'][(rnd() * 6) | 0];
          g.globalAlpha = 0.55;
          g.fillRect(rnd() * n, rnd() * n, 22, 16);
        }
        g.globalAlpha = 1;
        g.strokeStyle = 'rgba(16,18,20,.75)';
        g.lineWidth = 2;
        for (let y = 0; y < n; y += 26) {
          g.beginPath();
          g.moveTo(0, y);
          g.lineTo(n, y);
          g.stroke();
        }
        for (let x = 0; x < n; x += 38) {
          g.beginPath();
          g.moveTo(x, 0);
          g.lineTo(x, n);
          g.stroke();
        }
        g.strokeStyle = '#2a2a28';
        g.lineWidth = 5;
        for (let y = 90; y < n; y += 92) {
          g.beginPath();
          g.moveTo(0, y);
          g.lineTo(n, y);
          g.stroke();
        }
        g.restore();
      };
      for (const x of [0.27, 0.73])
        pane(() => {
          const c = x * n,
            w = n * 0.185,
            t = n * 0.27;
          g.beginPath();
          g.moveTo(c - w, n * 0.985);
          g.lineTo(c - w, t + 60);
          g.quadraticCurveTo(c - w * 0.9, t + 14, c, t - 14);
          g.quadraticCurveTo(c + w * 0.9, t + 14, c + w, t + 60);
          g.lineTo(c + w, n * 0.985);
          g.closePath();
        });
      for (const [a, b] of [
        [0, -1],
        [0, 1],
        [-1, 0],
        [1, 0],
      ])
        pane(() => {
          g.beginPath();
          g.arc(n * 0.5 + a * n * 0.062, n * 0.16 + b * n * 0.042, n * 0.052, 0, 7);
        });
    },
  ],
  paving: [3, 3, (g, n) => ashlar(g, n, '#a8a294', 5, 4, 0.9)],
  basalt: [4, 4, (g, n) => ashlar(g, n, '#464a50', 5, 3, 0.94)],
};
function stack(list, n, draw) {
  const data = new Uint8Array(n * n * 4 * list.length),
    c = new OffscreenCanvas(n, n),
    g = c.getContext('2d', { willReadFrequently: true });
  list.forEach((k, i) => {
    g.resetTransform();
    g.clearRect(0, 0, n, n);
    g.scale(n / 512, n / 512);
    draw(k, g, 512);
    g.resetTransform();
    if (k !== 'balustrade') {
      reseed(i + 9);
    }
    const d = g.getImageData(0, 0, n, n).data;
    for (let y = 0; y < n; y++) data.set(d.subarray((n - 1 - y) * n * 4, (n - y) * n * 4), (i * n + y) * n * 4);
  });
  const t = new THREE.DataArrayTexture(data, n, n, list.length);
  t.format = THREE.RGBAFormat;
  t.type = THREE.UnsignedByteType;
  t.wrapS = t.wrapT = THREE.RepeatWrapping;
  t.minFilter = THREE.LinearMipmapLinearFilter;
  t.magFilter = THREE.LinearFilter;
  t.generateMipmaps = true;
  t.anisotropy = 8;
  t.needsUpdate = true;
  return t;
}
export function surfaces(names, n) {
  reseed(77);
  return {
    map: stack(names, n, (k, g, s) => {
      P[k][2](g, s);
    }),
    scale: names.map((k) => (P[k][0] === 'bay' ? [1, 1] : [1 / P[k][0], 1 / P[k][1]])),
  };
}
// ---- leaves, flowers and twigs: white-ish shapes with alpha, coloured later by the plant library
const leaf = (g, x, y, l, w, a, k) => {
  g.save();
  g.translate(x, y);
  g.rotate(a);
  g.fillStyle = `rgb(${k},${k},${k})`;
  g.beginPath();
  g.moveTo(0, 0);
  g.quadraticCurveTo(w, -l * 0.45, 0, -l);
  g.quadraticCurveTo(-w, -l * 0.45, 0, 0);
  g.fill();
  g.strokeStyle = `rgba(255,255,255,.18)`;
  g.lineWidth = 1.5;
  g.beginPath();
  g.moveTo(0, 0);
  g.lineTo(0, -l * 0.9);
  g.stroke();
  g.restore();
};
const tone = () => (128 + rnd() * 120) | 0;
const disc = (n, r) => {
  const a = rnd() * 6.283,
    q = Math.sqrt(rnd()) * r;
  return [n / 2 + Math.cos(a) * q, n / 2 + Math.sin(a) * q, a, q / r];
};
// Bare branches, for winter. `twigs` splits a branch again and again, each time shorter and thinner.
// It stops where `inside` says that the crown ends.
const twigs = (g, x, y, a, l, w, up, inside) => {
  if (l < 9 || !inside(x, y)) return;
  const q = (150 + rnd() * 70) | 0,
    X = x + Math.cos(a) * l,
    Y = y + Math.sin(a) * l,
    b = a + (rnd() - 0.5) * 0.3;
  g.strokeStyle = `rgb(${q},${q},${q})`;
  g.lineWidth = Math.max(w, 1.5);
  g.beginPath();
  g.moveTo(x, y);
  g.quadraticCurveTo(x + Math.cos(b) * l * 0.5, y + Math.sin(b) * l * 0.5, X, Y);
  g.stroke();
  const lift = (t) => t + (-Math.PI / 2 - t) * up; // twigs turn towards the light
  twigs(g, X, Y, lift(a + (rnd() - 0.5) * 0.35), l * 0.83, w * 0.74, up, inside);
  twigs(g, X, Y, lift(a + (rnd() < 0.5 ? -1 : 1) * (0.4 + rnd() * 0.45)), l * 0.7, w * 0.6, up, inside);
  if (rnd() < 0.45)
    twigs(g, x + (X - x) * 0.55, y + (Y - y) * 0.55, lift(a + (rnd() - 0.5) * 1.7), l * 0.55, w * 0.45, up, inside);
};
// A whole bare tree seen from the side, filling the square: how high the first limbs are, how far up the trunk
// goes before it divides, how steeply limbs rise, and how wide the crown is at each height from 0 to 1.
const bareTree = (first, leader, rise, limbs, wide) => (g, n) => {
  const inside = (x, y) => y > n * 0.02 && Math.abs(x - n / 2) < n * 0.48 * wide(1 - y / n);
  g.fillStyle = '#b4b4b4';
  g.beginPath();
  g.moveTo(n * 0.462, n);
  g.lineTo(n * 0.482, n * (1 - first));
  g.lineTo(n * 0.497, n * (1 - leader));
  g.lineTo(n * 0.503, n * (1 - leader));
  g.lineTo(n * 0.518, n * (1 - first));
  g.lineTo(n * 0.538, n);
  g.fill();
  for (let i = 0; i < limbs; i++) {
    const t = i / (limbs - 1),
      z = first + (leader - first) * t,
      side = i % 2 ? 1 : -1,
      steep = rise + (1.35 - rise) * t * t + (rnd() - 0.5) * 0.2,
      reach = n * 0.5 * wide(Math.min(1, z + 0.12)) * (0.75 + rnd() * 0.25);
    twigs(g, n / 2, n * (1 - z), side > 0 ? -steep : -Math.PI + steep, reach * 0.3, 11 * (1 - t * 0.6), 0.1, inside);
  }
};
const LEAVES = [
  (g, n) => {
    for (let i = 0; i < 210; i++) {
      const [x, y, a] = disc(n, n * 0.41);
      leaf(g, x, y, 62, 25, a + rnd() * 2, tone());
    }
  },
  (g, n) => {
    for (let i = 0; i < 340; i++) {
      const [x, y, a] = disc(n, n * 0.43);
      leaf(g, x, y, 34, 15, a + rnd() * 3, tone());
    }
  },
  (g, n) => {
    for (let k = 0; k < 26; k++) {
      const [x, y] = disc(n, n * 0.36);
      for (let i = 0; i < 46; i++) {
        const a = rnd() * 6.283,
          l = 34 + rnd() * 34,
          q = tone();
        g.strokeStyle = `rgb(${q},${q},${q})`;
        g.lineWidth = 4.5;
        g.beginPath();
        g.moveTo(x, y);
        g.lineTo(x + Math.cos(a) * l, y + Math.sin(a) * l);
        g.stroke();
      }
    }
  },
  (g, n) => {
    for (let s = 0; s < 13; s++) {
      const x0 = n / 2 + (s - 6) * 8,
        tx = n / 2 + (s - 6) * 40,
        ty = 26 + Math.abs(s - 6) * 22;
      for (let t = 0; t < 1; t += 0.022) {
        const x = x0 + (tx - x0) * t,
          y = n - 14 + (ty - n + 14) * t,
          q = tone(),
          l = 34 * (1 - t * 0.45),
          a = Math.atan2(ty - n, tx - x0);
        g.strokeStyle = `rgb(${q},${q},${q})`;
        g.lineWidth = 6;
        for (const d of [-1, 1]) {
          g.beginPath();
          g.moveTo(x, y);
          g.lineTo(x + Math.cos(a + d * 0.85) * l, y + Math.sin(a + d * 0.85) * l);
          g.stroke();
        }
      }
    }
  },
  (g, n) => {
    const br = (x, y, a, l, w) => {
      if (w < 0.9 || l < 9) return;
      const q = (150 + rnd() * 80) | 0;
      g.strokeStyle = `rgb(${q},${q},${q})`;
      g.lineWidth = w;
      g.lineCap = 'round';
      const X = x + Math.cos(a) * l,
        Y = y + Math.sin(a) * l;
      g.beginPath();
      g.moveTo(x, y);
      g.lineTo(X, Y);
      g.stroke();
      br(X, Y, a + 0.1 + rnd() * 0.5, l * 0.8, w * 0.72);
      br(X, Y, a - 0.1 - rnd() * 0.5, l * 0.8, w * 0.72);
      if (rnd() < 0.5) br(X, Y, a + (rnd() - 0.5) * 2, l * 0.6, w * 0.55);
    };
    for (let i = 0; i < 7; i++) br(n / 2 + (rnd() - 0.5) * 60, n / 2 + (rnd() - 0.5) * 60, i * 0.9 + rnd() * 0.4, 62, 9);
  },
  (g, n) => {
    g.fillStyle = '#b0b0b0';
    g.fillRect(0, 0, n, n);
    for (let i = 0; i < 420; i++) {
      const q = (100 + rnd() * 140) | 0;
      g.fillStyle = `rgba(${q},${q},${q},.5)`;
      g.fillRect(rnd() * n, rnd() * n - 30, 3 + rnd() * 7, 30 + rnd() * 90);
    }
  },
  (g, n) => {
    for (let i = 0; i < 70; i++) {
      const [x, y] = disc(n, n * 0.4);
      for (let p = 0; p < 5; p++) {
        const q = (215 + rnd() * 40) | 0;
        g.fillStyle = `rgb(${q},${q},${q})`;
        g.beginPath();
        g.ellipse(x + Math.cos(p * 1.257) * 13, y + Math.sin(p * 1.257) * 13, 13, 9, p * 1.257, 0, 7);
        g.fill();
      }
    }
  },
  (g, n) => {
    g.fillStyle = '#c4c4c4';
    g.beginPath();
    g.moveTo(n / 2, n);
    for (let i = 0; i <= 40; i++) {
      const t = i / 40,
        a = Math.PI * (1 - t),
        r = n * (0.4 + 0.03 * Math.sin(i * 1.9));
      g.lineTo(
        n / 2 + Math.cos(a) * r * (1 - 0.1 * Math.sin(a)),
        n * 0.56 - Math.sin(a) * r * 1.25 + (Math.sin(a) < 0.3 ? 50 * (0.3 - Math.sin(a)) : 0),
      );
    }
    g.fill();
    g.strokeStyle = '#efefef';
    g.lineWidth = 7;
    for (const a of [-1, -0.55, 0, 0.55, 1]) {
      g.beginPath();
      g.moveTo(n / 2, n * 0.95);
      g.quadraticCurveTo(n / 2 + a * 110, n * 0.5, n / 2 + a * 190, n * (0.16 + 0.22 * Math.abs(a)));
      g.stroke();
    }
  },
  (g, n) => {
    for (let i = 0; i < 34; i++) {
      const [x, y] = disc(n, n * 0.42),
        r = 28 + rnd() * 10;
      for (let p = 0; p < 9; p++) {
        const q = (205 + rnd() * 50) | 0;
        g.fillStyle = `rgb(${q},${q},${q})`;
        g.beginPath();
        g.ellipse(x + Math.cos(p * 0.698) * r * 0.62, y + Math.sin(p * 0.698) * r * 0.62, r * 0.5, r * 0.24, p * 0.698, 0, 7);
        g.fill();
      }
      g.fillStyle = '#8a8a8a';
      g.beginPath();
      g.arc(x, y, r * 0.27, 0, 7);
      g.fill();
    }
  },
  (g, n) => {
    for (let s = 0; s < 7; s++) {
      const x = n * (0.14 + s * 0.12) + rnd() * 10,
        h = n * (0.7 + rnd() * 0.25);
      for (let t = 0; t < 1; t += 0.025) {
        const w = 24 * (1 - t * 0.75),
          q = (175 + rnd() * 80) | 0;
        g.fillStyle = `rgb(${q},${q},${q})`;
        g.beginPath();
        g.arc(x + (rnd() - 0.5) * w, n - 40 - h * t * 0.92 + 20, 5 + w * 0.34, 0, 7);
        g.fill();
      }
    }
  },
  (g, n) => {
    for (let i = 0; i < 60; i++) {
      const x = n / 2 + (rnd() - 0.5) * n * 0.34,
        a = (rnd() - 0.5) * 1.05,
        l = n * (0.6 + rnd() * 0.36),
        q = tone();
      g.strokeStyle = `rgb(${q},${q},${q})`;
      g.lineWidth = 5 + rnd() * 6;
      g.beginPath();
      g.moveTo(x, n);
      g.quadraticCurveTo(x + a * l * 0.3, n - l * 0.7, x + a * l, n - l);
      g.stroke();
    }
  },
  (g, n) => {
    for (let i = 0; i < 3; i++) leaf(g, n / 2, n - 6, n * (0.92 - i * 0.06), n * 0.33, (i - 1) * 0.42, 150 + i * 40);
  },
  (g, n) => {
    // a spray of twigs, growing up from the bottom
    const inside = (x, y) => Math.hypot((x - n / 2) / 0.47, (y - n * 0.52) / 0.5) < n || y > n * 0.9;
    for (const a of [-0.45, 0, 0.45]) twigs(g, n / 2, n, -Math.PI / 2 + a + (rnd() - 0.5) * 0.15, n * 0.2, 8, 0.03, inside);
  },
  bareTree(0.2, 0.95, 0.75, 17, (z) => Math.min(1, 2.4 * (1 - z) + 0.1)), // tall, with one trunk most of the way up
  bareTree(0.24, 0.72, 0.5, 13, (z) => Math.sqrt(Math.max(0.05, 1 - ((z - 0.58) / 0.46) ** 2))), // round
  (g, n) => {
    // a shrub, with many stems from the ground
    const inside = (x, y) => Math.hypot((x - n / 2) / 0.48, (y - n * 0.55) / 0.53) < n || y > n * 0.8;
    for (let i = 0; i < 7; i++) twigs(g, n * (0.44 + rnd() * 0.12), n, -Math.PI / 2 + (i - 3) * 0.3, n * 0.2, 7, 0.02, inside);
  },
];
export const leaves = (n) => {
  reseed(5);
  return stack(
    LEAVES.map((_, i) => i),
    n,
    (k, g, s) => {
      g.lineCap = 'round';
      LEAVES[k](g, s);
    },
  );
};

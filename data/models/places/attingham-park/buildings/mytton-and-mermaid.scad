// The Mytton and Mermaid, a hotel beside the river at Atcham, with its old stables round a yard. Lengths are in metres. x runs
// along the house, from the river in the west to the east, and y runs to the north, towards the road. Zero is behind the
// house, at the height of the ground, 47.4 m above the sea. The walls, roofs and chimneys are where the laser survey found
// them. The windows, the door and the turret are from photographs.

use <openheritage-1.scad>

HOUSE = [[-24.5, -1.3], [-4.4, 5.6]];     // the front range, along the road
GARDEN = [[-26.3, -7.1], [-17, 1]];        // the range beside the river, with the bow
BACK = [[-17.5, -5.7], [-10.4, 0]];        // what fills the corner between them
BACK_RIDGE = 11;
EAVES = 9.6;
RIDGE = 12.5;
BOW = [-26.6, -4, 2.7];   // the middle of the round bay on the river side, and its radius
ROOF = "brown-clay-tile";
// The front: seven bays.
BAYS = [for (i = [-3 : 3]) -14.1 + 2.5 * i];
SILLS = [0.85, 4.15, 7.55];
SIZES = [[1.25, 2.1], [1.25, 2.25], [1.25, 1.3]];
STONE = "grinshill-stone";
// The stables. Low ranges, and two square pavilions with pointed roofs.
LOW_EAVES = 3.1;
LOW_RIDGE = 5.25;
GATE_HOUSE = [[-1.3, 6], [6, 12.8]];
NORTH_HOUSE = [[8.3, 15.7], [15.4, 22.8]];
HIGH_EAVES = 5.7;
FLAT = 3.45;

module front() rotate(180) children();
module window(row) translate([0, 0, SILLS[row]]) opening("flat", SIZES[row][0], SIZES[row][1], depth = 0.1, fill = "sash-window", sides = "orange-brick", sill = STONE);

// Letters as lines between points, [how wide, lines], in metres. A small letter is 0.36 high and a capital 0.55.
LETTERS = [
  ["M", [0.62, [[[0.05, 0], [0.09, 0.55], [0.31, 0.1], [0.53, 0.55], [0.57, 0]]]]],
  ["y", [0.38, [[[0.03, 0.36], [0.19, 0.02]], [[0.35, 0.36], [0.12, -0.17], [0.03, -0.17]]]]],
  ["t", [0.28, [[[0.12, 0.5], [0.12, 0.05], [0.18, 0], [0.26, 0.02]], [[0.02, 0.36], [0.24, 0.36]]]]],
  ["o", [0.4, [[[0.2, 0], [0.06, 0.08], [0.06, 0.28], [0.2, 0.36], [0.34, 0.28], [0.34, 0.08], [0.2, 0]]]]],
  ["n", [0.4, [[[0.07, 0], [0.07, 0.36]], [[0.07, 0.27], [0.2, 0.36], [0.32, 0.28], [0.32, 0]]]]],
  ["&", [0.52, [[[0.48, 0], [0.14, 0.42], [0.2, 0.54], [0.3, 0.45], [0.07, 0.18], [0.12, 0.02], [0.28, 0], [0.46, 0.22]]]]],
  ["e", [0.38, [[[0.06, 0.19], [0.33, 0.19], [0.3, 0.32], [0.18, 0.36], [0.06, 0.26], [0.06, 0.1], [0.18, 0], [0.33, 0.05]]]]],
  ["r", [0.29, [[[0.07, 0], [0.07, 0.36]], [[0.07, 0.25], [0.17, 0.36], [0.27, 0.34]]]]],
  ["m", [0.6, [[[0.07, 0], [0.07, 0.36]], [[0.07, 0.27], [0.18, 0.36], [0.3, 0.28], [0.3, 0]], [[0.3, 0.27], [0.42, 0.36], [0.53, 0.28], [0.53, 0]]]]],
  ["a", [0.38, [[[0.07, 0.32], [0.2, 0.36], [0.31, 0.28], [0.31, 0]], [[0.31, 0.21], [0.12, 0.19], [0.06, 0.09], [0.15, 0], [0.31, 0.08]]]]],
  ["i", [0.17, [[[0.08, 0], [0.08, 0.36]], [[0.08, 0.46], [0.08, 0.5]]]]],
  ["d", [0.41, [[[0.34, 0.55], [0.34, 0]], [[0.34, 0.28], [0.2, 0.36], [0.07, 0.28], [0.07, 0.08], [0.2, 0], [0.34, 0.08]]]]],
  [" ", [0.24, []]],
];
function letter(c) = [for (l = LETTERS) if (l[0] == c) l[1]][0];
function before(text, i) = i == 0 ? 0 : before(text, i - 1) + letter(text[i - 1])[0];
// A row of letters `long` metres long, with its middle at zero
module sign(text, long) let (size = long / before(text, len(text))) for (i = [0 : len(text) - 1]) translate([before(text, i) * size - long / 2, 0, 0])
  for (line = letter(text[i])[1], k = [0 : len(line) - 2]) bar([line[k][0] * size, -0.06, line[k][1] * size], [line[k + 1][0] * size, -0.06, line[k + 1][1] * size], 0.13);

// One layer of the creeper, from the left to the right of the front. Each is a little further out and more broken than the last.
module creeper(layer) {
  xs = [for (x = [-9.6 : 0.22 : 8.4]) x];
  high = rands(0, 1, len(xs), 11 + layer);
  low = rands(0, 1, len(xs), 31 + layer);
  // How near a point is to the middle of the gap between two windows, from 0 to 1
  function gap(x) = pow(abs(sin(72 * x)), 3);
  for (part = [[-9.6, -1.5], [-1.1, 8.4]]) let (at = [for (i = [0 : len(xs) - 1]) if (xs[i] >= part[0] && xs[i] <= part[1]) i], n = len(at) - 1)
    slab(0.03, 0.1 + 0.09 * layer) polygon(concat(
      [for (i = at) [xs[i], 3.02 + 0.3 * layer * 0.4 - 0.75 * gap(xs[i]) * (0.4 + low[i]) + 0.14 * low[i]]],
      [for (k = [n : -1 : 0]) let (i = at[k]) [xs[i], 3.98 - 0.2 * layer - 0.4 * high[i]]]));
}

module hotel() {
  openings() {
    house(HOUSE[0], HOUSE[1], EAVES, RIDGE, "orange-brick", ROOF, along = "x", hip = 3.4, overhang = 0.4);
    for (x = BAYS, row = [0 : 2]) if (row > 0 || x != BAYS[3]) translate([x, HOUSE[1][1], 0]) front() window(row);
  }
  material("dark-timber") box([HOUSE[0][0] - 0.3, HOUSE[0][1] - 0.3, EAVES - 0.35], [HOUSE[1][0] + 0.3, HOUSE[1][1] + 0.3, EAVES - 0.05]);
  // The front door, in a white frame with a small gable.
  translate([BAYS[3], HOUSE[1][1], 0]) front() {
    material("white-paint") {
      for (side = [-1, 1]) box([side * 0.87 - 0.27, -0.3, -0.3], [side * 0.87 + 0.27, 0.1, 2.75]);
      box([-1.15, -0.28, 2.7], [1.15, 0.1, 3.05]);
      box([-1.3, -0.42, 3.04], [1.3, 0.1, 3.2]);
      slab(0.1, 0.4) polygon([[-1.3, 3.19], [1.3, 3.19], [0, 3.8]]);
      box([-0.65, -0.12, 2.1], [0.65, 0.05, 2.22]);
    }
    material("door") box([-0.62, -0.08, -0.3], [0.62, 0.05, 2.12]);
    material("glass") box([-0.62, -0.06, 2.2], [0.62, 0.05, 2.72]);
  }
  // The name in gold letters under the top windows.
  translate([BAYS[3], HOUSE[1][1], 6.72]) front() material("bright-gold-paint") sign("Mytton & Mermaid", 7.2);
  // The creeper: a ragged band under the windows of the first floor, which hangs down between those below.
  translate([BAYS[3], HOUSE[1][1], 0]) front() {
    for (layer = [0 : 2]) material("hedge") creeper(layer);
    material("hedge") slab(0.05, 0.4) polygon([for (i = [0 : 12]) [7.9 + 0.95 * cos(i * 15) + rands(-0.12, 0.12, 13, 5)[i], -0.3 + 2.9 * sin(i * 15)]]);
  }
  house(GARDEN[0], GARDEN[1], EAVES, RIDGE, "orange-brick", ROOF, along = "x", hip = 4, overhang = 0.2);
  house(BACK[0], BACK[1], EAVES, BACK_RIDGE, "orange-brick", ROOF, along = "x", overhang = 0.1);
  material("orange-brick") translate([BOW[0] + 1, BOW[1], -0.5]) cylinder(r = BOW[2], h = EAVES + 0.5, $fn = 28);
  material(ROOF) translate([BOW[0] + 1, BOW[1], EAVES - 0.1]) cylinder(r1 = BOW[2] + 0.3, r2 = 0.3, h = 1.6, $fn = 28);
  for (c = [[-18.4, 2, 15.4, 1.5], [-5.4, 2, 14, 1.1], [-18.5, -5, 13.6, 1.5]]) translate([c[0], c[1], EAVES]) stack([c[3], 1.7], c[2] - EAVES);
}
// A tall chimney that is slimmer higher up, with a heavy top.
module stack(size, height) {
  material("orange-brick") {
    box([-size[0] / 2, -size[1] / 2, -0.5], [size[0] / 2, size[1] / 2, height - 1.9]);
    box([-size[0] / 2 + 0.1, -size[1] / 2 + 0.1, height - 2], [size[0] / 2 - 0.1, size[1] / 2 - 0.1, height - 0.4]);
    box([-size[0] / 2 - 0.02, -size[1] / 2 - 0.02, height - 0.6], [size[0] / 2 + 0.02, size[1] / 2 + 0.02, height - 0.4]);
    box([-size[0] / 2 - 0.15, -size[1] / 2 - 0.15, height - 0.42], [size[0] / 2 + 0.15, size[1] / 2 + 0.15, height - 0.2]);
    box([-size[0] / 2, -size[1] / 2, height - 0.21], [size[0] / 2, size[1] / 2, height]);
  }
  material("clay-pot") for (y = [-0.45, 0.45]) translate([0, y, height - 0.05]) cylinder(r1 = 0.17, r2 = 0.14, h = 0.7, $fn = 10);
}

// Pale blocks under the eaves of the stables, all round a rectangle.
module blocks(from, to, top) material("white-paint") {
  for (x = [from[0] : 0.5 : to[0]], y = [from[1] - 0.14, to[1]]) box([x, y, top - 0.2], [x + 0.2, y + 0.14, top - 0.02]);
  for (y = [from[1] : 0.5 : to[1]], x = [from[0] - 0.14, to[0]]) box([x, y, top - 0.2], [x + 0.14, y + 0.2, top - 0.02]);
}
module pavilion(from, to, ridge) {
  half = (to[1] - from[1]) / 2 - 0.4;
  house(from, to, HIGH_EAVES, ridge, "orange-brick", ROOF, along = "x", hip = half, overhang = 0.3);
  // Bands of brick at the corners.
  material("orange-brick") for (z = [0.1 : 0.62 : HIGH_EAVES - 0.8], x = [from[0] - 0.08, to[0] - 1], y = [from[1] - 0.08, to[1] - 1]) box([x, y, z], [x + 1.08, y + 1.08, z + 0.5]);
  blocks(from, to, HIGH_EAVES - 0.1);
}
module turret() {
  // White boards, with a round opening with slats on each side, under a pointed lead roof.
  material("white-paint") box([-0.75, -0.75, -1.2], [0.75, 0.75, 0.95]);
  material("white-paint") box([-0.9, -0.9, 0.85], [0.9, 0.9, 1]);
  material("lead") hull() {
    box([-1, -1, 0.98], [1, 1, 1.05]);
    box([-0.03, -0.03, 2.9], [0.03, 0.03, 3]);
  }
  for (a = [0 : 90 : 270]) rotate(a) translate([0, -0.72, 1.05]) rotate([90, 0, 0]) {
    material("white-paint") cylinder(r = 0.42, h = 0.3, $fn = 20);
    material("louvres") cylinder(r = 0.31, h = 0.33, $fn = 20);
  }
  material("black-iron") {
    box([-0.02, -0.02, 2.9], [0.02, 0.02, 4.6]);
    for (d = [[0.3, 0], [0, 0.3]]) bar([-d[0], -d[1], 3.9], [d[0], d[1], 3.9], 0.03);
    box([-0.35, -0.015, 4.4], [0.3, 0.015, 4.55]);
  }
}

module stables() {
  openings() {
    pavilion(GATE_HOUSE[0], GATE_HOUSE[1], 7.4);
    // The carriage arch, towards the house.
    translate([GATE_HOUSE[0][0], 9.4, -0.02]) rotate(-90) opening("round", 2.9, 4.6, depth = 2.5, fill = "shadow", sides = "orange-brick", ring = "orange-brick", ring_width = 0.4, proud = 0.1);
  }
  translate([2.4, 9.4, 7.6]) turret();
  // The range from there to the road, with its white windows and little pointed rooflights.
  openings() {
    union() {
      house([-0.4, 12.6], [5.9, 22.6], LOW_EAVES, LOW_RIDGE, "orange-brick", ROOF, along = "y", hip = 3.1, overhang = 0.3);
      house([3, 16.3], [18, 22.4], LOW_EAVES, LOW_RIDGE, "orange-brick", ROOF, along = "x", overhang = 0.25);
    }
    translate([-0.4, 15.4, 0.35]) rotate(-90) opening("flat", 1.2, 2.3, depth = 0.1, fill = "sash-window", sides = "orange-brick");
    translate([2.7, 22.6, 0]) front() {
      translate([-0.75, 0, 0.1]) opening("flat", 1.48, 2.7, depth = 0.1, fill = "sash-window", sides = "white-paint");
      translate([0.75, 0, 0.1]) opening("flat", 1.48, 2.7, depth = 0.1, fill = "sash-window", sides = "white-paint");
    }
  }
  blocks([-0.4, 12.9], [5.9, 22.6], LOW_EAVES - 0.05);
  for (y = [13.7, 15.2, 16.7, 18.2]) translate([0.75, y, LOW_EAVES + 0.65]) {
    material("lead") hull() {
      box([-0.35, -0.42, 0.3], [1.1, 0.42, 0.34]);
      box([-0.35, -0.02, 0.7], [1.6, 0.02, 0.74]);
    }
    material("white-paint") hull() {
      box([-0.28, -0.36, -0.1], [0.6, 0.36, 0.3]);
      box([-0.28, -0.02, 0.6], [0.6, 0.02, 0.66]);
    }
  }
  pavilion(NORTH_HOUSE[0], NORTH_HOUSE[1], 7.7);
  translate([12, 21.6, HIGH_EAVES]) stack([1, 1], 3.1);
  house([17.6, 4.8], [24.2, 19.8], LOW_EAVES, LOW_RIDGE, "orange-brick", ROOF, along = "y", hip = 3, overhang = 0.25);
  house([15, 0.2], [24.2, 5], 2.6, 3.1, "orange-brick", "lead", along = "x", overhang = 0.1);
  house([0, -1.4], [5, 6.4], FLAT, 5.1, "orange-brick", ROOF, along = "y", overhang = 0.1);
}
// The rooms with a flat roof behind the house, with a sloping edge of tiles towards the garden.
module back_rooms() {
  material("orange-brick") box([-14.3, -14, -0.5], [9, -1, FLAT - 0.1]);
  material("orange-brick") box([-4.6, -4.2, -0.5], [15, 5.2, FLAT - 0.1]);
  material("lead") box([-14.2, -13.8, FLAT - 0.2], [8.9, -1.2, FLAT]);
  material("lead") box([-4.5, -4.1, FLAT - 0.2], [15.1, 5.3, FLAT]);
  house([-14.3, -14.2], [9.1, -10.2], FLAT, 4.8, "orange-brick", ROOF, along = "x", hip = 2, overhang = 0.2);
  house([4.6, -13], [9.1, -6.8], FLAT, 4.7, "orange-brick", ROOF, along = "y", hip = 1.8, overhang = 0.2);
  house([17.2, -7.1], [20.9, -1.5], 4.2, 6, "orange-brick", ROOF, along = "y", hip = 1.2, overhang = 0.2);
  // The wall beside the house, with a stone top.
  material("orange-brick") box([-4.5, 5, -0.5], [-1.2, 5.4, 3.7]);
  material(STONE) box([-4.5, 4.95, 3.65], [-1.2, 5.45, 3.8]);
}

// White posts with a chain between them, along the grass beside the road.
module posts() {
  line = [[-0.5, 48.3], [-4.6, 45.3], [-8.4, 42.7], [-12.2, 40.3], [-15.8, 37.9], [-18.9, 35.4], [-22, 32.7], [-24.9, 29.7]];
  // How far each point is along the line, and the point that is `d` metres along it
  far = [for (i = 0, d = 0; i < len(line); d = d + (i < len(line) - 1 ? norm(line[i + 1] - line[i]) : 0), i = i + 1) d];
  function at(d) = [for (k = [0, 1]) lookup(d, [for (i = [0 : len(line) - 1]) [far[i], line[i][k]]])];
  posts = [for (d = [0 : 3 : far[len(line) - 1]]) at(d)];
  for (p = posts) translate([p[0], p[1], -0.5]) material("fresh-white-paint") {
    box([-0.13, -0.13, 0], [0.13, 0.13, 1.35]);
    hull() {
      box([-0.13, -0.13, 1.34], [0.13, 0.13, 1.36]);
      box([-0.03, -0.03, 1.47], [0.03, 0.03, 1.48]);
    }
  }
  material("black-iron") for (i = [0 : len(posts) - 2], k = [0 : 5]) let (f = function(t) concat(posts[i] + (posts[i + 1] - posts[i]) * t, 0.68 - 1.2 * t * (1 - t)))
    bar(f(k / 6), f((k + 1) / 6), 0.03);
}

// Tables, benches and closed white parasols on the terrace in front of the house.
module terrace() {
  for (i = [0 : 7]) translate([-23.2 + i * 2.6 + (i > 3 ? 0.9 : 0), 10.6 + (i % 2) * 2.6, 0]) {
    material("timber") {
      box([-0.8, -0.4, 0.68], [0.8, 0.4, 0.74]);
      for (y = [-0.75, 0.75]) box([-0.8, y - 0.14, 0.4], [0.8, y + 0.14, 0.45]);
      for (x = [-0.6, 0.6]) box([x - 0.05, -0.8, -0.4], [x + 0.05, 0.8, 0.42]);
      for (x = [-0.6, 0.6]) box([x - 0.05, -0.05, 0], [x + 0.05, 0.05, 0.7]);
    }
    material("fresh-white-paint") turned([[0.03, 0], [0.03, 1.05], [0.2, 1.1], [0.19, 1.7], [0.1, 2.45], [0.02, 2.65]], sides = 8);
  }
}

// The inn's sign beside the road, high on two posts that lean together, and the end of a low brick wall.
module inn_sign() {
  translate([-20.7, 35.5, -0.4]) rotate(41) {
    material("timber") for (side = [-1, 1]) hull() {
      translate([side * 0.5, 0, 0]) box([-0.09, -0.09, 0], [0.09, 0.09, 0.05]);
      translate([side * 0.14 + 0.25, 0, 6.2]) box([-0.08, -0.08, 0], [0.08, 0.08, 0.05]);
    }
    translate([0.3, 0, 6.1]) rotate(65) {
      material("timber") box([-0.62, -0.06, 0], [0.62, 0.06, 1.25]);
      material("cream-paint") box([-0.52, -0.08, 0.1], [0.52, 0.08, 1.15]);
      material("slate") box([-0.4, -0.1, 0.25], [0.4, 0.1, 0.95]);
    }
  }
  translate([-25.6, 28.4, 0]) rotate(45) material("orange-brick") box([-1, -0.25, -0.6], [1, 0.25, 0.95]);
}

hotel();
inn_sign();
terrace();
posts();
stables();
back_rooms();

// The terrace of Somerset House over the Victoria Embankment, with its great arch in the middle and a water gate on each side.
// The river came up to these arches until the Embankment was built in the 1860s.
// x runs along the river towards the east and y away from it, as in the South Wing. 0, 0 is under the middle of its dome.
use <openheritage-1.scad>
MIDDLE = [0, -17];  // where this file has its zero
WALL = "portland-stone";
ROUGH = "portland-stone";
CUT = "rock-faced-stone";  // the blocks with worm-like cuts, on the columns
DARK = "dark-stone";
CARVED = "carved-grey-stone";

// Metres above the sea.
LOW = 0;
TOP = 12.85;  // of the arches' wall
FLOOR = 13.4;  // the terrace
RAIL = 14.4;
WELL = 7.6;  // the floor of the light well between the terrace and the house

END = 89.5;
FRONT = -25.1;
INNER = -11.3;  // where the terrace ends at the light well
HOUSE = -8.45;
GATE = 57.35;  // the middle of each water gate
ARCHES = [14, 20.15, 26.3, 32.45, 38.6, 44.75, 69.8, 75.95, 82.1];
NICHES = [9.7, 48.7, 66.2, 86.6];
// The great low arch is flatter than a half circle.
GREAT = [for (i = [0 : 24]) let (a = 180 - i * 7.5) [6.6 * cos(a), 4.2 + 3.35 * sin(a)]];

// A water gate: an arch between two pairs of banded columns, and a resting lion over each pair.
module water_gate() {
  openings() {
    material(ROUGH) union() {
      box([-6.95, FRONT - 0.55, LOW], [6.95, -18.5, 13.5]);
      box([-2.95, FRONT - 0.9, 13.4], [2.95, -18.5, 15.3]);
    }
    translate([0, FRONT - 0.55, LOW]) opening("round", 4.6, 11.6 - LOW, depth = 3.6, fill = "door", sides = ROUGH);
    translate([0, -18.5, FLOOR]) rotate(180) opening("round", 1.5, 1.7, depth = 0.3, fill = "door", sides = ROUGH);
  }
  translate([0, FRONT - 0.55, 9.3]) wedges(2.3, 1.15, 9, 0.14, ROUGH);
  material(WALL) {
    box([-3.2, FRONT - 1.15, 15.25], [3.2, -18.25, 15.55]);
    box([-7.1, FRONT - 0.7, 12.4], [7.1, FRONT + 0.4, 12.85]);
    // A garland on the block over the arch.
    translate([0, FRONT - 0.9, 0]) for (i = [-5 : 5]) translate([i * 0.36, 0, 13.95 + i * i * 0.028]) sphere(0.17, $fn = 6);
  }
  for (j = [-1, 1]) translate([j * 4.85, FRONT - 0.55, 0]) {
    for (q = [-0.95, 0.95]) translate([q, -0.85, 0]) {
      material(WALL) turned([[0.72, LOW], [0.72, 5.2], [0.62, 5.3], [0.6, 11.1], [0.78, 11.35], [0.78, 11.52]], 14);
      material(CUT) for (z = [[3, 6.9], [8.1, 9.9]]) turned([[0.6, z[0]], [0.78, z[0] + 0.04], [0.76, z[1]], [0.6, z[1] + 0.04]], 14);
    }
    material(ROUGH) { box([-1.95, -1.65, 11.5], [1.95, 0.02, 12.4]); box([-1.75, -1.6, 12.84], [1.75, 0.02, 13.5]); }
    material(WALL) box([-2.15, -1.9, 12.39], [2.15, 0.02, 12.85]);
    // The lion lies along the top, looking outwards.
    material(CARVED) scale([j, 1, 1]) translate([0, -0.85, 13.48]) {
      hull() { translate([-0.95, 0, 0.4]) sphere(0.42, $fn = 8); translate([0.65, 0, 0.5]) sphere(0.45, $fn = 8); }
      translate([1, 0, 1]) sphere(0.45, $fn = 10);
      translate([1.35, 0, 0.92]) sphere(0.24, $fn = 8);
      for (y = [-0.28, 0.28]) box([0.6, y - 0.13, 0], [1.6, y + 0.13, 0.24]);
      box([-1.25, -0.42, 0], [-0.5, 0.42, 0.25]);
    }
  }
}
translate([-MIDDLE[0], -MIDDLE[1], 0]) {
  openings() {
    material(ROUGH) difference() {
      box([-END, FRONT, LOW], [END, INNER, TOP]);
      translate([0, FRONT + 6, 0]) rotate([90, 0, 0]) linear_extrude(7) polygon(concat([[-6.6, LOW - 1]], GREAT, [[6.6, LOW - 1]]));
    }
    // A glazed wall now closes the great arch, well back.
    material("window-glass") translate([0, FRONT + 5.9, 0]) rotate([90, 0, 0]) linear_extrude(0.1) polygon(concat([[-6.6, LOW]], GREAT, [[6.6, LOW]]));
    translate([0, FRONT, 0]) for (side = [-1, 1]) {
      for (x = ARCHES) translate([side * x, 0, LOW]) opening("round", 4, 11 - LOW, depth = 3.3, fill = DARK, sides = ROUGH);
      for (x = NICHES) translate([side * x, 0, 0]) {
        translate([0, 0, 9.4]) opening("round", 1, 1.8, depth = 0.4, fill = DARK, sides = ROUGH);
        if (x < 86) translate([0, 0, LOW]) opening("round", 1.1, 7.7 - LOW, depth = 0.4, fill = "door", sides = ROUGH);
      }
    }
    translate([0, FRONT, 9.1]) for (x = [-5.3, 0, 5.3]) translate([x, 0, 0]) opening("round", 3.8, 1.9, depth = 0.6, fill = "sash-window", sides = ROUGH);
  }
  // At the back of each arch, a door under a square window.
  for (side = [-1, 1], x = ARCHES) translate([side * x, FRONT + 3.28, 0]) {
    material("door") slab(0, 0.05) { translate([-0.8, LOW]) square([1.6, 6.7 - LOW]); translate([0, 6.7]) circle(0.8, $fn = 12); }
    material(WALL) slab(0, 0.2) { translate([-0.95, 8.4]) square([1.9, 0.2]); translate([-0.95, 10.4]) square([1.9, 0.2]); }
    material("sash-window") slab(0, 0.04) translate([-0.75, 8.6]) square([1.5, 1.8]);
  }
  // Rough wedge stones round every arch, and a ledge where each arch springs.
  translate([0, FRONT, 0]) {
    for (side = [-1, 1], x = ARCHES) translate([side * x, 0, 0]) {
      translate([0, 0, 9]) wedges(2, 1.05, 9, 0.12, ROUGH);
      for (e = [-1, 1]) material(ROUGH) box([e * 2.45 - 0.45, -0.14, 8.7], [e * 2.45 + 0.45, 0.02, 9]);
    }
    for (x = [-5.3, 0, 5.3]) translate([x, 0, 9.1]) wedges(1.9, 0.75, 7, 0.1, ROUGH);
    material(WALL) for (i = [0 : 16]) let (c = 180 - (i + 0.5) * 180 / 17, h = 4.6, o = i % 2 == 1 ? 1 : 1.3)
      slab(0.02, 0.14) polygon([for (p = [[c + h, 0], [c + h, o], [c - h, o], [c - h, 0]]) [(6.6 + p[1]) * cos(p[0]), 4.2 + (3.35 + p[1]) * sin(p[0])]]);
    // The carved head on its keystone.
    material(CARVED) translate([0, -0.2, 0]) turned([[0.2, 7.5], [0.5, 8], [0.45, 8.6], [0.1, 9]], 8);
  }

  // The ledge and the balustrade along the edge, which stop at the water gates.
  for (part = [[-END, -GATE - 6.95], [-GATE + 6.95, GATE - 6.95], [GATE + 6.95, END]]) {
    material(WALL) box([part[0], FRONT - 0.3, TOP - 0.01], [part[1], FRONT + 0.4, FLOOR + 0.05]);
    parapet([[part[0], FRONT - 0.2], [part[1], FRONT - 0.2]], FLOOR + 0.05, 1, pier = 6.15, gap = 0.5);
  }
  for (x = [-END, END]) parapet(x < 0 ? [[x, -5.4], [x, FRONT]] : [[x, FRONT], [x, -5.4]], FLOOR, 1, gap = 0.6);

  // The paving of the terrace, with the bridges over the light well to the house, and the wall and floor of the light well.
  material("paving") {
    box([-END + 0.02, FRONT + 0.3, TOP - 0.02], [END - 0.02, INNER, FLOOR]);
    box([-1.4, INNER - 0.1, FLOOR - 0.5], [1.4, HOUSE - 1.15, FLOOR]);
    for (side = [-1, 1]) scale([side, 1, 1]) {
      box([51.2, INNER - 0.1, FLOOR - 0.5], [63.5, HOUSE + 0.02, FLOOR]);
      box([83.6, INNER - 0.1, LOW], [END - 0.02, -5.4, FLOOR]);
    }
  }
  material(DARK) for (side = [-1, 1]) scale([side, 1, 1]) box([0, INNER - 0.1, LOW], [83.7, HOUSE + 0.1, WELL]);
  // At the east end the survey finds it covered.
  material("paving") box([63.4, INNER - 0.1, WELL], [83.7, HOUSE + 0.02, FLOOR]);
  for (part = [[1.4, 51.2], [63.5, 83.6]]) {
    if (part[0] < 60) parapet([[part[1], INNER], [part[0], INNER]], FLOOR, 0.95, gap = 0.6);
    parapet([[-part[0], INNER], [-part[1], INNER]], FLOOR, 0.95, gap = 0.6);
  }
  for (side = [-1, 1], x = [1.4, 51.2, 63.5]) if (side * x != 63.5) parapet([[side * x, INNER], [side * x, HOUSE - 0.2]], FLOOR, 0.95, gap = 0.6);

  // A sheet of green glass keeps the wind off the tables at the west end.
  material("glass") box([-83.6, INNER + 0.9, FLOOR], [-64, INNER + 0.95, FLOOR + 1.9]);
  // The water gates.
  for (x = [-GATE, GATE]) translate([x, 0, 0]) water_gate();

  // The low balustrade along the pavement of the Embankment, and the lamps on the terrace.
  for (part = [[-END, -65.2], [-49.5, -3.4], [3.4, 49.5], [65.2, END]]) {
    material(DARK) box([part[0], -28.3, LOW], [part[1], -27.8, 5.2]);
    parapet([[part[0], -28.2], [part[1], -28.2]], 5.2, 1.5, pier = 3.1, gap = 0.45);
  }
  for (side = [-1, 1], x = [8, 22, 36, 48.5, 66.5, 80]) lamp([side * x, FRONT + 0.9, FLOOR], 3.6);
}

// The wedge stones round a half-round arch that stand out, which is every other one, and the keystone most of all.
module wedges(radius, long, count = 5, proud = 0.08, stone = WALL) material(stone) for (i = [0 : count - 1]) if (i % 2 == 0 || i == (count - 1) / 2) let (a = 180 * (i + 0.5) / count, w = 180 / count * 0.44, key = i == (count - 1) / 2)
  slab(0.02, key ? proud * 2 : proud) polygon([for (p = [[-w, 0], [-w, long * (key ? 1.3 : 1)], [w, long * (key ? 1.3 : 1)], [w, 0]]) (radius + p[1]) * [cos(a + p[0]), sin(a + p[0])]]);

// A balustrade that is seen from some way off: plain three-sided balusters between a foot and a rail, with a pier about every `pier`.
module parapet(path, from, high = 0.95, pier = 3.6, gap = 0.55, stone = WALL) material(stone) for (i = [0 : len(path) - 2])
  let (a = path[i], b = path[i + 1], long = norm(b - a), piers = max(1, round(long / pier)), one = long / piers, count = floor((one - 0.75) / gap))
  stand(a, b) translate([0, 0, from]) {
    box([-0.1, -0.05, -0.05], [long + 0.1, 0.3, 0.18]);
    box([-0.15, -0.1, high - 0.16], [long + 0.15, 0.35, high]);
    for (k = [0 : piers]) translate([k * one, 0, 0]) box([-0.33, -0.08, 0], [0.33, 0.33, high + 0.04]);
    if (count > 0) for (k = [0 : piers - 1], j = [0 : count - 1]) translate([k * one + one / 2 + (j - (count - 1) / 2) * gap, 0.125, 0.17]) rotate(90) cylinder(r = 0.13, h = high - 0.32, $fn = 3);
  }

// A lamp post with a lantern, `high` metres high.
module lamp(at, high = 4) translate(at) {
  material("black-iron") {
    box([-0.2, -0.2, 0], [0.2, 0.2, 0.5]);
    cylinder(r1 = 0.09, r2 = 0.05, h = high - 0.65, $fn = 6);
    translate([0, 0, high - 0.12]) cylinder(r1 = 0.3, r2 = 0.05, h = 0.25, $fn = 4);
  }
  material("window-glass") translate([0, 0, high - 0.7]) cylinder(r1 = 0.15, r2 = 0.26, h = 0.6, $fn = 4);
}

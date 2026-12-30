use <openheritage-1.scad>

// The iron road bridge of 1867. x runs along it, from the Cookham side, and zero is the water. The deck, the rails and the
// piers, 12.4 m apart, are from the laser survey. The girders, pillars, brackets and railing are from two photographs
// taken from the river.
PIERS = [for (i = [-3 : 3]) i * 12.4 - 1.5];
ENDS = [-51, 48.5];
HALF = 3.6;              // from the middle of the road to the parapets
function deck(x) = 4.95 - 0.000235 * x * x;    // the road rises to the middle
GIRDER = [-0.95, 0.38];  // its bottom and top, from the road
RAIL = 1.1;
PAINT = "sky-blue-paint";
STEPS = 20;
function along(i) = ENDS[0] + (ENDS[1] - ENDS[0]) * i / STEPS;

for (i = [0 : STEPS - 1]) let (a = along(i), b = along(i + 1)) {
  material("paving") hull() for (x = [a, b]) translate([x, 0, deck(x)]) box([-0.01, -HALF, -0.3], [0.01, HALF, 0]);
  for (side = [-1, 1]) {
    // The deep plate, with a lip along its top and its bottom.
    material(PAINT) for (g = [[0.06, GIRDER[0], GIRDER[1]], [0.3, GIRDER[1] - 0.09, GIRDER[1]], [0.3, GIRDER[0], GIRDER[0] + 0.09]])
      hull() for (x = [a, b]) translate([x, side * HALF, deck(x)]) box([-0.01, -g[0], g[1]], [0.01, g[0], g[2]]);
    material("iron") hull() for (x = [a, b]) translate([x, side * HALF, deck(x)]) box([-0.01, -0.06, RAIL - 0.07], [0.01, 0.06, RAIL]);
  }
}
// Upright ribs on the plates, and the railing of rings.
for (side = [-1, 1]) {
  material(PAINT) for (x = [ENDS[0] + 0.2 : 2.07 : ENDS[1]]) translate([x, side * HALF, deck(x)]) box([-0.06, -0.24, GIRDER[0]], [0.06, 0.24, GIRDER[1]]);
  material("iron") for (x = [ENDS[0] + 0.3 : 0.5 : ENDS[1]]) translate([x, side * HALF, deck(x) + (GIRDER[1] + RAIL - 0.05) / 2]) rotate([90, 0, 0])
    linear_extrude(0.04, center = true) difference() { circle(r = 0.34, $fn = 6); circle(r = 0.3, $fn = 6); }
}
// Each pier has two slender pillars in dark casings at the water, curved brackets, and crossed ties between them.
for (x = PIERS) {
  for (side = [-1, 1]) translate([x, side * (HALF - 0.1), 0]) {
    material("dark-timber") translate([0, 0, -2]) cylinder(r = 0.36, h = 3.3, $fn = 10);
    material(PAINT) {
      translate([0, 0, 1.2]) cylinder(r = 0.2, h = deck(x) + GIRDER[0] - 1.1, $fn = 10);
      translate([0, 0, deck(x) + GIRDER[0] - 1.75]) cylinder(r = 0.27, h = 0.12, $fn = 10);
      for (s = [-1, 1], k = [0 : 5]) let (p = function(k) [s * (0.15 + 1.75 * (1 - cos(k * 15))), 0, deck(x) + GIRDER[0] - 1.45 + 1.45 * sin(k * 15)]) bar(p(k), p(k + 1), 0.1);
      for (s = [-1, 1]) bar([s * 0.15, 0, deck(x) + GIRDER[0] - 0.6], [s * 0.75, 0, deck(x) + GIRDER[0] - 0.05], 0.06);
    }
  }
  material("iron") {
    for (s = [-1, 1]) bar([x, s * (HALF - 0.1), 1.4], [x, -s * (HALF - 0.1), deck(x) + GIRDER[0] - 0.1], 0.08);
    box([x - 0.12, -HALF, deck(x) + GIRDER[0] - 0.02], [x + 0.12, HALF, deck(x) + GIRDER[0] + 0.3]);
  }
}
// White timber fenders keep boats off the piers in the middle of the river.
material("white-paint") for (i = [1 : 5]) let (x = PIERS[i]) for (y = [-HALF - 1.1, HALF + 1.1]) { for (z = [0.35, 0.95]) box([x - 2.6, y - 0.08, z], [x + 2.6, y + 0.08, z + 0.32]); for (q = [-2.4, 0, 2.4]) box([x + q - 0.13, y - 0.2, -1.5], [x + q + 0.13, y + 0.2, 1.6]); }
// Brick piers with stone caps where the bridge meets each bank.
for (x = ENDS, side = [-1, 1]) translate([x, side * (HALF + 0.05), 0]) {
  material("brick") box([-0.45, -0.45, -0.5], [0.45, 0.45, deck(x) + 1.35]);
  material("weathered-stone") { box([-0.55, -0.55, deck(x) + 1.3], [0.55, 0.55, deck(x) + 1.5]); box([-0.42, -0.42, deck(x) + 1.45], [0.42, 0.42, deck(x) + 1.7]); }
}
material("brick") for (x = ENDS) box([x - 0.4, -HALF, -0.5], [x + 0.4, HALF, deck(x) - 0.3]);

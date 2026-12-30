// The George and Pilgrims, on the High Street. Lengths are in metres. The front faces minus y, on to the street, and zero is at
// the foot of its middle, 19.4 m above the sea. The heights are from the laser survey, the front from photographs.

use <openheritage-1.scad>

STONE = "weathered-stone";
TRIM = "stained-grey-stone";
GLASS = "leaded-panes";
W = 3.95;                  // half the width of the front
BANDS = [4.15, 8.85];
SILL = 11.6;
TOP = 13.1;
ORIEL = [[-3.3, 0], [-2.75, -0.8], [-0.95, -0.8], [-0.4, 0]];
FLOORS = [[1.2, 2.5], [5.5, 2.9], [9.35, 1.7]];   // the foot and height of the windows on each floor

module window(width, height) opening("pointed", width, height, depth = 0.18, fill = GLASS, sides = TRIM, ring = TRIM, ring_width = 0.08, proud = 0.05, rise = width * 0.35);
// Windows in a row, side by side.
module row(from, to, lights, floor) let (width = (to - from) / lights)
  for (i = [0 : lights - 1]) translate([from + (i + 0.5) * width, 0, FLOORS[floor][0]]) window(width - 0.2, FLOORS[floor][1]);
module oriel_sides() for (i = [0 : 2]) stand(ORIEL[i], ORIEL[i + 1]) let ($long = norm(ORIEL[i + 1] - ORIEL[i]), $i = i) children();

openings() {
  material(STONE) {
    box([-W, 0, -0.5], [W, 16.8, 11.3]);
    box([-W, 0, 11], [W, 0.4, SILL]);
    translate([0, 0, -0.5]) linear_extrude(SILL + 0.5) polygon(concat(ORIEL, [[-0.4, 0.1], [-3.3, 0.1]]));
  }
  translate([0.85, 0, 0]) opening("segmental", 1.7, 3.2, depth = 0.9, fill = "shadow", sides = TRIM, ring = TRIM, ring_width = 0.22, proud = 0.12, rise = 0.6);
  for (f = [0 : 2]) {
    row(2.05, 3.5, 2, f);
    if (f > 0) translate([0, 0, f == 1 ? 1.1 : 0]) let (low = FLOORS[f][0], high = f == 1 ? 1.7 : FLOORS[f][1])
      for (i = [0 : 2]) translate([0.2 + i * 0.55, 0, low]) window(0.4, high);
    oriel_sides() for (n = [0 : $i == 1 ? 2 : 0]) translate([($i == 1 ? (n + 0.5) / 3 : 0.5) * $long, 0, FLOORS[f][0]]) window($i == 1 ? 0.46 : 0.6, FLOORS[f][1]);
  }
  for (z = [1.3, 5.6, 9.3], x = [-2, 1.8]) translate([x, 16.8, z]) rotate(180) opening("flat", 1.1, 1.5, depth = 0.15, fill = "sash-window", sides = TRIM);
}
material(TRIM) {
  // Bands between the floors, which go round the bay.
  for (z = concat(BANDS, [SILL - 0.35])) {
    box([-W, -0.14, z], [W, 0.05, z + 0.2]);
    oriel_sides() box([-0.05, -0.14, z], [$long + 0.05, 0.05, z + 0.2]);
  }
  // Tall shafts at both ends and beside the door.
  for (x = [-3.75, 3.75]) { box([x - 0.22, -0.32, -0.5], [x + 0.22, 0.05, SILL]); box([x - 0.3, -0.42, -0.5], [x + 0.3, 0.05, 0.9]); }
  for (x = [-0.2, 1.9]) box([x - 0.09, -0.16, 0], [x + 0.09, 0.05, SILL]);
  // Panels cut into the wall under the windows.
  for (x = [2.05 : 0.36 : 3.5]) for (r = [[4.35, 5.4], [8.35, 8.85]]) box([x - 0.03, -0.06, r[0]], [x + 0.03, 0.02, r[1]]);
  // The three carved shields over the door.
  box([-0.1, -0.12, 4.3], [1.8, 0.05, 4.4]);
  box([-0.1, -0.12, 5.35], [1.8, 0.05, 5.47]);
  for (i = [0 : 2]) translate([0.2 + i * 0.6, 0, 4.5]) { slab(0.02, 0.05) square([0.5, 0.8], center = false); }
  battlements([[-W, 0], ORIEL[0], ORIEL[1], ORIEL[2], ORIEL[3], [W, 0]], 0.3, SILL - 0.1, 12.4, TOP, merlon = 0.62, gap = 0.45, cap = 0.08);
}
material("shadow") for (i = [0 : 2]) translate([0.25 + i * 0.6, 0, 4.55]) slab(0.01, 0.055) square([0.4, 0.7]);
material("pale-golden-stone") for (i = [0 : 2]) translate([0.45 + i * 0.6, -0.05, 4.65]) slab(0.02, 0.06) polygon([[-0.14, 0.5], [0.14, 0.5], [0.13, 0.15], [0, 0], [-0.13, 0.15]]);
// The roof runs back from the street behind the battlements.
translate([0, 0.5, 0]) house([-W, 0], [W, 16.3], 11.4, 13.8, STONE, "clay-tile", along = "y", overhang = 0.02, base = 10.9);
translate([3.3, 6, 11.5]) chimney([0.8, 1.6], 3.4, stone = "old-red-brick", pots = 3);
// The hanging sign.
material("black-iron") { bar([-0.2, -0.1, 7.7], [-0.2, -2, 7.7], 0.05); bar([-0.2, -0.1, 8.4], [-0.2, -1.9, 7.75], 0.04); }
material("dark-green-paint") box([-0.24, -1.9, 6.2], [-0.16, -1, 7.55]);
material("door") box([0.05, 0.75, 0], [0.8, 0.85, 2.5]);

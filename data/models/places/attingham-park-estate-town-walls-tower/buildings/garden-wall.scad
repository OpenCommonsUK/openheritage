// Rough red sandstone wall from the tower to 26 Town Walls, with its door, the
// water pump, and the lean-to seen over it. Zero is at tower (1, -8), so
// x = tower's x - 1 and y = tower's y + 8. +x faces the street.
use <openheritage-1.scad>

FACE = 0.4;  BACK = -0.05;       // 0.45 thick
YS = -4.5;   YN = 5.6;           // from 26 Town Walls to the tower
TOP = 1.9;                       // top of the coping (survey and photographs)
DOOR = [-3.85, -2.95];           // the plank door, near the far end
DOOR_TOP = 1.55;

function r1(a, b, s) = rands(a, b, 1, s)[0];
function cuts(u0, u1, a, b, s, i = 0) = u1 - u0 <= b ? [[u0, u1]] :
  let(w = min(r1(a, b, s + i), u1 - u0 - a * 0.7))
  concat([[u0, u0 + w]], cuts(u0 + w, u1, a, b, s, i + 1));
RED = [[0.2, "dark-red-sandstone"], [0.42, "worn-red-sandstone"], [0.64, "pink-sandstone"], [0.84, "lichened-sandstone"], [0.89, "red-sandstone"], [0.95, "weathered-sandstone"], [1, "carved-grey-stone"]];
function pick(r, i = 0) = r <= RED[i][0] ? RED[i][1] : pick(r, i + 1);

// an uneven stone filling a box, its edges knocked off at random
module lump(lo, hi, s, k = 0.06) {
  j = rands(0.01, k, 24, s);
  hull() for (a = [0, 1], b = [0, 1], c = [0, 1]) let(n = a * 4 + b * 2 + c)
    translate([a ? hi[0] - j[n] * 0.7 : lo[0], b ? hi[1] - j[n + 8] : lo[1] + j[n + 8], c ? hi[2] - j[n + 16] : lo[2] + j[n + 16]])
      cube(0.001);
}
// courses of rubble on the street face from y0 to y1
module rubble(y0, y1, z0, z1, s) {
  rows = cuts(z0, z1, 0.24, 0.36, s);
  for (j = [0:len(rows) - 1]) let(cs = cuts(y0, y1, 0.3, 0.65, s + 41 * j))
    for (k = [0:len(cs) - 1]) let(n = s + j * 97 + k * 11)
      material(pick(r1(0, 1, n)))
        lump([FACE - 0.1, cs[k][0] + 0.008, rows[j][0] + 0.008], [FACE + r1(0.03, 0.08, n + 3), cs[k][1] - 0.008, rows[j][1] - 0.008], n, 0.025);
}

material("brown-sandstone") {
  translate([BACK, YS, -3.6]) cube([FACE - BACK, DOOR[0] - YS, TOP + 3.45]);
  translate([BACK, DOOR[1], -3.6]) cube([FACE - BACK, YN - DOOR[1], TOP + 3.45]);
  translate([BACK, DOOR[0] - 0.01, DOOR_TOP]) cube([FACE - BACK - 0.01, DOOR[1] - DOOR[0] + 0.02, TOP - DOOR_TOP - 0.16]);
  translate([BACK, DOOR[0] - 0.01, -3.6]) cube([FACE - BACK - 0.01, DOOR[1] - DOOR[0] + 0.02, 3.0]);
}
rubble(YS, DOOR[0] - 0.02, -1.0, TOP - 0.18, 17);
rubble(DOOR[1] + 0.02, YN, -1.0, TOP - 0.18, 29);
rubble(DOOR[0], DOOR[1], DOOR_TOP + 0.03, TOP - 0.16, 43);

// rough coping, with moss lying on it
cope = cuts(YS, YN, 0.35, 0.75, 61);
for (i = [0:len(cope) - 1]) {
  material(i % 3 == 0 ? "carved-dark-stone" : "worn-red-sandstone")
    lump([BACK - 0.07, cope[i][0] + 0.005, TOP - 0.19], [FACE + 0.13, cope[i][1] - 0.005, TOP + r1(-0.02, 0.07, 70 + i)], 80 + i, 0.1);
  if (i % 3 != 2) material("rough-turf")
    translate([r1(0.1, 0.3, 90 + i), (cope[i][0] + cope[i][1]) / 2, TOP - 0.02])
      rotate(r1(0, 90, 93 + i)) scale([r1(0.14, 0.24, 91 + i), r1(0.2, 0.4, 92 + i), 0.045]) sphere(1, $fn = 7);
}

// grey plank door, set back
material("grey-paint") for (i = [0:5]) translate([FACE - 0.14, DOOR[0] + i * 0.15 + 0.004, -0.6])
  cube([0.06, 0.142, DOOR_TOP + 0.58]);
material("black-iron") translate([FACE - 0.09, DOOR[1] - 0.17, 0.55]) cube([0.04, 0.09, 0.09]);

// stump of wall against the tower, with one rounded slope up to the ledge
material("worn-red-sandstone") translate([BACK, 0, 0]) rotate([90, 0, 90]) linear_extrude(FACE + 0.04 - BACK)
  polygon([[4.4, 1.7], [5.62, 1.7], [5.62, 2.8], [5.3, 2.72], [4.95, 2.5], [4.65, 2.2], [4.4, 1.9]]);

// lean-to behind the wall, against the tower's -y side
lean_to([-2.6, 3.7], [-0.04, 5.6], 1.95, 2.75, walls = "dark-red-sandstone", roof = "slate", up = "y", base = -3.6);

// cast iron water pump on the pavement, about 1.5 m from the tower
translate([FACE + 0.27, 3.95, -0.14]) {
  material("black-iron") scale(0.87) {
    turned([[0.2, 0], [0.2, 0.1], [0.16, 0.14], [0.155, 0.24], [0.115, 0.29], [0.11, 0.86], [0.13, 0.88], [0.13, 0.9],
            [0.115, 0.93], [0.17, 1.02], [0.18, 1.04], [0.18, 1.1], [0.15, 1.11], [0.145, 1.2], [0.11, 1.29],
            [0.05, 1.34], [0.025, 1.36], [0.025, 1.4], [0.055, 1.45], [0.0, 1.49]], 16);
    for (a = [0:30:330]) rotate(a) translate([0.098, -0.012, 0.31]) cube([0.025, 0.024, 0.5]);
    translate([0.23, 0, 0.07]) difference() {
      cylinder(r = 0.13, h = 0.1, $fn = 14);
      translate([0, 0, 0.03]) cylinder(r = 0.095, h = 0.1, $fn = 14);
    }
  }
  // the lion's mask: flat, wider at the top, with a brow, a muzzle and a dark mouth
  material("fresh-white-paint") {
    translate([0.075, 0, 0]) rotate([90, 0, 90]) linear_extrude(0.05)
      polygon([[-0.05, 0.69], [0.05, 0.69], [0.085, 0.76], [0.1, 0.87], [0.06, 0.92], [-0.06, 0.92], [-0.1, 0.87], [-0.085, 0.76]]);
    translate([0.12, -0.065, 0.838]) cube([0.022, 0.13, 0.022]);
    translate([0.12, -0.03, 0.745]) cube([0.025, 0.06, 0.07]);
  }
  material("shadow") translate([0.12, -0.022, 0.722]) cube([0.012, 0.044, 0.018]);
}

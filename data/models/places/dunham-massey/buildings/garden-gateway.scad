// The gateway from the garden to the road: big blocks of stone, a keystone, a cornice, and an iron gate with the family's crest.
// Lengths are in metres. x runs along the wall. Plan and heights are from the laser survey, and proportions from a photograph.

use <openheritage-1.scad>

WIDE = 0.56;     // half the opening
OUT = 1.05;      // half the gateway
HEAD = 2.15;

translate([-0.25, -0.25, 0]) {
  material("lichened-stone") {
    for (side = [-1, 1], i = [0 : 6]) box([side * (WIDE + OUT) / 2 - (OUT - WIDE) / 2 - (i % 2) * 0.015, -0.36 - (i % 2) * 0.02, 0.32 * i - (i == 0 ? 0.4 : 0)], [side * (WIDE + OUT) / 2 + (OUT - WIDE) / 2 + (i % 2) * 0.015, 0.36 + (i % 2) * 0.02, 0.32 * i + 0.305]);
    box([-OUT + 0.02, -0.34, -0.3], [-WIDE - 0.02, 0.34, HEAD]);
    box([WIDE + 0.02, -0.34, -0.3], [OUT - 0.02, 0.34, HEAD]);
    box([-OUT, -0.36, HEAD - 0.01], [OUT, 0.36, 2.66]);
  }
  material("sooty-stone") {
    for (turn = [0, 180]) rotate(turn) translate([0, -0.36, 0]) slab(0.05, 0.07) polygon([[-0.15, HEAD - 0.03], [0.15, HEAD - 0.03], [0.23, 2.67], [-0.23, 2.67]]);
    box([-OUT - 0.05, -0.41, 2.65], [OUT + 0.05, 0.41, 2.84]);
    hull() { box([-OUT - 0.07, -0.43, 2.83], [OUT + 0.07, 0.43, 2.84]); box([-OUT - 0.2, -0.56, 2.93], [OUT + 0.2, 0.56, 2.96]); }
    box([-OUT + 0.02, -0.34, 2.95], [OUT - 0.02, 0.34, 3.25]);
  }
  gate();
  // The garden wall on both sides, which rises to meet the stone
  for (wall = [[-2.3, -OUT + 0.02, 0.1], [1.75, OUT - 0.02, -0.1]]) let (a = min(wall[0], wall[1]), b = max(wall[0], wall[1]), rise = wall[2] > 0 ? [2.45, 2.45] : [2.6, 2.1]) {
    material("old-brick") translate([0, 0.2, 0]) rotate([90, 0, 0]) linear_extrude(0.4) polygon([[a, -0.5], [b, -0.5], [b, rise[1]], [a, rise[0]]]);
    material("sooty-stone") translate([0, 0.26, 0]) rotate([90, 0, 0]) linear_extrude(0.52) polygon([[a, rise[0]], [b, rise[1]], [b, rise[1] + 0.1], [a, rise[0] + 0.1]]);
  }
}
module ring(at, r, thick = 0.018) translate([at[0], 0.02, at[1]]) rotate([90, 0, 0]) linear_extrude(0.03) difference() { circle(r, $fn = 20); circle(r - thick * 1.6, $fn = 20); }
module gate() material("black-iron") {
  for (x = [-WIDE + 0.03, WIDE - 0.03]) box([x - 0.025, -0.02, 0.05], [x + 0.025, 0.03, HEAD - 0.03]);
  for (z = [0.08, 0.8, 0.9, HEAD - 0.07]) box([-WIDE, -0.02, z], [WIDE, 0.02, z + 0.03]);
  for (i = [-5 : 5]) translate([0.092 * i, 0, 0.08]) cylinder(r = 0.012, h = 0.74, $fn = 5);
  // Scrolls round the crest, each a line that winds in on itself
  for (x = [-1, 1], up = [-1, 1]) translate([0, 0, 1.5]) {
    scroll([x * 0.27, up * 0.3], 0.15, x, up);
    scroll([x * 0.41, up * 0.1], 0.1, -x, up);
    scroll([x * 0.1, up * 0.42], 0.1, x, -up);
    scroll([x * 0.42, up * 0.5], 0.085, x, -up);
    scroll([x * 0.25, up * 0.52], 0.07, -x, up);
  }
  ring([0, 1.5], 0.22, 0.02);
  for (a = [0 : 30 : 330]) ring([0.25 * cos(a), 1.5 + 0.25 * sin(a)], 0.035, 0.012);
  // Three leopards' faces under a crown
  translate([0, 0.01, 1.5]) rotate([90, 0, 0]) linear_extrude(0.02) { for (x = [-0.09, 0, 0.09]) translate([x, x == 0 ? -0.1 : -0.03]) circle(0.045, $fn = 8); polygon([[-0.09, 0.05], [-0.11, 0.14], [-0.04, 0.1], [0, 0.16], [0.04, 0.1], [0.11, 0.14], [0.09, 0.05]]); }
}
module scroll(at, r, x, up) translate([at[0], 0.02, at[1]]) rotate([90, 0, 0]) linear_extrude(0.025) scale([x, up]) for (k = [0 : 17]) hull() for (j = [k, k + 1]) rotate(j * 32) translate([r * (1 - 0.045 * j), 0]) circle(0.013, $fn = 5);
// Climbing leaves: a round tuft at each of these points, which grow into one another
module climbs(points, size, seed) { r = rands(0.5, 1.4, len(points), seed); material("climbing-leaves") for (i = [0 : len(points) - 1]) translate(points[i]) rotate([130 * r[i], 40 * r[i], 360 * r[i]]) scale([1.15, 0.9, 0.6]) sphere(size * r[i], $fn = 7); }

// Shrubs on both sides of the path that comes to it through the garden. What they are is from the photograph, and their places a guess
module shrub(at, wide, high, seed) let (q = rands(0, 1, 1200, seed)) climbs([for (i = [0 : 109]) let (a = 360 * q[i], h = q[i + 400], out = wide * sqrt(1 - h * h) * (0.75 + 0.25 * q[i + 800])) [at[0] + out * cos(a), at[1] + out * sin(a), at[2] + high * h]], 0.24, seed);
shrub([-2.6, -1.7, -0.3], 0.9, 1.3, 1);
shrub([-3.1, -3.7, -0.45], 1.2, 1.7, 2);
shrub([-2.9, -5.8, -0.45], 1.1, 1.2, 3);
shrub([2.5, -1.6, -0.3], 0.8, 1, 4);
shrub([2.9, -3.8, -0.4], 1, 0.9, 5);
shrub([3, -5.9, -0.4], 1, 1, 6);
// A dark yew stands beside the gate
material("hedge") { t = rands(0, 1, 400, 7); for (i = [0 : 89]) let (h = t[i], a = 2000 * t[i + 100], out = 0.65 * (1 - 0.75 * h)) translate([-2.5 + out * cos(a), -0.9 + out * sin(a), -0.2 + 3.2 * h]) rotate([60 * t[i + 200], 0, a]) scale([0.6, 0.6, 1.3]) sphere(0.26, $fn = 7); }
material("weathered-stone") translate([0, 0, -0.3]) box([-0.8, -0.95, 0], [0.8, -0.3, 0.22]);

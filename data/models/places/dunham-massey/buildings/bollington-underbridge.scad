// The underbridge at Little Bollington: a cobbled lane goes through the canal's bank, between two stone portals.
// Lengths are in metres. x runs along the lane, and the canal crosses above it. Heights are from the laser survey, and the
// portals are measured from a photograph of one of them.

use <openheritage-1.scad>

// Climbing leaves: a round tuft at each of these points, which grow into one another
module climbs(points, size, seed) { r = rands(0.5, 1.4, len(points), seed); material("climbing-leaves") for (i = [0 : len(points) - 1]) translate(points[i]) rotate([130 * r[i], 40 * r[i], 360 * r[i]]) scale([1.15, 0.9, 0.6]) sphere(size * r[i], $fn = 7); }

WAY = 1.65;   // half the width of the lane under the arch

module portal(x, top) translate([x, 0, 0]) {
  openings() {
    union() {
      material("dark-stone") box([0, -3.4, -1.4], [3, 3.4, top - 1.4]);
      material("dark-stone") rotate([90, 0, 90]) translate([0, 0, 0.12]) linear_extrude(2.8) polygon([[-3.4, top - 1.45], [3.4, top - 1.45], [3.4, top], [1.7, top - 0.2], [0, top - 0.27], [-1.7, top - 0.2], [-3.4, top]]);
      material("sooty-stone") box([-0.12, -3.4, top - 1.55], [1.6, 3.4, top - 1.38]);
    }
    stand([0, 3.4], [0, -3.4]) translate([3.4, 0, -0.75]) opening("segmental", 2 * WAY, 3.5, depth = 3.2, sides = "sooty-stone", ring = "sooty-stone", ring_width = 0.42, proud = 0.09, rise = 1.35);
  }
  material("dark-stone") {
    rotate([90, 0, 90]) translate([0, 0, -0.08]) linear_extrude(1.7) polygon([[-3.5, top], [-1.7, top - 0.2], [0, top - 0.27], [1.7, top - 0.2], [3.5, top], [3.5, top + 0.15], [1.7, top - 0.05], [0, top - 0.12], [-1.7, top - 0.05], [-3.5, top + 0.15]]);
    for (side = [-1, 1]) box([-0.18, side * 3 - 0.4, -1.4], [0.2, side * 3 + 0.4, top + 0.1]);
  }
  // Low mossy walls hold up the bank on both sides of the lane, and get lower as they go
  for (wall = [[-1, 9, 2.4], [1, 3.6, 0.9]]) material("sooty-stone") for (k = [0 : 5]) let (a = k / 6, b = (k + 1) / 6)
    hull() for (t = [a, b]) translate([-wall[1] * t, wall[0] * (WAY + 0.45 + wall[2] * t * t), -1.4]) box([-0.02, -0.25, 0], [0.02, 0.25, 3 - 1 * t]);
  // Ivy on both shoulders and along the tops of the walls
  r = rands(0, 1, 700, 5);
  climbs(concat(
    [for (i = [0 : 109]) let (side = i % 3 == 0 ? 1 : -1) [-0.2 - 0.12 * r[i], side * (side < 0 ? 1.9 + 1.8 * r[i + 110] : 2.8 + 0.8 * r[i + 110]), (side < 0 ? 2.2 : 1.6) + (top - 1.9) * r[i + 220]]],
    [for (i = [0 : 89]) let (t = r[i + 330]) [-9 * t, -(WAY + 0.75 + 2.4 * t * t + 0.4 * r[i + 420]), 1.65 - 1 * t + 0.25 * r[i + 510]]],
    [for (i = [0 : 59]) let (t = r[i + 510]) [-3.6 * t, WAY + 0.55 + 0.9 * t * t + 0.5 * r[i + 600], 1.3 - 1 * t + 0.5 * r[i + 330]]]), 0.33, 21);
}
// The laser survey lost the bank beside each portal when the bridge was taken out of the ground, so it is filled in here: a
// level top beside the canal, `wide` metres of it, and a slope down to the low wall, which is `out` metres long at its foot
module bank(x, side, top, wide, out) translate([x, 0, 0]) {
  material("rough-turf") {
    hull() for (y = [3.3, 3.3 + wide]) translate([0, side * y, -1]) box([0.4, -0.05, 0], [4.5, 0.05, top + 0.55]);
    hull() {
      for (y = [3.3, 3.3 + wide]) translate([0.4, side * y, -1]) box([0, -0.05, 0], [0.1, 0.05, top + 0.45]);
      translate([-out * 0.45, side * 3.3, -1]) box([0, -0.05, 0], [0.1, 0.05, 1.6]);
      translate([-out, side * (3.3 + wide), -1]) box([0, -0.05, 0], [0.1, 0.05, 1]);
    }
  }
  // Brambles and rough grass all over the slope
  r = rands(0, 1, 900, 60 + wide);
  for (green = [["climbing-leaves", 0], ["hedge", 1], ["rough-turf", 2]]) material(green[0])
    for (i = [green[1] : 3 : 60 * wide]) let (t = r[i % 283], w = r[300 + i % 293], foot = -out * (0.45 + 0.55 * w), big = 0.18 + 0.42 * pow(r[600 + i % 281], 2))
      translate([0.4 + (foot - 0.4) * t, side * (3.4 + (wide - 0.2) * w), top - 0.6 + (0.3 - top + 0.6) * t]) rotate([70 * r[600 + i % 277] - 35, 60 * r[i % 271] - 30, 360 * r[300 + i % 269]]) scale([big, 0.75 * big, 0.6 * big]) sphere(1, $fn = 7);
  // A post and rail fence along the top
  material("silvered-timber") {
    for (y = [4.2 : 1.9 : 4.2 + wide]) translate([1.2, side * y, top - 0.6]) box([-0.06, -0.06, 0], [0.06, 0.06, 1.15]);
    for (z = [0.45, 0.9]) translate([1.2, side * (3.4 + wide / 2), top - 0.5 + z]) box([-0.03, -wide / 2, -0.04], [0.03, wide / 2, 0.04]);
  }
}
translate([0, 0.75, 0]) { bank(-11, 1, 6.2, 8, 6); bank(-11, -1, 6.2, 3, 2.5); }
translate([0, 0.75, 0]) rotate([0, 0, 180]) { bank(-10.6, 1, 6, 4, 4); bank(-10.6, -1, 6, 4.5, 5); }

// The canal's bank between the two portals, with the tunnel through it: a towpath on each side, and the bed of the canal
module tunnel(more = 0, half = 9) translate([-half, 0.75, -0.75]) rotate([90, 0, 90]) linear_extrude(2 * half) offset(delta = more) arch("segmental", 2 * WAY, 3.5, rise = 1.35);
material("sooty-stone") difference() { tunnel(0.3); translate([-0.5, 0, 0]) scale([1.1, 1, 1]) tunnel(); }
module earth(from, to) difference() { box(from, to); tunnel(0.05, 12); }
material("rough-turf") {
  earth([-9.9, -7.6, -1.5], [-5.4, 9.6, 5.7]);
  earth([7.3, -7.6, -1.5], [9.6, 9.6, 5.9]);
}
material("dark-sandstone") earth([-5.5, -7.6, -1.5], [7.4, 9.6, 4.4]);

// The lane, at the height that the survey found, which bends a little west of the bridge. Earth and dead leaves lie on both
// sides of it, as far as the low walls
LANE = [[-24, -0.1, -0.22], [-20, 0.2, -0.36], [-16, 0.6, -0.45], [-12, 0.75, -0.53], [14, 0.75, -0.74]];
module strip(half, up) for (i = [0 : len(LANE) - 2]) hull() for (p = [LANE[i], LANE[i + 1]]) translate([p[0], p[1], p[2] + up]) box([-0.05, -half, -1], [0.05, half, 0]);
material("tarmac") strip(1.35, 0);
material("ballast") { strip(1.6, -0.03); hull() { translate([-11, 0.75, -0.6]) box([0, -2, -0.9], [0.1, 2, 0]); translate([-20, 0.4, -0.45]) box([0, -4.3, -0.9], [0.1, 3.2, 0]); } }
module verge(from, to, out) let (r = rands(0, 1, 200, 77)) for (kind = [["rough-turf", 0], ["climbing-leaves", 1], ["hedge", 2]]) material(kind[0])
  for (side = [-1, 1], k = [kind[1] : 3 : 40]) let (n = 2 * k + (side + 1) / 2, x = from + (to - from) * r[n]) translate([x, 0.6 + side * (1.75 + out * r[n + 100]), -0.55]) rotate(360 * r[n]) scale([0.5, 0.35, 0.2]) sphere(1, $fn = 9);
verge(-21, -11.5, 0.7);
verge(10.8, 14, 0.2);

translate([0, 0.75, 0]) portal(-11, 6.3);
translate([0, 0.75, 0]) rotate([0, 0, 180]) portal(-10.6, 6);

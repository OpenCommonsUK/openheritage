// The mill: two storeys and an attic under two gables on the lower side, where the water leaves through an arch.
// Lengths are in metres. x runs along the main ridge, and minus y is the lower side.
// Plan and heights are from the laser survey, and the lower side is measured from a photograph taken square to it.

use <openheritage-1.scad>

FROM = [-6.9, -5.3];
TO = [7.2, 2.6];
EAVES = 3.2;              // on the upper side
RIDGE = 5.7;
LOW = -3.2;               // ground on the lower side
MID = (FROM[1] + TO[1]) / 2;
GABLES = [[-2.5, 2.95], [4.05, 2.65]];   // the middle of each, and half its width
// Each window on the lower side: middle, sill, how many lights, height
WINDOWS = [[-2.67, 2.2, 2, 0.8], [-0.54, 1.85, 2, 1.02], [-0.25, 0.4, 3, 0.88], [2.66, 2.05, 2, 0.95], [4.4, 2, 3, 0.92], [2.14, -0.65, 3, 0.8], [5.1, -0.22, 3, 0.82]];

module low_side() stand(FROM, [TO[0], FROM[1]]) translate([-FROM[0], 0, 0]) children();
module mullioned(w) translate([w[0], 0, w[1]]) opening("flat", 0.43 * w[2], w[3], depth = 0.16, fill = "lattice-window", ring = "darkened-stone", ring_width = 0.17, sill = "darkened-stone");

module drive_end() stand([FROM[0], TO[1]], FROM) children();

openings() {
  union() {
    house(FROM, TO, EAVES, RIDGE, walls = "worn-brick", roof = "stone-slate", overhang = 0, base = LOW - 0.6);
    for (g = GABLES) translate([g[0], 0, 0]) house([-g[1], FROM[1] - 0.04], [g[1], MID], EAVES, RIDGE - 0.08, walls = "worn-brick", roof = "stone-slate", along = "y", overhang = 0.05);
    house([-1, TO[1] - 0.2], [2.6, 5], 2.4, 3.9, walls = "worn-brick", roof = "stone-slate", along = "y", overhang = 0.1);
  }
  low_side() {
    translate([-2.35, 0, LOW + 0.4]) opening("round", 1.3, 3, depth = 1.2, fill = "shadow", ring = "darkened-stone", ring_width = 0.5, sides = "darkened-stone");
    translate([-4.95, 0, LOW + 0.4]) opening("flat", 1.1, 2.1, depth = 0.6, fill = "shadow", ring = "navy-door", ring_width = 0.12);
    for (w = WINDOWS) mullioned(w);
  }
  // The end that faces the drive, with its wide doorway
  drive_end() {
    translate([2.97, 0, 0.05]) opening("segmental", 1.5, 2.25, depth = 0.7, fill = "shadow", sides = "worn-brick", ring = "brick-lintel", ring_width = 0.16, proud = 0.01, rise = 0.16);
    translate([5.2, 0, 0.95]) opening("flat", 1.3, 0.78, depth = 0.16, fill = "lattice-window", ring = "darkened-stone", ring_width = 0.15, sill = "darkened-stone");
  }
  stand([TO[0], TO[1]], [-1, TO[1]]) translate([2.4, 0, 0.1]) opening("flat", 1.2, 2.1, depth = 0.15, fill = "door", ring = "ashlar");
}
low_side() {
  // Stone posts between the lights
  material("darkened-stone") for (w = WINDOWS, i = [1 : w[2] - 1]) slab(0.16, 0) translate([w[0] - 0.215 * w[2] + 0.43 * i - 0.05, w[1]]) square([0.1, w[3]]);
  // The grille in the arch
  material("black-iron") { for (i = [0 : 6]) translate([-2.89 + 0.18 * i, 0.06, LOW + 0.4]) cylinder(r = 0.02, h = 2.6, $fn = 6); for (z = [0.6, 1.5, 2.3]) box([-3, 0.05, LOW + 0.4 + z], [-1.7, 0.08, LOW + 0.45 + z]); }
  // Buttresses, with sloping tops
  material("darkened-stone") for (b = [[-4.1, 0.6, 0.5], [-0.85, 0.5, 0.2], [3.4, 0.55, 0.5]]) translate([b[0] - b[1] / 2, 0, 0]) rotate([90, 0, 90]) linear_extrude(b[1])
    polygon([[0.1, LOW - 0.6], [-0.75, LOW - 0.6], [-0.7, b[2] - 0.45], [0, b[2]], [0.1, b[2]]]);
  // The gutter pipes
  material("black-iron") for (x = [-5.75, 0.95, 6.75]) translate([x, -0.07, LOW + 0.3]) cylinder(r = 0.05, h = EAVES - LOW - 0.3, $fn = 8);
}
// Wide stones up the end gables, and at the corners, long and short in turn
material("darkened-stone") {
  for (x = [FROM[0] - 0.08, TO[0] - 0.2]) translate([x, 0, 0]) rotate([90, 0, 90]) linear_extrude(0.28)
    polygon([[FROM[1] - 0.3, EAVES - 0.1], [MID, RIDGE + 0.02], [TO[1] + 0.3, EAVES - 0.1], [TO[1] + 0.3, EAVES + 0.08], [MID, RIDGE + 0.22], [FROM[1] - 0.3, EAVES + 0.08]]);
  for (x = [FROM[0], TO[0]], y = [FROM[1], TO[1]], i = [0 : 20]) if (LOW + 0.32 * i < EAVES - 0.3)
    translate([x, y, LOW + 0.32 * i]) scale([x < 0 ? 1 : -1, y < 0 ? 1 : -1, 1]) box([-0.03, -0.03, 0], [i % 2 == 0 ? 0.55 : 0.3, i % 2 == 0 ? 0.3 : 0.55, 0.29]);
}
// The oval windows high in the end gables
module oval(ring) {
  material(ring) slab(0.05, 0.03) scale([0.5, 0.41]) circle(1, $fn = 24);
  material("lattice-window") slab(0.05, 0.045) scale([0.39, 0.3]) circle(1, $fn = 24);
}
drive_end() translate([3.35, 0, 3.35]) oval("brick-lintel");
stand([TO[0], FROM[1]], TO) translate([3.95, 0, 3.6]) oval("ashlar");
// The doorway's blue door stands open, and old millstones lean on the wall
drive_end() {
  translate([2.27, 0, 0.05]) rotate([0, 0, -80]) material("navy-door") box([0, -0.03, 0], [0.72, 0.03, 2.05]);
  material("navy-door") translate([2.97, 0, 2.12]) slab(0.3, -0.1) translate([-0.74, 0]) square([1.48, 0.12]);
  material("darkened-stone") for (x = [-0.215, 0.215]) translate([5.2 + x, 0, 0.95]) slab(0.16, 0) translate([-0.05, 0]) square([0.1, 0.78]);
  material("weathered-stone") for (m = [[5.2, 0.64], [1.55, 0.42], [0.7, 0.33]]) translate([m[0], -0.42, m[1] - 0.12]) rotate([78, 0, 0]) difference() {
    cylinder(r = m[1], h = 0.24, center = true, $fn = 24);
    cylinder(r = 0.09, h = 1, center = true, $fn = 10);
  }
}
// A stone wall holds up the ground beside this end
material("darkened-stone") box([FROM[0] - 8, FROM[1] - 0.25, LOW - 0.6], [FROM[0], FROM[1] + 0.1, 0.05]);
// An iron estate fence between two points, which are given with the height of the ground
module estate_rail(from, to, high = 1.15) material("black-iron") let (long = norm(to - from), n = max(1, round(long / 1.8))) {
  for (k = [0 : n]) translate(from + (to - from) * k / n) box([-0.022, -0.022, -0.3], [0.022, 0.022, high]);
  for (z = [0.3, 0.52, 0.74, 0.96, high]) bar(from + [0, 0, z], to + [0, 0, z], z == high ? 0.03 : 0.018);
}
// Railings along the top of that wall, by the low doorway and beside the arch
estate_rail([FROM[0] - 7.9, FROM[1] - 0.05, 0], [FROM[0] - 0.1, FROM[1] - 0.05, 0]);
estate_rail([FROM[0] - 0.1, FROM[1] - 0.05, 0], [FROM[0] - 0.1, -3.6, 0]);
estate_rail([-6.8, -6.5, -2.1], [-3.9, -6.3, -2.7]);
estate_rail([-0.7, -5.7, -2.8], [-0.4, -7.4, -3.2]);

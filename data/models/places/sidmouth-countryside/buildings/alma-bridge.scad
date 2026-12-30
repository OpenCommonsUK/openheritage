use <openheritage-1.scad>

// Alma Bridge, Sidmouth.
//
// Metres. x is east, y is north and z is up. Zero is the deck at the platform where the bridge turns.
// The way it takes is from OpenStreetMap, and everything else from a photograph.

WAY = [[-3.3, -15.2, -1.2], [2.8, -13.3, -1.1], [0.0, 0.0, 0.0], [20.4, 5.0, 1.0]];   // the middle of the deck, from the Esplanade to the cliff
WIDE = 2.1;
RAIL = 1.25;

// Something as wide as the deck, or as one of its edges, between two points on the way
module along(from, to, side, thick, low, high) {
  way = [to.x - from.x, to.y - from.y] / norm([to.x - from.x, to.y - from.y]); out = [way.y, -way.x];
  hull() for (p = [from, to], s = [-1, 1]) translate([p.x, p.y, p.z] + [out.x, out.y, 0] * (side + s * thick / 2)) translate([0, 0, low]) cylinder(r = 0.01, h = high - low, $fn = 4);
}

// A post that curves outwards, as the ribs of a boat do
module rib(at, turn) translate(at) rotate([0, 0, turn]) material("white-paint") rotate([90, 0, 0]) translate([0, 0, -0.04]) linear_extrude(0.08)
  polygon([[0, -0.35], [0.12, -0.35], [0.24, 0.1], [0.27, 0.5], [0.2, 0.95], [0.06, RAIL], [-0.04, RAIL], [0.1, 0.9], [0.16, 0.5], [0.13, 0.1]]);

// `trims` is how much the railings are shortened at each end where the way bends: [left, right], each [at the start, at the end]
module span(from, to, trims) {
  long = norm([to.x - from.x, to.y - from.y]); turn = atan2(to.y - from.y, to.x - from.x);
  material("concrete") along(from, to, 0, WIDE, -0.12, 0);
  for (side = [-1, 1]) {
    edge = side * WIDE / 2; out = [sin(turn), -cos(turn), 0] * edge;
    material("white-paint") along(from, to, edge, 0.12, -0.4, 0.05);
    trim = trims[side < 0 ? 0 : 1]; way = (to - from) / long; first = from + way * trim[0]; last = to - way * trim[1];
    material("cladding") for (up = [0.12, 1.02, RAIL]) along(first, last, edge + (up > 1.1 ? 0 : side * 0.12), 0.05, up - 0.025, up + 0.025);
    ribs = max(1, round(long / 1.7));
    for (k = [0 : ribs]) rib(first + (last - first) * k / ribs + out, turn + (side > 0 ? -90 : 90));
    bars = round(long / 0.2);
    material("cladding") for (k = [1 : bars - 1]) translate(first + (last - first) * k / bars + out * (1 + 0.12 / (WIDE / 2))) box([-0.01, -0.01, 0.1], [0.01, 0.01, 1.02]);
  }
}

IN = WIDE / 2; OUT = -WIDE / 2;
span(WAY[0], WAY[1], [[0, IN], [0, OUT]]);
span(WAY[1], WAY[2], [[IN, OUT], [OUT, IN]]);
span(WAY[2], WAY[3], [[OUT, 0], [IN, 0]]);
for (k = [1, 2]) translate(WAY[k]) material("concrete") rotate([0, 0, 13]) box([-WIDE / 2, -WIDE / 2, -0.13], [WIDE / 2, WIDE / 2, 0.01]);

// The platform stands on four posts, and the climb to it on one
material("white-paint") {
  rotate([0, 0, 13]) {
    for (x = [-1, 1], y = [-1, 1]) box([x - 0.12, y - 0.12, -4], [x + 0.12, y + 0.12, -0.13]);
    for (y = [-1, 1]) box([-1, y - 0.08, -1.3], [1, y + 0.08, -1.1]);
    for (x = [-1, 1]) box([x - 0.08, -1, -1.3], [x + 0.08, 1, -1.1]);
  }
  translate((WAY[1] * 0.6 + WAY[2] * 0.4)) translate([0, 0, -3]) cylinder(r = 0.16, h = 2.7, $fn = 12);
}

// What stands round it. Where these things are is judged from one photograph, taken at the end of the Esplanade

// The path goes on over a tall drum of stone at the foot of the cliff
DRUM = [WAY[3].x + 3.2, WAY[3].y - 2.2, 0];
translate(DRUM) {
  material("ragstone") {
    translate([0, 0, -5]) cylinder(r = 3.2, h = WAY[3].z + 5.02, $fn = 32);
    difference() {
      cylinder(r = 3.2, h = WAY[3].z + 0.6, $fn = 32);
      translate([0, 0, WAY[3].z]) cylinder(r = 2.85, h = 2, $fn = 32);
      translate([0, 0, WAY[3].z]) rotate([0, 0, 110]) box([0, -3.2, 0], [4, 3.2, 2]);
    }
  }
  material("iron") for (a = [-140 : 20 : 20]) rotate([0, 0, a]) {
    translate([3.02, 0, WAY[3].z + 0.6]) cylinder(r = 0.03, h = 0.7, $fn = 6);
    if (a < 20) for (up = [0.95, 1.3]) hull() for (b = [0, 20]) rotate([0, 0, b]) translate([3.02, 0, WAY[3].z + up]) cylinder(r = 0.025, h = 0.04, $fn = 6);
  }
}

// A tall lamp post with a flat round top
translate([0.3, -12.2, -2.7]) material("black-iron") {
  cylinder(r = 0.075, h = 6.6, $fn = 10);
  cylinder(r = 0.12, h = 1.1, $fn = 10);
  translate([0, 0, 6.6]) cylinder(r = 0.3, h = 0.07, $fn = 16);
}

// A signpost for the coast path, and a low fence of trellis
material("timber") {
  translate([-0.8, -17.1, -1.5]) {
    box([-0.05, -0.05, -0.5], [0.05, 0.05, 1.5]);
    rotate([0, 0, 40]) box([0, -0.025, 1.2], [0.75, 0.025, 1.4]);
  }
  translate([0, 0, -1.4]) stand([-0.2, -18], [2.8, -18.6]) {
    for (x = [0, 1.5, 3]) box([x - 0.05, -0.05, -0.6], [x + 0.05, 0.05, 1.2]);
    for (z = [0.1, 1.08]) box([0, -0.03, z], [3.05, 0.03, z + 0.06]);
    intersection() {
      box([0, -0.02, 0.1], [3.05, 0.02, 1.1]);
      for (k = [-4 : 14], s = [-1, 1]) translate([k * 0.27, 0, 0.6]) rotate([0, s * 45, 0]) box([-0.015, -0.015, -1], [0.015, 0.015, 1]);
    }
  }
}

// A low stone wall round a flower bed
material("brown-rubble") stand([-2.1, -16.1], [-4.6, -9.5]) box([0, 0, -3.2], [7.05, 0.35, -0.9]);

// The wall of the yard beside it, which hides the river from the end of the Esplanade
material("dark-rubble") stand([2.9, -18.7], [8.6, -20.2]) box([0, 0, -2.5], [5.9, 0.3, 0.75]);

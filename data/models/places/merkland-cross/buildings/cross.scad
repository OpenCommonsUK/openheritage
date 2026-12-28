// Merkland Cross. Lengths are in metres, and zero is the top of the base that the cross stands in.
// x runs along the arms of the cross, towards the east-south-east, and -y is the side that faces the motorway.

use <openheritage-1.scad>

// Written down: 9 feet 9 inches from the base to the top (1920), the head 2 feet 4 inches high and the foot of the shaft
// 13 inches across (1906). The rest is measured in a photograph from straight in front, against that height.
HEIGHT = 2.97;
HEAD = 0.348;         // from the middle of the head to the tip of each arm
FOOT = [0.33, 0.2];   // of the shaft
NECK = [0.235, 0.15];
CHAMFER = 0.045;
HEAD_THICK = 0.13;    // from a photograph taken nearly edge-on

BASE = [0.82, 0.8];   // the modern base at its top
BASE_FOOT = [0.9, 0.86];

// The mound, from the laser survey of 2025: each [distance from the cross, height]. By the base it is lower than the survey
// found, because photographs show more of the stone. Its last step only takes it under the ground
MOUND = [[1.7, -1.3], [1.6, -0.75], [1.5, -0.55], [1.25, -0.37], [1.0, -0.25], [0.75, -0.17], [0.5, -0.12], [0.3, -0.11]];

middle = HEIGHT - HEAD;  // of the head

module both_sides() {
  children();
  mirror([1, 0]) children();
}

module chamfered(size) {
  x = size[0] / 2;
  y = size[1] / 2;
  c = CHAMFER;
  polygon([[c - x, -y], [x - c, -y], [x, c - y], [x, y - c], [x - c, y], [c - x, y], [-x, y - c], [-x, c - y]]);
}

// The shaft narrows to its neck, and then to where the head grows out of it.
module shaft() {
  neck = middle - 0.27;
  hull() {
    translate([0, 0, -0.1]) linear_extrude(0.1) chamfered(FOOT);
    translate([0, 0, neck]) linear_extrude(0.01) chamfered(NECK);
  }
  hull() {
    translate([0, 0, neck]) linear_extrude(0.01) chamfered(NECK);
    translate([-0.045, -HEAD_THICK / 2, middle - 0.16]) cube([0.09, HEAD_THICK, 0.01]);
  }
}

// The two petals that curl away on either side of an arm. Each touches the next arm's
module petals() both_sides() {
  hull() {
    translate([0.03, 0.21]) circle(0.03, $fn = 10);
    translate([0.125, 0.25]) circle(0.034, $fn = 12);
  }
  hull() {
    translate([0.143, 0.24]) circle(0.057, $fn = 14);
    translate([0.146, 0.222]) circle(0.057, $fn = 14);
  }
}

// The pointed petal at the end of an arm
module tip() both_sides() polygon([[-0.01, 0.15], [0.036, 0.19], [0.05, 0.26], [0.037, 0.31], [0.012, HEAD], [-0.01, HEAD]]);

// Four round openings and a diamond in the middle leave four arms.
module arms() difference() {
  circle(0.2, $fn = 32);
  for (turn = [45 : 90 : 315]) rotate(turn) translate([0.17, 0]) circle(0.08, $fn = 20);
  circle(0.052, $fn = 4);
}

module head_outline() {
  arms();
  for (arm = [0 : 90 : 270]) rotate(arm) petals();
  for (arm = [-90 : 90 : 90]) rotate(arm) tip();
}

// Four fleurs-de-lis that meet in the middle, with worn edges and a band round each stem
module head() translate([0, 0, middle]) rotate([90, 0, 0]) {
  for (edge = [[0, 0.018], [0.018, 0.007], [0.045, 0]])  // how much thinner, and how far in from the outline
    linear_extrude(HEAD_THICK - edge[0], center = true) offset(delta = -edge[1]) head_outline();
  for (arm = [0 : 90 : 270]) rotate(arm) translate([0, 0.125]) cube([0.114, 0.03, HEAD_THICK + 0.02], center = true);
}

part("cross") material("carved-red-sandstone") {
  shaft();
  head();
}

part("base") material("carved-red-sandstone") hull() {
  translate([0, 0, -0.02]) linear_extrude(0.02) square(BASE, center = true);
  translate([0, 0, -0.5]) linear_extrude(0.37) square(BASE_FOOT, center = true);
}

part("mound") material("grass") turned(MOUND, sides = 32);

// The iron railing, which photographs up to 2019 show. Its size comes from one of them: the camera's place was worked out
// from the farm buildings behind.
RAILING = 2.8;      // from the cross to the bars
RAIL = 0.35;        // height of its top
POSTS = 8;
GAPS = 16;          // between one post and the next
FIRST_POST = 11.5;  // degrees from x

part("railing") material("iron") {
  bars = POSTS * GAPS;
  for (i = [0 : bars - 1]) {
    post = i % GAPS == 0;
    wide = post ? 0.04 : 0.016;
    rotate(FIRST_POST + i * 360 / bars) {
      translate([RAILING - wide / 2, -wide / 2, -1.35]) cube([wide, wide, RAIL + 1.35 + (post ? 0.05 : 0)]);
      if (post) translate([RAILING, 0, RAIL + 0.08]) sphere(r = 0.035, $fn = 8);
    }
  }
  for (z = [-1.0, RAIL - 0.012]) translate([0, 0, z]) difference() {
    cylinder(r = RAILING + 0.02, h = 0.012, $fn = 64);
    translate([0, 0, -1]) cylinder(r = RAILING - 0.025, h = 2, $fn = 64);
  }
}

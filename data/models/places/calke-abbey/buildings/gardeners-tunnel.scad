use <openheritage-1.scad>

// The mouth of the tunnel between the walled gardens and the park, and the ha-ha that goes on from it: a sunk wall that
// keeps the deer out of the gardens without spoiling the view. The line of the wall and its
// heights are from the laser survey, and the arch is drawn from a photograph. Zero is the path in the middle of the
// arch, and minus y is the way out.
WALL = [                      // each point along the wall, and its top
  [-11.8, 0.6, 2.75], [-7, 0.4, 2.5], [-2.8, 0, 2.4], [1.5, 0, 2.25], [4, 0.1, 1.6], [7, 0.4, 1], [10.4, 0.8, 0.5],
];
HA_HA = [                     // the same, further along
  [16.5, 0.9, -0.3], [22.5, 1, -1.05], [30.5, 1.1, -1.8], [38.5, 1.2, -2.5], [46, 1.3, -3.1], [56.5, 1.3, -3.74], [69.9, 1.3, -4.16],
  [83.3, 1.2, -4.25], [125.1, 0, -4.03], [129.9, 1.1, -3.89], [131.7, 2.3, -3.37], [133.5, 3.5, -3.08], [137.2, 6.7, -2.63], [139.3, 8.9, -2.41],
  [141.4, 11.1, -1.87], [143, 13.8, -1.47], [144.6, 16.4, -1.29], [146.2, 19, -0.89], [148.7, 24.2, -0.09], [151.1, 29.3, 0.25], [152.2, 32.3, 0.71],
  [153.2, 35.3, 1.3], [154.2, 38.2, 1.56], [154.8, 41.3, 1.84], [155.5, 44.4, 2.24], [156.1, 47.4, 2.48], [157.2, 53.5, 2.66], [158.2, 59.7, 3.04],
  [159.4, 66.9, 3.32], [160.6, 74.1, 3.78], [162.6, 84.7, 3.9], [164.6, 95.3, 4.37], [166.5, 105.8, 5.07], [167.6, 120.4, 5.73], [168.7, 135.1, 6.16],
  [169.8, 149.7, 6.57], [172.1, 174.5, 6.93], [173, 184.1, 7.1], [174.3, 199.3, 7.31], [175.6, 214.4, 7.58], [173.9, 219, 7.97], [172.2, 223.6, 8.4],
  [170.5, 228.2, 8.76], [175.7, 248.7, 9.11], [176.4, 251.5, 9.06],
];
HA_HA_HIGH = 1.7;
THICK = 0.5;
ARCH = [2.3, 2.1];           // width and height
STONE = "warm-rubble";

module post(p, high) translate([p[0], p[1] + THICK / 2, -0.8]) cylinder(d = THICK, h = high + 0.8, $fn = 6);
difference() {
  material(STONE) for (i = [0 : len(WALL) - 2]) hull() for (p = [WALL[i], WALL[i + 1]]) post(p, p[2]);
  material("old-brick") translate([0, -1, -1]) slab(3) arch("round", ARCH[0], ARCH[1] + 1);
}
material("ashlar") for (i = [0 : 1]) hull() for (p = [WALL[i], WALL[i + 1]]) translate([p[0], p[1] + THICK / 2, p[2]]) cylinder(d = THICK + 0.12, h = 0.1, $fn = 6);
material("old-brick") {
  difference() {
    slab(0.3, 0.02) difference() {
      arch("round", ARCH[0] + 0.3, ARCH[1] + 0.15);
      translate([0, -0.1]) arch("round", ARCH[0], ARCH[1] + 0.1);
    }
  }
  for (side = [-1, 1], i = [0 : 3]) translate([side * (ARCH[0] / 2 + 0.2), -0.025, 0.28 * i - 0.3]) box([-0.2 - 0.06 * (i % 2), 0, 0], [0.2 + 0.06 * (i % 2), 0.2, 0.28]);
}
// The dark way in, under turf
material(STONE) difference() {
  translate([0, THICK - 0.02, -0.6]) slab(1.5) arch("flat", ARCH[0] + 0.5, ARCH[1] + 0.8);
  translate([0, THICK - 0.2, -0.7]) slab(1.9) arch("round", ARCH[0], ARCH[1] + 0.7);
}
material("shadow") translate([0, THICK + 0.6, -0.5]) slab(0.1) arch("flat", ARCH[0] + 0.2, ARCH[1] + 0.65);
material("carved-stone") box([-ARCH[0] / 2 - 0.2, -0.6, -0.6], [ARCH[0] / 2 + 0.2, THICK + 0.6, 0.16]);
// The wooden gate, folded back against the wall on the right, and the end of the paling fence on top
material("silvered-timber") {
  translate([ARCH[0] / 2 - 0.08, 0.05, 0]) rotate(84) for (i = [0 : 7]) box([0.13 * i, 0, 0.12], [0.13 * i + 0.09, 0.03, 1.5]);
  for (i = [0 : 34]) box([-16.5 + 0.16 * i, 1.6, 2.3], [-16.41 + 0.16 * i, 1.63, 3.95 + 0.05 * (i % 2)]);
  for (z = [3.1, 3.75]) box([-16.5, 1.63, z], [-11, 1.68, z + 0.08]);
}
// Ivy on the wall to the right
material("hedge") for (i = [0 : 45]) let (r = rands(0, 1, 4, i + 31), x = 2.2 + 4 * r[0]) translate([x, 0, 2.3 - 0.27 * (x - 1) - 0.8 * r[1] * r[1]]) scale([0.4, 0.14, 0.24]) sphere(r = 1, $fn = 6);
material("rough-turf") for (side = [-1, 1]) hull() {
  translate([0, THICK, 2]) cube([0.01, 3, 0.25]);
  translate([side < 0 ? -2.8 : 4, THICK, side < 0 ? 2 : 1.2]) cube([0.01, 3, 0.25]);
}
AFTER = concat([WALL[len(WALL) - 1]], HA_HA);
material(STONE) for (i = [0 : len(AFTER) - 2]) hull() for (p = [AFTER[i], AFTER[i + 1]]) translate([p[0], p[1] + THICK / 2, p[2] - HA_HA_HIGH]) cylinder(d = THICK, h = HA_HA_HIGH, $fn = 4);

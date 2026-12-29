use <openheritage-1.scad>
// Robert Stephenson's tubular railway bridge of 1849. x is along the bridge towards the east bank and y to the north side, in
// metres from the middle of the bridge. Heights are metres above sea level, and the last line takes 10 from them. The towers
// and the tops of the tubes are measured from the laser survey of 2021. The depth of the tubes is from what is written about
// them.

LIME = "granite-courses";
TUBE = "cladding";
TRACKS = [-3.3, 3.3];  // the middle of each tube
RAIL = 10.4;

// The top of a tube is a little higher in the middle
function top(x) = 17.25 - 0.6 * (x / 61) ^ 2;

module tube(y) {
  n = 12;
  material(TUBE) translate([0, y + 2.35, 0]) rotate([90, 0, 0]) linear_extrude(4.7)
    polygon(concat([[-61.2, 9.6], [61.2, 9.6]], [for (i = [0 : n]) let (x = 61.2 - i * 122.4 / n) [x, top(x)]]));
  // Upright ribs hold the plates together
  material(TUBE) for (x = [-60 : 2 : 60]) box([x - 0.06, y - 2.45, 9.65], [x + 0.06, y + 2.45, top(x) - 0.1]);
}

module corner_turret(at, r, foot, top, cone) translate([at[0], at[1], 0]) {
  material(LIME) {
    translate([0, 0, foot]) cylinder(r = r, h = top - foot - 1, $fn = 20);
    translate([0, 0, top - 1.4]) cylinder(r1 = r, r2 = r + 0.25, h = 0.4, $fn = 20);
    translate([0, 0, top - 1]) cylinder(r = r + 0.25, h = 1, $fn = 20);
    if (cone) translate([0, 0, top]) cylinder(r1 = r + 0.25, r2 = 0.05, h = 1.2, $fn = 20);
  }
}

// The tower at one end, with its outside towards x
module tower() {
  half = [4.4, 8.3];
  over = [5, 8.9];
  edge = [[-over[0], -over[1]], [over[0], -over[1]], [over[0], over[1]], [-over[0], over[1]]];
  difference() {
    material(LIME) {
      box([-half[0], -half[1], -4], [half[0], half[1], 28]);
      box([-half[0] - 0.35, -half[1] - 0.35, -4], [half[0] + 0.35, half[1] + 0.35, 9]);
      for (y = [-7.5 : 1.25 : 7.5], s = [-1, 1]) box([s * 4.7 - 0.35, y - 0.25, 26.4], [s * 4.7 + 0.35, y + 0.25, 27.9]);
      for (x = [-3.75 : 1.25 : 3.75], s = [-1, 1]) box([x - 0.25, s * 8.6 - 0.35, 26.4], [x + 0.25, s * 8.6 + 0.35, 27.9]);
      battlements(edge, 0.7, 27.8, 29.5, 30.6, 1.3, 0.75, closed = true, cap = 0.2);
    }
    for (y = TRACKS) translate([half[0], y, RAIL - 0.3]) rotate(90) material(LIME) slab(12, 2) arch("round", 4.4, 6.6);
    for (y = [-6.6, 0, 6.6], z = [19.5]) translate([half[0], y, z]) rotate(90) material("shadow") slab(0.3, 0.3) translate([-0.12, 0]) square([0.24, 3]);
    for (x = [-2, 2], s = [0, 180], z = [14, 20]) rotate(s) translate([x, -half[1], z]) material("shadow") slab(0.3, 0.3) translate([-0.12, 0]) square([0.24, 3]);
  }
  material("lead") box([-4.6, -8.5, 27.7], [4.6, 8.5, 28.05]);
  // Two low roofs over the tracks, side by side inside the battlements
  material("lead") for (y = [-4.1, 4.1]) translate([-4.4, y, 28]) rotate([90, 0, 90]) linear_extrude(8.8) polygon([[-4, 0], [4, 0], [0, 1.7]]);
  for (s = [-1, 1]) {
    corner_turret([half[0] + 1.3, s * (half[1] + 1.1)], 1.75, 0, 23.8, false);
    corner_turret([-half[0] - 0.3, s * (half[1] + 0.3)], 0.95, 13, 25, true);
  }
}

module bridge() {
  for (y = TRACKS) {
    tube(y);
    // Iron piers that were put under the tubes in 1899
    for (x = [-47, 47]) material("iron") {
      translate([x, y, -5]) cylinder(r = 1.35, h = 14.3, $fn = 20);
      translate([x, y, 9]) cylinder(r = 1.7, h = 0.6, $fn = 20);
    }
  }
  translate([65.6, 0, 0]) tower();
  translate([-65.6, 0, 0]) rotate(180) tower();
}

translate([0, 0, -10]) bridge();

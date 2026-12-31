// The gun batteries west of the castle. Zero is grid 151400 29855 at 50 m above the sea, the floor of the larger one.
// The lines and heights of the walls are from the Environment Agency laser survey; the rest from photographs.
use <openheritage-1.scad>

function at(x, y) = [x - 151400, y - 29855];
FLOOR = 0.08;
SILL = 0.45;              // foot of the gaps above the floor
TOP = 1.3;                // top of the merlons, 51.3 in the survey
THICK = 0.75;
GAP = 0.8;
CORNER = at(151392.3, 29861.2);
// each wall: from, to and how many guns; the floor is on the left of the way along
WALLS = [[at(151412, 29868.2), CORNER, 6], [CORNER, at(151392, 29848.2), 4]];
POLE = 8.5;

module cannon() {       // its muzzle points to -y, and it stands on 0
  material("silvered-timber") {
    for (x = [-0.34, 0.24]) translate([x, -0.55, 0.14]) {
      cube([0.1, 1.25, 0.2]);
      translate([0, 0, 0.19]) cube([0.1, 0.8, 0.14]);
      translate([0, 0, 0.32]) cube([0.1, 0.45, 0.12]);
    }
    for (y = [-0.42, 0.48]) translate([-0.36, y - 0.07, 0.12]) cube([0.72, 0.14, 0.12]);
    for (x = [-0.45, 0.36], y = [-0.42, 0.48]) translate([x, y, 0.17]) rotate([0, 90, 0]) cylinder(r = 0.17, h = 0.09, $fn = 12);
  }
  material("black-iron") translate([0, 0.72, 0.6]) rotate([90, 0, 0])
    turned([[0, -0.14], [0.08, -0.08], [0.05, -0.03], [0.19, 0], [0.19, 0.3], [0.16, 0.36], [0.135, 1.0], [0.11, 1.55], [0.14, 1.66], [0.13, 1.72], [0, 1.72]], sides = 12);
}

module battery_wall(a, b, guns) {
  d = b - a; l = norm(d); pitch = l / guns;
  translate(a) rotate(atan2(d[1], d[0])) {      // x along the wall, +y into the battery
    material("granite-rubble") translate([-0.01 * guns, -THICK, -3]) cube([l + 0.02 * guns, THICK, 3 + SILL]);
    // merlons of big squared stones, half ones at the ends
    for (i = [0:guns]) let (x0 = max(0, i * pitch - (pitch - GAP) / 2), x1 = min(l, i * pitch + (pitch - GAP) / 2)) {
      material("granite-courses") translate([x0, -THICK + 0.02, SILL - 0.05]) cube([x1 - x0, THICK - 0.04, TOP - SILL - 0.09]);
      material("pale-granite") translate([x0 - 0.04, -THICK - 0.02, TOP - 0.16]) cube([x1 - x0 + 0.08, THICK + 0.04, 0.16]);
    }
    for (i = [0:guns-1]) translate([(i + 0.5) * pitch, 0.45, FLOOR]) {
      cannon();
      material("paving") translate([-0.6, -0.45, -0.1]) cube([1.2, 1.6, 0.13]);
    }
  }
}

part("north-west") {
  for (w = WALLS) battery_wall(w[0], w[1], w[2]);
  // the corner stone, and the cobbled floor
  material("granite-courses") translate([CORNER[0] - 0.3, CORNER[1] - 0.2, -3]) cube([1, 0.9, 3 + TOP]);
  material("pebbles") translate([0, 0, -2]) linear_extrude(2 + FLOOR)
    polygon([at(151412, 29867.8), at(151392.6, 29860.8), at(151392.3, 29848.5), at(151397, 29849.5), at(151401, 29855), at(151410, 29862)]);
  // the white flagpole in the corner, flying the black flag with a white cross of Cornwall
  translate([CORNER[0] + 0.55, CORNER[1] - 0.25, 0]) {
    material("white-paint") cylinder(r1 = 0.11, r2 = 0.06, h = POLE, $fn = 10);
    material("black-iron") translate([0.06, -0.03, POLE - 1.35]) cube([2, 0.06, 1.2]);
    material("white-paint") {
      translate([0.9, -0.045, POLE - 1.34]) cube([0.24, 0.09, 1.18]);
      translate([0.07, -0.05, POLE - 0.87]) cube([1.98, 0.1, 0.24]);
    }
  }
}

// The cobbled battery just north-west of the castle (commons-44444931, commons-102975556), on higher ground.
UPPER = 3.4;              // its floor above the zero: 53.4 m
part("upper") translate([0, 0, UPPER]) {
  battery_wall(at(151422.8, 29861), at(151411.6, 29860.2), 5);
  battery_wall(at(151411.6, 29860.2), at(151411.6, 29854.6), 2);
  material("granite-courses") translate([at(151411.6, 29860.2)[0] - 0.4, at(151411.6, 29860.2)[1] - 0.2, -5]) cube([0.9, 0.8, 5 + TOP]);
  material("pebbles") translate([0, 0, -4]) linear_extrude(4 + FLOOR)
    polygon([at(151411.8, 29860), at(151422.6, 29860.8), at(151421, 29858.6), at(151416, 29857), at(151411.8, 29854.6)]);
}

// The battery further south, with three guns to the south, four to the west and a plain wall to the north (commons-113968275)
SW = at(151395.4, 29820.5);
part("west") translate([0, 0, 2.6]) {
  battery_wall(at(151392.6, 29831.2), SW, 4);
  battery_wall(SW, at(151402.9, 29822.5), 3);
  material("granite-courses") {
    translate([SW[0] - 0.75, SW[1] - 0.65, -3]) cube([0.95, 0.95, 3 + TOP]);
    hull() for (p = [at(151392.4, 29831.4), at(151396.7, 29831.7)]) translate([p[0], p[1], -3]) cylinder(r = 0.38, h = 3 + TOP - 0.1, $fn = 8);
  }
  material("bare-earth") translate([0, 0, -2]) linear_extrude(2 + FLOOR) polygon([at(151392.8, 29831), SW, at(151402.7, 29822.8), at(151401, 29826), at(151398.5, 29828.5), at(151396.6, 29831.4)]);
}
// the old stone pillar on its base, on the rocks above that battery (commons-113968328, commons-172541259)
part("pillar") translate([5.4, -22.4, 5]) {
  material("granite") hull() { translate([-0.95, -0.8, -0.7]) cube([1.9, 1.6, 0.9]); translate([-0.8, -0.65, 0.2]) cube([1.6, 1.35, 0.2]); }
  material("worn-grey-stone") rotate([1.5, 2, 18]) hull() { translate([-0.19, -0.17, 0.3]) cube([0.38, 0.34, 0.1]); translate([-0.15, -0.14, 1.95]) cube([0.31, 0.28, 0.08]); }
}

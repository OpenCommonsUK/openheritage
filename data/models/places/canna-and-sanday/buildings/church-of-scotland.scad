use <openheritage-1.scad>

// The Church of Scotland on Canna: one small room of rough stone, whose walls lean in, with a round tower in front of its
// west end, like the old towers of Ireland. Zero is near the middle of the room, and x runs along it towards the east.
// Sizes are from the laser survey, and openings from photographs.

WALLS = "brown-rubble";
ROOF = "weathered-slate";
WEST = -5.1;
EAST = 5.25;
SOUTH = -2.6;
NORTH = 3.05;
MID = (SOUTH + NORTH) / 2;
EAVES = 3.05;
RIDGE = 5.8;
LEAN = 0.38;     // how much further out the walls are at the ground
TOWER = [-5.45, MID];
CONE = 8.6;      // where the tower's stone cap begins
TOP = 9.75;

module lancet(wide = 0.45, high = 1.25) opening("pointed", wide, high, depth = 0.22, fill = "leaded-panes", sides = WALLS, rise = wide * 0.7);
module room() hull() {
  box([WEST - LEAN, SOUTH - LEAN, -0.8], [EAST + LEAN, NORTH + LEAN, 0]);
  box([WEST, SOUTH, EAVES - 0.02], [EAST, NORTH, EAVES]);
  box([WEST, MID - 0.02, RIDGE - 0.02], [EAST, MID + 0.02, RIDGE]);
}

openings() {
  union() {
    material(WALLS) {
      room();
      translate([TOWER[0], TOWER[1], -0.8]) cylinder(r1 = 1.32, r2 = 1.28, h = 1.1, $fn = 32);
      translate([TOWER[0], TOWER[1], 0]) cylinder(r1 = 1.22, r2 = 0.86, h = CONE, $fn = 32);
      translate([TOWER[0], TOWER[1], CONE - 0.01]) cylinder(r1 = 0.88, r2 = 0.05, h = TOP - CONE, $fn = 32);
    }
    material(ROOF) stand([WEST + 0.12, 0], [WEST + 0.12, -1]) slab(EAST - WEST - 0.24) for (s = [-1, 1])
      polygon([[-MID, RIDGE - 0.02], [-MID, RIDGE + 0.14], [-MID + s * 3.05, EAVES - 0.06], [-MID + s * 3.0, EAVES - 0.16]]);
  }
  for (x = [-1.1, 1.6, 4.0]) stand([WEST, SOUTH - 0.2], [EAST, SOUTH - 0.2]) translate([x - WEST, 0, 1.15]) lancet(0.4);
  for (x = [-3.2, 0.3, 3.7]) stand([EAST, NORTH + 0.2], [WEST, NORTH + 0.2]) translate([EAST - x, 0, 1.15]) lancet(0.4);
  for (y = [-1.72, 1.72]) stand([WEST - 0.2, NORTH], [WEST - 0.2, SOUTH]) translate([NORTH - MID + y, 0, 1.15]) lancet(0.48, 1.3);
  for (y = [-1.0, 0.6]) stand([EAST + 0.2, SOUTH], [EAST + 0.2, NORTH]) translate([MID - SOUTH + y, 0, 1.15]) lancet(0.48, 1.6);
  stand([WEST, SOUTH - 0.15], [EAST, SOUTH - 0.15]) translate([1.05, 0, 0]) opening("flat", 0.95, 2.0, depth = 0.3, fill = "timber", sides = WALLS);
  // The tower: four openings with slates under the cap, and two narrow windows one above the other
  for (turn = [0 : 90 : 270]) translate([TOWER[0], TOWER[1], 7.55]) rotate(turn) translate([0, -0.85, 0])
    opening("pointed", 0.36, 0.8, depth = 0.3, fill = "louvres", sides = WALLS, rise = 0.28);
  for (at = [[2.7, -1.12], [5.3, -0.98]]) translate([TOWER[0], TOWER[1], at[0]]) rotate(-90) translate([0, at[1], 0])
    opening("flat", 0.2, 1.05, depth = 0.12, fill = "leaded-panes", sides = WALLS);
}

// The stone cross among the graves east of the church
module ring(r, wide) difference() { circle(r, $fn = 20); circle(r - wide, $fn = 20); }
material("carved-grey-stone") translate([10.6, -0.4, 0]) {
  box([-0.45, -0.55, -0.5], [0.45, 0.55, 0.3]);
  rotate([90, 0, 90]) translate([0, 0, -0.11]) linear_extrude(0.22) {
    polygon([[-0.24, 0.2], [0.24, 0.2], [0.19, 2.75], [-0.19, 2.75]]);
    translate([-0.55, 2.0]) square([1.1, 0.34]);
    translate([0, 2.17]) ring(0.43, 0.13);
  }
}
material("carved-grey-stone") translate([12.4, 1.6, 0]) box([-0.95, -0.45, -0.4], [0.95, 0.45, 0.35]);

// The iron gate in the wall west of the tower, made with a cross, birds and fish
module gate() {
  for (x = [-0.68, 0.62]) box([x, -0.03, -0.2], [x + 0.06, 0.03, 2.35]);
  for (z = [0.15, 2.08, 2.29]) box([-0.68, -0.03, z], [0.68, 0.03, z + 0.06]);
}
translate([-14.6, -1.2, -1.15]) rotate(90) {
  material("black-iron") {
    gate();
    slab(0.015, 0.015) intersection() {
      translate([-0.62, 0.2]) square([1.24, 1.9]);
      difference() {
        for (i = [-14 : 16], s = [-1, 1]) if (true) translate([s * 0.62, 0.2 + i * 0.13]) rotate(s * 45) square([2, 0.025], center = true);
        translate([0, 1.15]) scale([0.5, 0.92]) circle(1, $fn = 32);
      }
    }
    slab(0.015, 0.015) difference() { translate([0, 1.15]) scale([0.52, 0.94]) circle(1, $fn = 32); translate([0, 1.15]) scale([0.49, 0.91]) circle(1, $fn = 32); }
    slab(0.012, 0.012) {
      for (x = [-0.13, 0.11]) translate([x, 0.35]) square([0.02, 1.65]);
      for (y = [1.4, 1.62]) translate([-0.46, y]) square([0.92, 0.02]);
      translate([0, 1.52]) for (a = [0 : 45 : 315]) rotate(a) translate([0.2, 0]) ring(0.12, 0.018);
      translate([0, 1.52]) ring(0.42, 0.02);
      for (y = [0.4 : 0.14 : 1.3]) translate([0, y]) ring(0.07, 0.015);
      for (s = [-1, 1]) intersection() { translate([s * 0.75, 0.75]) circle(0.6, $fn = 24); translate([s * 0.02, 0.75]) circle(0.6, $fn = 24); }
    }
  }
  material("bare-rock") for (x = [-1.02, 0.7]) { box([x, -0.2, -0.5], [x + 0.32, 0.2, 1.75]); translate([x + 0.16, 0, 1.7]) scale([1, 1.2, 0.8]) sphere(0.19, $fn = 10); }
}

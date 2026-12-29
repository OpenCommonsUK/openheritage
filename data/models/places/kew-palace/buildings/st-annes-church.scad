// St Anne's Church. Lengths are in metres, and zero is 5.7 m above sea level. x runs along the church towards the altar.
// Every size and height is from the points of the laser surveys of 2018 and 2021.

use <openheritage-1.scad>

SEA = 5.7;
SIDES = [-9.8, 7.1];              // outside of the long walls
ENDS = [-16.2, 19.3];             // the west front, and the east end of the aisles
MIDDLE = -1.35;
GUTTER = 11.2 - SEA;  PARAPET = 12.4 - SEA;
RIDGES = 15.75 - SEA;  VALLEY = 14.7 - SEA;
FRONT_END = -11.8;  FRONT_HALF = 4.35;  FRONT_EAVES = 15 - SEA;  FRONT_RIDGE = 17.3 - SEA;  // the raised west front
PORTICO = -19.6;  PORTICO_ROOF = 10.3 - SEA;  PORTICO_TOP = 11.2 - SEA;  PORTICO_HALF = 4.1;
TURRET = [-14, MIDDLE];
DOME = [15.3, -1.9];  DOME_RADIUS = 4.1;  DRUM = 17.6 - SEA;  DOME_TOP = 19.25 - SEA;

// The nave: the roof climbs in a curve to two ridges, with a gutter between them
module nave_roof() polygon([[-8.1, GUTTER - 0.4], [-8.1, GUTTER], [-5, 12.35 - SEA], [-3, 13.7 - SEA], [-1.25, RIDGES], [0, VALLEY], [1.25, RIDGES], [3, 13.7 - SEA],
  [5, 12.35 - SEA], [8.1, GUTTER], [8.1, GUTTER - 0.4]]);
material("brick") difference() {
  box([ENDS[0], SIDES[0], -0.6], [ENDS[1], SIDES[1], PARAPET]);
  box([ENDS[0] + 0.4, SIDES[0] + 0.4, GUTTER - 0.2], [ENDS[1] - 0.4, SIDES[1] - 0.4, PARAPET + 1]);
}
material("slate") translate([ENDS[0] + 0.3, MIDDLE, 0]) rotate([90, 0, 90]) linear_extrude(ENDS[1] - ENDS[0] - 0.6) nave_roof();

// The west front, its portico and the bell turret
translate([ENDS[0] - 0.05, MIDDLE, 0]) {
  house([0, -FRONT_HALF], [FRONT_END - ENDS[0], FRONT_HALF], FRONT_EAVES, FRONT_RIDGE, walls = "brick", roof = "slate", overhang = 0.3);
}
module columns() for (i = [-1.5 : 1 : 1.5]) translate([PORTICO + 0.5, MIDDLE + i * 2.4, -0.4]) children();
material("render") {
  box([PORTICO, MIDDLE - PORTICO_HALF, PORTICO_ROOF - 0.9], [ENDS[0] + 0.1, MIDDLE + PORTICO_HALF, PORTICO_ROOF]);
  difference() {
    box([PORTICO, MIDDLE - PORTICO_HALF, PORTICO_ROOF - 0.1], [ENDS[0] + 0.1, MIDDLE + PORTICO_HALF, PORTICO_TOP]);
    box([PORTICO + 0.25, MIDDLE - PORTICO_HALF + 0.25, PORTICO_ROOF], [ENDS[0] + 0.2, MIDDLE + PORTICO_HALF - 0.25, PORTICO_TOP + 1]);
  }
  columns() cylinder(d1 = 0.6, d2 = 0.5, h = PORTICO_ROOF - 0.4, $fn = 14);
}
material("white-paint") translate([TURRET[0], TURRET[1], 0]) {
  box([-1.7, -1.7, FRONT_EAVES], [1.7, 1.7, 17.6 - SEA]);
  rotate(22.5) {
    translate([0, 0, 17 - SEA]) cylinder(r = 1.45, h = 5.1, $fn = 8);
    for (z = [19.35, 22.25]) translate([0, 0, z - SEA - 0.2]) cylinder(r = 1.8, h = 0.25, $fn = 8);
  }
}
material("lead") translate([TURRET[0], TURRET[1], 22.25 - SEA]) dome(1.4, 1.5, sides = 16);
material("iron") translate([TURRET[0], TURRET[1], 23.6 - SEA]) cylinder(d = 0.1, h = 1.2, $fn = 6);

// The east end
material("brick") translate([DOME[0], DOME[1], GUTTER]) rotate(22.5) cylinder(r = DOME_RADIUS, h = DRUM - GUTTER, $fn = 8);
material("render") translate([DOME[0], DOME[1], DRUM - 0.35]) rotate(22.5) cylinder(r = DOME_RADIUS + 0.3, h = 0.35, $fn = 8);
material("lead") translate([DOME[0], DOME[1], DRUM]) dome(DOME_RADIUS, DOME_TOP - DRUM, sides = 24);
material("brick") {
  box([ENDS[1] - 0.2, -5.6, -0.6], [22.6, 1.4, 13.6 - SEA]);
  box([22.4, -5, -0.6], [26.9, 0.4, 11.1 - SEA]);
}
material("lead") box([ENDS[1], -5.8, 13.5 - SEA], [22.8, 1.6, 13.8 - SEA]);

// The hall on the north side, and the south porch
house([7.4, SIDES[1] - 0.1], [19.1, 19.2], 10 - SEA, 11.75 - SEA, walls = "brick", roof = "slate", along = "y");
material("brick") box([8.6, -13, -0.6], [11.8, SIDES[0] + 0.1, 9.8 - SEA]);

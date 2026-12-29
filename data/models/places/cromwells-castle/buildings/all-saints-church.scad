use <openheritage-1.scad>

// All Saints' Church, Bryher: one low room of granite rubble under a slate roof, with a short square tower at its south-west
// corner. Zero is the middle of the room. x runs along it towards the east. Sizes are from the laser survey of 2020, and
// the openings of the south, west and east sides are from photographs. Those on the north are like the ones on the south.

WALLS = "granite-rubble";
ROOF = "slate";
EAVES = 4.45;
RIDGE = 7.05;
HALF = 4.75;
LONG = 7.2;
SANCTUARY = 9.4;  // where the narrower east end stops
NARROW = 2.6;
TOWER = [[-12.05, -8.0], [-6.45, -2.3]];
BELFRY = 7.0;
TOP = 9.4;
middle = (TOWER[0] + TOWER[1]) / 2;

module side(y, way) for (x = [-5.3, 2.2])
  stand([way * -LONG, y], [way * LONG, y]) translate([LONG + way * x, 0, 1.5])
    opening("round", 0.85, 2.3, rise = 0.42, fill = "leaded-window", sides = WALLS, ring = "bare-rock", ring_width = 0.16, proud = 0.02);
module cross() {
  box([-0.13, -0.13, -0.1], [0.13, 0.13, 0.25]);
  box([-0.08, -0.08, 0.2], [0.08, 0.08, 0.95]);
  box([-0.08, -0.32, 0.5], [0.08, 0.32, 0.68]);
}
module louvre() {  // short, with bold slates that stick out
  opening("flat", 0.6, 1.3, depth = 0.35, fill = "shadow", sides = WALLS);
}
module slats() for (z = [0.18 : 0.27 : 1.2]) translate([0, 0, z]) rotate([28, 0, 0]) translate([-0.29, -0.16, 0]) cube([0.58, 0.34, 0.05]);

openings() {
  union() {
    house([-LONG, -HALF], [LONG, HALF], EAVES, RIDGE, WALLS, ROOF);
    house([LONG - 1, -NARROW], [SANCTUARY, NARROW], 5.35, RIDGE - 0.03, WALLS, ROOF);
    lean_to([-9.6, -1.2], [-LONG + 0.1, HALF], 2.2, 3.4, WALLS, ROOF, up = "x");
    material(WALLS) box([TOWER[0][0], TOWER[0][1], -0.8], [TOWER[1][0], TOWER[1][1], BELFRY]);
    material("bare-rock") box([TOWER[0][0] - 0.06, TOWER[0][1] - 0.06, BELFRY - 1.0], [TOWER[1][0] + 0.06, TOWER[1][1] + 0.06, BELFRY - 0.78]);
    material(ROOF) translate([middle[0], middle[1], BELFRY]) rotate(45) cylinder(r1 = 4.2, r2 = 0.05, h = TOP - BELFRY, $fn = 4);
  }
  side(-HALF, 1);
  side(HALF, -1);
  for (y = [-0.65, 0.65]) stand([SANCTUARY, -NARROW], [SANCTUARY, NARROW]) translate([NARROW + y, 0, 1.8])
    opening("pointed", 0.68, 2.6, rise = 0.6, fill = "leaded-window", ring = "bare-rock", ring_width = 0.14, proud = 0.02);
  for (turn = [0 : 90 : 270]) translate([middle[0], middle[1], 0]) rotate(turn)
    stand([-2.8, turn % 180 == 0 ? -2.85 : -2.8], [2.8, turn % 180 == 0 ? -2.85 : -2.8]) translate([2.8, 0, BELFRY - 1.65]) louvre();
  stand(TOWER[0], [TOWER[1][0], TOWER[0][1]]) translate([3.4, 0, 0.3]) opening("flat", 0.62, 2.1, depth = 0.2, fill = "sash-window", sides = WALLS, ring = "white-paint", ring_width = 0.08, proud = 0.01);
  for (x = [1.2, 1.9, 2.6]) stand([-9.6, HALF], [-9.6, -1.2]) translate([x, 0, 1.45]) opening("flat", 0.4, 0.55, depth = 0.2, fill = "shadow", sides = WALLS);
}
material(ROOF) for (turn = [0 : 90 : 270]) translate([middle[0], middle[1], 0]) rotate(turn)
  stand([-2.8, turn % 180 == 0 ? -2.85 : -2.8], [2.8, turn % 180 == 0 ? -2.85 : -2.8]) translate([2.8, 0, BELFRY - 1.65]) slats();
material("bare-rock") {
  translate([middle[0], middle[1], TOP - 0.1]) cross();
  translate([SANCTUARY - 0.15, 0, RIDGE]) cross();
}

// The gravestones east of the church. Where each one stands is made up.
module gravestone(size) translate([0, 0.06, -0.3]) rotate([90, 0, 0]) linear_extrude(0.12) {
  translate([-size[0] / 2, 0]) square([size[0], size[1] - size[0] * 0.3 + 0.3]);
  translate([0, size[1] - size[0] * 0.3 + 0.3]) scale([1, 0.6]) circle(size[0] / 2, $fn = 14);
}
material("bare-rock") for (row = [0 : 6], i = [0 : 5]) {
  r = rands(0, 1, 5, 500 + row * 17 + i);
  if (r[0] > 0.3) translate([13 + row * 2.9 + r[2], -9 + i * 2.1 + r[1] * 0.9, 0]) rotate([r[2] * 8 - 4, 0, 90 + r[3] * 14 - 7]) gravestone([0.55 + r[4] * 0.35, 0.6 + r[1] * 0.7]);
}

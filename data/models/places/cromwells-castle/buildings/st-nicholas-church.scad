use <openheritage-1.scad>

// St Nicholas' Church, Tresco: a cross of granite with steep slate roofs, and a tower in the corner on the south-east.
// Zero is where the two ridges cross. x runs along the nave towards the east. Sizes are from the laser survey of 2020.
// The windows on the west and south are from a photograph. Those on the north and east are like them, as the official list says.

WALLS = "granite-rubble";
ROOF = "slate";
EAVES = 4.4;
RIDGE = 9.2;
HALF = 3.65;     // half the width of each arm
WEST = -13.5;
EAST = 10.95;
SOUTH = -9.1;
NORTH = 5.95;
TOWER = [[3.0, -7.85], [8.15, -2.55]];
PARAPET = 12.2;
COPING = 0.3;    // how far the gables stand above the slates

module gable(from, to) {  // a wall end that stands up above the roof, with a stone coping
  long = norm(to - from);
  stand(from, to) slab(0.45, 0.05) polygon([[-0.15, 0], [long + 0.15, 0], [long + 0.15, EAVES + 0.1], [long / 2, RIDGE + COPING + 0.15],
    [-0.15, EAVES + 0.1]]);
}
module lancet(tall = 1.95) opening("pointed", 0.45, tall, depth = 0.2, rise = 0.45, fill = "leaded-window", sides = "bare-rock", ring = "bare-rock",
  ring_width = 0.12, proud = 0.01, sill = "bare-rock");
module rose() {  // eight round lights about a small quatrefoil
  material("shadow") slab(0.02, 0.06) circle(1.0, $fn = 32);
  material("bare-rock") {
    slab(0.02, 0.12) difference() {
      circle(1.25, $fn = 40);
      for (a = [0 : 45 : 315]) rotate(a + 22.5) translate([0.72, 0]) circle(0.23, $fn = 14);
      for (a = [0 : 90 : 270]) rotate(a) translate([0.17, 0]) circle(0.16, $fn = 12);
    }
  }
}
module cross() {
  box([-0.12, -0.12, 0], [0.12, 0.12, 0.35]);
  box([-0.07, -0.08, 0.3], [0.07, 0.08, 1.25]);
  box([-0.07, -0.32, 0.8], [0.07, 0.32, 0.95]);
}
middle = (TOWER[0] + TOWER[1]) / 2;

openings() {
  union() {
    house([WEST, -HALF], [EAST, HALF], EAVES, RIDGE, WALLS, ROOF);
    house([-HALF, SOUTH], [HALF, NORTH], EAVES, RIDGE, WALLS, ROOF, along = "y");
    house([-12.0, HALF - 0.3], [-8.0, 5.65], 2.0, 4.3, WALLS, ROOF, along = "y");
    material(WALLS) {
      gable([WEST, HALF], [WEST, -HALF]);
      gable([EAST, -HALF], [EAST, HALF]);
      gable([-HALF, SOUTH], [HALF, SOUTH]);
      gable([HALF, NORTH], [-HALF, NORTH]);
      box([TOWER[0][0], TOWER[0][1], -0.5], [TOWER[1][0], TOWER[1][1], PARAPET]);
    }
  }
  for (x = [-9.95, -7.7, -5.5]) {
    stand([WEST, -HALF], [EAST, -HALF]) translate([x - WEST, 0, 1.9]) lancet();
    if (x > -8) stand([EAST, HALF], [WEST, HALF]) translate([EAST - x, 0, 1.9]) lancet();
  }
  for (y = [-4.9, -7.3]) stand([-HALF, 0], [-HALF, SOUTH]) translate([-y, 0, 1.9]) lancet();
  for (x = [-0.6, 0.6]) {
    stand([-HALF, SOUTH - 0.05], [HALF, SOUTH - 0.05]) translate([HALF + x, 0, 2.6]) lancet(2.4);
    stand([HALF, NORTH + 0.05], [-HALF, NORTH + 0.05]) translate([HALF + x, 0, 2.6]) lancet(2.4);
  }
  for (y = [-1.1, 0, 1.1]) stand([EAST + 0.05, -HALF], [EAST + 0.05, HALF]) translate([HALF + y, 0, 2.3]) lancet(y == 0 ? 3.2 : 2.6);
  stand([-10.9, 5.65], [-11.1, 5.65]) translate([0.9, 0, 0]) opening("pointed", 1.2, 2.3, depth = 0.4, fill = "dark-timber", sides = "bare-rock", ring = "bare-rock");
  stand([TOWER[1][0], TOWER[0][1]], [TOWER[1][0], TOWER[1][1]]) translate([2.65, 0, 9.2]) opening("pointed", 0.5, 1.6, fill = "louvres", ring = "bare-rock", ring_width = 0.12);
  stand(TOWER[0], [TOWER[1][0], TOWER[0][1]]) translate([2.55, 0, 9.2]) opening("pointed", 0.5, 1.6, fill = "louvres", ring = "bare-rock", ring_width = 0.12);
}
stand([WEST - 0.05, HALF], [WEST - 0.05, -HALF]) translate([HALF, 0, 4.9]) rose();
material("bare-rock") {
  for (x = [WEST + 0.2, EAST - 0.2]) translate([x, 0, RIDGE + COPING]) cross();
  box([TOWER[0][0] - 0.15, TOWER[0][1] - 0.15, PARAPET - 0.3], [TOWER[1][0] + 0.15, TOWER[1][1] + 0.15, PARAPET - 0.02]);
  box([TOWER[0][0] - 0.06, TOWER[0][1] - 0.06, 8.2], [TOWER[1][0] + 0.06, TOWER[1][1] + 0.06, 8.4]);
  translate([middle[0] + 0.3, middle[1], PARAPET + 3.65]) dome(0.16, 0.2, 10, 3);
}
material(ROOF) translate([middle[0] + 0.3, middle[1], PARAPET - 0.01]) rotate(45) cylinder(r1 = 2.6, r2 = 0.05, h = 3.75, $fn = 4);

// The old gravestones on the side towards the photographer. Where each one stands is made up.
module gravestone(size) translate([0, 0.06, -0.3]) rotate([90, 0, 0]) linear_extrude(0.12) {
  translate([-size[0] / 2, 0]) square([size[0], size[1] - size[0] * 0.3 + 0.3]);
  translate([0, size[1] - size[0] * 0.3 + 0.3]) scale([1, 0.6]) circle(size[0] / 2, $fn = 14);
}
material("bare-rock") for (row = [0 : 3], i = [0 : 7]) {
  r = rands(0, 1, 5, row * 17 + i);
  if (r[0] > 0.25) translate([-15 + i * 1.9 + r[1] * 0.7, -7.6 - row * 2.3 - (i > 4 ? 3.5 : 0), 0]) rotate([r[2] * 8 - 4, 0, 90 + r[3] * 14 - 7]) gravestone([0.55 + r[4] * 0.25, 0.8 + r[1] * 0.6]);
}
material("bare-rock") for (row = [0 : 4], i = [0 : 5]) {  // and those to the west
  r = rands(0, 1, 5, 200 + row * 17 + i);
  if (r[0] > 0.3) translate([-18 - row * 2.6 - r[2], -7 + i * 2.2 + r[1] * 0.8, 0]) rotate([r[2] * 8 - 4, 0, 90 + r[3] * 14 - 7]) gravestone([0.55 + r[4] * 0.3, 0.8 + r[1] * 0.7]);
}

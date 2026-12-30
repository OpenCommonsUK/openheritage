use <openheritage-1.scad>

// Canna House: a square house of dark stone from the 1860s, with a low wing behind it and a billiard room beside it.
// Zero is inside the house. x points out of the front, towards the harbour, and y runs along the front to the north-east.
// Sizes are from the laser survey, and openings from photographs of the front and the east.

WALLS = "basalt-blocks";
SIDES = "basalt-rubble";
TRIM = "buff-sandstone";
ROOF = "slate";
BACK = -1.6;
FRONT = 8.9;
WEST = -11.7;
EAST = 4.25;
MID = (WEST + EAST) / 2;
EAVES = 6.55;
RIDGE = 11.05;
CORNICE = 4.0;       // the top of the porch and of the bays
BILLIARD = [[2.0, EAST], [8.9, 12.55]];

module window(wide, high, ring = 0.26) opening("flat", wide, high, depth = 0.2, fill = "sash-window", sides = TRIM, ring = TRIM, ring_width = ring, proud = 0.03, sill = TRIM);
module on_front(y, z) stand([FRONT, WEST], [FRONT, EAST]) translate([y - WEST, 0, z]) children();

// The four corners of a bay, going round it anticlockwise from the west
function bay(y) = [[FRONT, y - 2.05], [FRONT + 1.05, y - 1.25], [FRONT + 1.05, y + 1.25], [FRONT, y + 2.05]];
module bay_block(y, grow, low, high) translate([0, 0, low]) linear_extrude(high - low) offset(delta = grow) polygon(concat([[FRONT - 0.5, y - 2.05]], bay(y), [[FRONT - 0.5, y + 2.05]]));

module hipped() {  // the roof of the house, which starts behind the parapet of the front
  material(ROOF) hull() {
    box([BACK - 0.3, WEST - 0.2, EAVES - 0.25], [FRONT - 0.35, EAST + 0.2, EAVES - 0.1]);
    box([3.68, WEST + 4.6, RIDGE], [3.72, EAST - 4.4, RIDGE + 0.1]);
  }
}
module dormer() translate([6.0, MID, 0]) {
  side = [[-1.5, -1.05], [1.55, -1.05], [2.15, -0.6], [2.15, 0.6], [1.55, 1.05], [-1.5, 1.05]];
  material("white-paint") translate([0, 0, 7.6]) linear_extrude(1.75) polygon(side);
  for (i = [1, 2, 3]) material("window-glass") stand(side[i], side[i + 1]) translate([norm(side[i + 1] - side[i]) / 2, 0, 8.25])
    slab(0.02, 0.03) translate([-(norm(side[i + 1] - side[i]) - 0.22) / 2, 0]) square([norm(side[i + 1] - side[i]) - 0.22, 1.0]);
  material(ROOF) hull() {
    translate([0, 0, 9.35]) linear_extrude(0.08) offset(delta = 0.15) polygon(side);
    box([-1.6, -0.02, 10.3], [0.9, 0.02, 10.38]);
  }
}
module stack(y) translate([3.7, y, 9.6]) rotate(90) {
  chimney([2.3, 0.95], 2.75, TRIM, 5);
  material(TRIM) box([-1.25, -0.57, 2.55], [1.25, 0.57, 2.75]);
}

openings() {
  union() {
    material(SIDES) box([BACK, WEST, -0.8], [FRONT - 0.02, EAST, EAVES]);
    material(WALLS) box([FRONT - 0.4, WEST + 0.02, -0.8], [FRONT, EAST - 0.02, EAVES]);
    material(WALLS) stand([FRONT - 0.4, WEST], [FRONT - 0.4, EAST]) slab(0.4, 0.4)   // the shallow gable across the whole front
      polygon([[0, 5], [EAST - WEST, 5], [EAST - WEST, EAVES + 0.45], [(EAST - WEST) / 2, EAVES + 1.5], [0, EAVES + 0.45]]);
    material(TRIM) box([FRONT - 0.5, -5.6, -0.8], [11.95, -1.95, CORNICE - 0.35]);
    for (y = [-8.25, 0.8]) material(TRIM) bay_block(y, 0, -0.8, CORNICE - 0.35);
  }
  for (y = [-9.25, -5.25, -2.2, 1.8]) on_front(y == -9.25 ? -8.3 : y == 1.8 ? 0.85 : y, 4.35) window(1.1, 1.95);
  for (y = [-8.25, 0.8]) let (b = bay(y)) for (i = [0, 1, 2]) stand(b[i], b[i + 1])
    for (x = i == 1 ? [0.68, 1.82] : [norm(b[i + 1] - b[i]) / 2]) translate([x, 0, 0.75])
      opening("flat", i == 1 ? 0.95 : 0.85, 2.45, depth = 0.15, fill = "sash-window", sides = TRIM);
  stand([11.95, -5.6], [11.95, -1.95]) translate([1.82, 0, 0.85]) opening("flat", 1.05, 2.25, depth = 0.25, fill = "grey-boards", sides = TRIM, ring = TRIM, ring_width = 0.3, proud = 0.04);
  for (z = [0.8, 4.35], x = [2.2, 5.3]) stand([BACK, WEST], [FRONT, WEST]) translate([x + 1.6, 0, z]) window(1.0, 1.9);
  for (x = [2.0, 5.2]) stand([FRONT, EAST], [BACK, EAST]) translate([FRONT - x, 0, 4.35]) window(1.0, 1.9);
}
hipped();
dormer();
stack(-7.35);
stack(-0.25);
material(TRIM) {
  for (y = [-8.25, 0.8]) bay_block(y, 0.16, CORNICE - 0.35, CORNICE);
  box([FRONT - 0.5, -5.8, CORNICE - 0.35], [12.12, -1.75, CORNICE]);
  for (side = [0, 1]) stand([FRONT - 0.45, WEST - 0.1], [FRONT - 0.45, EAST + 0.1]) slab(0.05, 0.62)  // the coping of the gable
    polygon([[side ? 16.15 : 0, EAVES + 0.45], [8.075, EAVES + 1.5], [8.075, EAVES + 1.66], [side ? 16.15 : 0, EAVES + 0.61]]);
  for (y = [WEST + 0.2, EAST - 0.2]) translate([FRONT - 0.2, y, EAVES + 0.5]) sphere(0.2, $fn = 10);
  for (y = [WEST, EAST - 0.25]) box([FRONT - 0.3, y, -0.3], [FRONT + 0.03, y + 0.25, EAVES + 0.4]);
}
material("bare-rock") for (i = [0 : 4]) box([11.9, -4.75, -0.6], [13.55 - i * 0.32, -2.8, 0.17 + i * 0.17]);
material(TRIM) for (y = [-5.05, -2.8]) box([11.9, y, -0.5], [13.3, y + 0.3, 1.15]);

// The wing behind the house
openings() {
  union() {
    house([-13.7, -3.5], [BACK + 1.5, 4.55], 6.45, 9.55, SIDES, ROOF, overhang = 0.1);
    lean_to([-13.5, -5.6], [BACK, -3.45], 2.3, 3.4, SIDES, ROOF, up = "y");
  }
  for (x = [-11.8, -8.6, -4.6], z = [0.9, 4.0]) stand([BACK, 4.55], [-13.7, 4.55]) translate([BACK - x, 0, z]) window(0.95, 1.6, 0.16);
  for (x = [-11.2, -7.6, -4.2]) stand([-13.7, -3.5], [BACK, -3.5]) translate([x + 13.7, 0, 4.1]) window(0.95, 1.5, 0.16);
}
translate([-13.2, 0.5, 8.4]) rotate(90) chimney([1.6, 0.8], 2.2, TRIM, 3);
translate([-6.0, 0.5, 9.0]) rotate(90) chimney([1.5, 0.8], 1.6, TRIM, 3);

// The billiard room: white boards on a low stone foot under a pale roof of corrugated iron
openings() {
  union() {
    house(BILLIARD[0], BILLIARD[1], 2.65, 4.15, "white-paint", "cladding", along = "y", overhang = 0.3, base = 0.3);
    material(WALLS) box([BILLIARD[0][0] - 0.03, BILLIARD[0][1], -0.8], [BILLIARD[1][0] + 0.03, BILLIARD[1][1] + 0.03, 0.35]);
  }
  for (y = [4.95, 6.15, 7.05, 7.95, 8.85, 9.75, 11.3, 12.05]) stand([8.9, EAST], [8.9, 12.55]) translate([y - EAST, 0, 0.55])
    opening("round", 0.7, 1.75, depth = 0.1, fill = "window-glass", sides = "white-paint", ring = "white-paint", ring_width = 0.07, proud = 0.03, rise = 0.3);
}
material(WALLS) box([5.0, 12.5, -0.5], [5.9, 13.1, 5.2]);

// The flagpole on the lawn, and the small sign beside the path
material("fresh-white-paint") translate([FRONT + 6, WEST + 0.5, -1.6]) cylinder(r1 = 0.08, r2 = 0.04, h = 10, $fn = 10);
material("silvered-timber") translate([FRONT + 15, WEST + 2, -2.4]) { box([-0.05, -0.05, 0], [0.05, 0.05, 1.7]); box([0.05, -0.35, 1.25], [0.09, 0.35, 1.75]); }
material("fresh-white-paint") translate([FRONT + 15, WEST + 2, -2.4]) box([0.09, -0.32, 1.28], [0.105, 0.32, 1.72]);

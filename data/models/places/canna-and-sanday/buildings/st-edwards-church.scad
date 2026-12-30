use <openheritage-1.scad>

// St Edward the Confessor, Sanday: a tall Romanesque church of dark stone with brown sandstone round its openings, a round
// east end, a porch at the north-west and a tower on the south side. Zero is inside the nave. x runs towards the east.
// Sizes are from the laser survey.

WALLS = "basalt-blocks";
TRIM = "weathered-sandstone";
ROOF = "slate";
WEST = -7.6;
EAST = 5.4;
SOUTH = -3.0;
NORTH = 4.25;
MID = (SOUTH + NORTH) / 2;
EAVES = 5.7;
RIDGE = 9.15;
APSE = 8.3;      // the middle of the round end
ROUND = 3.1;
APSE_EAVES = 5.3;
APSE_RIDGE = 8.3;
TOWER = [[-5.05, -6.35], [0.15, -1.85]];
TOWER_EAVES = 12.8;
TOWER_RIDGE = 15.9;
tm = (TOWER[0] + TOWER[1]) / 2;

module light(wide, high, ring = 0.22, fill = "leaded-panes") opening("round", wide, high, depth = 0.3, fill = fill, sides = TRIM, ring = TRIM, ring_width = ring, proud = 0.04);
module gable(x, low, high, half, middle, thick = 0.45) material(TRIM) stand([x, middle], [x, middle + 1]) slab(thick, 0.06)  // the coping of a gable
  for (s = [-1, 1]) polygon([[0, high + 0.1], [0, high + 0.42], [s * (half + 0.12), low + 0.25], [s * (half + 0.12), low - 0.12]]);
module cross_at(x, y, z) material(TRIM) translate([x, y, z]) {
  translate([0, 0, -0.1]) rotate(45) cylinder(r1 = 0.22, r2 = 0.09, h = 0.6, $fn = 4);
  translate([0, 0, 0.72]) rotate([90, 0, 90]) translate([0, 0, -0.06]) linear_extrude(0.12) {
    difference() { circle(0.27, $fn = 16); circle(0.18, $fn = 16); }
    for (a = [0, 90]) rotate(a) square([0.62, 0.1], center = true);
  }
}

openings() {
  union() {
    house([WEST, SOUTH], [EAST, NORTH], EAVES, RIDGE, WALLS, ROOF, overhang = 0.05, base = -0.8);
    house([EAST - 0.5, MID - ROUND], [APSE, MID + ROUND], APSE_EAVES, APSE_RIDGE, WALLS, ROOF, overhang = 0.15, base = -0.8);
    material(WALLS) translate([APSE, MID, -0.8]) rotate(-90) rotate_extrude(angle = 180, $fn = 32) square([ROUND, APSE_EAVES + 0.8]);
    material(ROOF) translate([APSE, MID, APSE_EAVES - 0.1]) rotate(-90) rotate_extrude(angle = 180, $fn = 32) polygon([[0, 0], [ROUND + 0.2, 0], [ROUND + 0.2, 0.12], [0, APSE_RIDGE - APSE_EAVES + 0.22]]);
    house([-4.7, NORTH - 0.3], [-0.15, 7.7], 2.55, 4.45, WALLS, ROOF, along = "y", overhang = 0.05, base = -0.8);
    house(TOWER[0], TOWER[1], TOWER_EAVES, TOWER_RIDGE, WALLS, ROOF, overhang = 0.05, base = -0.8);
  }
  // Three tall windows and a wheel window in the west gable
  for (y = [-1.5, 0, 1.5]) stand([WEST, NORTH], [WEST, SOUTH]) translate([NORTH - MID + y, 0, 1.95]) light(0.42, 1.95, 0.24);
  stand([WEST, NORTH], [WEST, SOUTH]) translate([NORTH - MID, 0, 5.2]) opening("round", 1.6, 1.6, depth = 0.3, fill = "shadow", sides = TRIM);
  for (x = [-6.2, 1.2, 3.9]) stand([EAST, NORTH], [WEST, NORTH]) translate([EAST - x, 0, 2.3]) light(0.42, 2.0);
  for (x = [1.5, 3.9]) stand([WEST, SOUTH], [EAST, SOUTH]) translate([x - WEST, 0, 2.3]) light(0.42, 2.0);
  for (a = [-72, -36, 0, 36, 72]) translate([APSE, MID, 1.9]) rotate(a + 90) translate([0, -ROUND + 0.04, 0]) light(0.5, 1.7, 0.2);
  stand([-0.15, 7.7], [-4.7, 7.7]) translate([2.28, 0, 0.05]) opening("round", 1.75, 2.75, depth = 0.9, fill = "cream-paint", sides = TRIM, ring = TRIM, ring_width = 0.38, proud = 0.06);
  for (s = [0, 1]) stand(s ? [-0.15, NORTH] : [-4.7, 7.7], s ? [-0.15, 7.7] : [-4.7, NORTH]) translate([1.7, 0, 0.95]) light(0.22, 0.95, 0.2);
  // The tower: groups of openings with louvres in two storeys, a tall blind arch below them, and small windows at the foot
  for (side = [0 : 3]) let (c = corners(side), wide = norm(c[1] - c[0]), n = side % 2 == 0 ? 3 : 2) stand(c[0], c[1]) {
    for (z = [8.95, 11.25], i = [0 : n - 1]) translate([wide / 2 + (i - (n - 1) / 2) * 0.86, 0, z + 0.2]) opening("round", 0.58, 1.25, depth = 0.35, fill = "louvres", sides = TRIM);
    translate([wide / 2, 0, 4.75]) opening("round", 1.25, 2.95, depth = 0.12, fill = WALLS, sides = TRIM, ring = TRIM, ring_width = 0.2, proud = 0.05);
    if (side != 2) for (z = [0.35, 2.55]) translate([wide / 2 + (side == 3 ? -0.5 : 0), 0, z]) light(0.34, z < 1 ? 0.85 : 1.15, 0.2);
  }
}
function corners(side) = let (a = TOWER[0], b = TOWER[1], c = [a, [b[0], a[1]], b, [a[0], b[1]]]) [c[side], c[(side + 1) % 4]];
module red_ridge(from, to, z) material("clay-tile") let (long = norm(to - from)) stand(from, to) translate([0, 0, z]) {
  box([0, -0.09, 0], [long, 0.09, 0.12]);
  for (x = [0.25 : 0.5 : long - 0.2]) translate([x, 0.02, 0.1]) rotate([90, 0, 0]) linear_extrude(0.04) circle(0.13, $fn = 10);
}
red_ridge([WEST + 0.5, MID], [EAST - 0.5, MID], RIDGE + 0.06);
red_ridge([EAST, MID], [APSE, MID], APSE_RIDGE + 0.06);
red_ridge([-2.42, NORTH + 1], [-2.42, 7.2], 4.5);
red_ridge([TOWER[0][0] + 0.45, tm[1]], [TOWER[1][0] - 0.45, tm[1]], TOWER_RIDGE + 0.06);
material(TRIM) {
  // Bands of sandstone round the tower, the nave and the apse, and the frames round the louvres
  for (z = [4.35, 8.7, 10.95]) box([TOWER[0][0] - 0.1, TOWER[0][1] - 0.1, z], [TOWER[1][0] + 0.1, TOWER[1][1] + 0.1, z + 0.17]);
  for (side = [0 : 3]) let (c = corners(side), wide = norm(c[1] - c[0]), half = side % 2 == 0 ? 1.45 : 1.0) stand(c[0], c[1])
    for (z = [8.95, 11.25]) slab(0.02, 0.04) difference() {
      translate([wide / 2 - half, z]) square([2 * half, 1.8]);
      let (n = side % 2 == 0 ? 3 : 2) for (i = [0 : n - 1]) translate([wide / 2 + (i - (n - 1) / 2) * 0.86, z + 0.2]) arch("round", 0.58, 1.25);
    }
  for (z = [0.55, 1.6]) {
    box([WEST - 0.06, SOUTH - 0.06, z], [EAST + 0.06, NORTH + 0.06, z + 0.14]);
    translate([APSE, MID, z]) cylinder(r = ROUND + 0.06, h = 0.14, $fn = 32);
    box([EAST, MID - ROUND - 0.06, z], [APSE, MID + ROUND + 0.06, z + 0.14]);
  }
  box([-4.76, NORTH, 0.55], [-0.09, 7.76, 0.69]);
  stand([WEST, NORTH], [WEST, SOUTH]) translate([NORTH - MID, 0, 6.0]) {  // the stone wheel
    for (a = [0 : 45 : 135]) rotate([0, a, 0]) box([-0.8, 0, -0.035], [0.8, 0.12, 0.035]);
    slab(0.3, 0.07) difference() { circle(1.12, $fn = 32); circle(0.8, $fn = 32); }
    slab(0.2, 0.03) difference() { circle(0.3, $fn = 16); circle(0.17, $fn = 12); }
    for (a = [22.5 : 45 : 337.5]) slab(0.2, 0.03) rotate(a) translate([0.53, 0]) difference() { circle(0.28, $fn = 14); circle(0.19, $fn = 14); }
  }
}
// The doors in the porch, with iron hinges, and the columns that carry its arch
stand([-0.15, 7.7], [-4.7, 7.7]) translate([2.28, 0, 0.05]) {
  material("black-iron") {
    box([-0.012, 0.84, 0], [0.012, 0.91, 2.7]);
    for (s = [-1, 1], z = [0.65, 1.65]) { box([min(s * 0.12, s * 0.85), 0.84, z], [max(s * 0.12, s * 0.85), 0.91, z + 0.06]); translate([s * 0.42, 0.87, z + 0.03]) rotate([90, 0, 0]) cylinder(r = 0.11, h = 0.06, center = true, $fn = 14); }
  }
  material("cream-paint") for (x = [-0.72 : 0.18 : 0.75]) box([x, 0.87, 0], [x + 0.165, 0.91, 1.85]);
  material(TRIM) for (s = [-1, 1]) translate([s * 1.06, -0.1, 0]) { box([-0.2, -0.12, -0.6], [0.2, 0.12, 0.45]); translate([0, 0, 0.45]) cylinder(r = 0.1, h = 1.3, $fn = 14); translate([0, 0, 1.6]) cylinder(r1 = 0.1, r2 = 0.17, h = 0.17, $fn = 14); box([-0.2, -0.12, 1.77], [0.2, 0.12, 1.9]); }
}
// The windows in the roof
material("window-glass") for (x = [-4.7, -2.4, -0.2, 2.0]) translate([x, NORTH - 1.5, EAVES + 1.62]) rotate([-atan2(RIDGE - EAVES, 3.625), 0, 0]) box([-0.28, -0.4, 0], [0.28, 0.4, 0.07]);
// An iron cross on the tower
material("black-iron") translate([tm[0], tm[1], TOWER_RIDGE]) {
  bar([0, 0, 0], [0, 0, 1.5], 0.05);
  bar([-0.3, 0, 1.1], [0.3, 0, 1.1], 0.04);
}
gable(WEST, EAVES, RIDGE, 3.6, MID);
gable(EAST - 0.45, EAVES, RIDGE, 3.6, MID);
gable(TOWER[0][0], TOWER_EAVES, TOWER_RIDGE, 2.25, tm[1]);
gable(TOWER[1][0] - 0.45, TOWER_EAVES, TOWER_RIDGE, 2.25, tm[1]);
cross_at(5.2, MID, RIDGE + 0.35);
cross_at(WEST + 0.2, MID, RIDGE + 0.35);
translate([-2.42, 7.55, 0]) rotate(90) cross_at(0, 0, 4.4);
// Buttresses at the west end
for (y = [SOUTH + 0.35, NORTH - 0.35]) stand([WEST, NORTH], [WEST, SOUTH]) translate([NORTH - y, 0, 0]) material(WALLS) buttress(0.7, [[0.8, 2.2], [0.45, 4.2]]);

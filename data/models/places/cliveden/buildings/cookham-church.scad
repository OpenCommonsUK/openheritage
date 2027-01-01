use <openheritage-1.scad>

// Holy Trinity, Cookham. x runs towards the east end. Plan, eaves, ridges and the tower's heights are from the laser survey.
WALL = "chalk-and-flint";
TOWER_WALL = "chalk-and-flint";
ROOF = "weathered-clay-tile";
NAVE = [[-13.2, -4], [8, 4.3], 7.8, 12.15];        // from, to, eaves, ridge
CHANCEL = [[7.8, -2.9], [19.6, 4.2], 6.5, 10.75];
NORTH_AISLE = [[-4.4, 4.2], [17.2, 11], 6.9, 10.4];
SOUTH_AISLE = [[-13.9, -9.3], [16.8, -3], 6.3, 10.4];
TOWER = [[-21, -4.1], [-13, 4]];
TOWER_ROOF = 18.7;
BATTLEMENT = 20.05;
TURRET = [-14.8, 4.5];
TURRET_TOP = 21.66;

module gabled(b, wall = WALL) house(b[0], b[1], b[2], b[3], wall, ROOF, overhang = 0.12, base = -0.8);
module body() {
  gabled(NAVE);
  gabled(CHANCEL);
  gabled(NORTH_AISLE);
  gabled(SOUTH_AISLE);
}
// The south porch.
module porch() {
  house([-6.9, -13.4], [-3.1, -9.2], 3, 5.1, "dark-timber", ROOF, along = "y", overhang = 0.25, base = 2.85);
  // It is open, with posts of dark timber on a low wall.
  for (x = [-6.85, -3.35]) { material("stone") box([x, -13.3, -0.8], [x + 0.3, -9.2, 0.75]); material("dark-timber") for (i = [0 : 8]) box([x + 0.08, -13.25 + i * 0.5, 0.7], [x + 0.22, -13.1 + i * 0.5, 2.9]); material("dark-timber") box([x + 0.04, -13.3, 2.7], [x + 0.26, -9.2, 2.95]); }
  material("dark-timber") for (s = [-1, 1]) translate([-5, -13.3, 0]) scale([s, 1, 1]) { hull() { translate([1.6, 0, 1.6]) sphere(r = 0.1, $fn = 6); translate([1.2, 0, 2.6]) sphere(r = 0.1, $fn = 6); } hull() { translate([1.2, 0, 2.6]) sphere(r = 0.1, $fn = 6); translate([0, 0, 3.5]) sphere(r = 0.1, $fn = 6); } }
  material("paving") box([-6.8, -13.4, -0.8], [-3.2, -9.2, 0.08]);
}
module battlement(from, to, low, high) {
  material("stone") {
    box([from[0] - 0.12, from[1] - 0.12, low - 0.35], [to[0] + 0.12, to[1] + 0.12, low - 0.15]);
  }
  sides = [[from, [to[0], from[1]]], [[to[0], from[1]], to], [to, [from[0], to[1]]], [[from[0], to[1]], from]];
  for (side = sides) let (length = norm(side[1] - side[0]), count = max(2, round(length / 1.9))) stand(side[0], side[1]) {
    material(TOWER_WALL) box([0, 0, low - 0.2], [length, 0.35, low + 0.55]);
    for (i = [0 : count - 1]) let (step = length / (count - 0.42)) {
      material(TOWER_WALL) box([i * step, 0, low], [i * step + step * 0.58, 0.35, high - 0.1]);
      material("stone") box([i * step - 0.04, -0.05, high - 0.12], [i * step + step * 0.58 + 0.04, 0.4, high]);
    }
  }
}
module tower() {
  material(TOWER_WALL) box([TOWER[0][0], TOWER[0][1], -0.8], [TOWER[1][0], TOWER[1][1], TOWER_ROOF]);
  material("lead") box([TOWER[0][0] + 0.3, TOWER[0][1] + 0.3, TOWER_ROOF - 0.1], [TOWER[1][0] - 0.3, TOWER[1][1] - 0.3, TOWER_ROOF + 0.2]);
  battlement(TOWER[0], TOWER[1], TOWER_ROOF + 0.35, BATTLEMENT);
  // The stair turret.
  translate([TURRET[0], TURRET[1], 0]) {
    material(TOWER_WALL) rotate(22.5) translate([0, 0, -0.8]) cylinder(r = 1.75, h = 20.9 + 0.8, $fn = 8);
    material("stone") for (z = [18.4, 20.5]) rotate(22.5) translate([0, 0, z]) cylinder(r = 1.85, h = 0.18, $fn = 8);
    material(TOWER_WALL) for (i = [0 : 7]) rotate(i * 45) box([-0.36, -1.62, 20.8], [0.36, -1.3, TURRET_TOP]);
  }
  // Bands of stone, the bell openings, and on the south side a sundial and a clock.
  material("stone") for (z = [5.2, 13]) box([TOWER[0][0] - 0.1, TOWER[0][1] - 0.1, z - 0.1], [TOWER[1][0] + 0.1, TOWER[1][1] + 0.1, z + 0.1]);
  for (side = [[[TOWER[0][0], TOWER[0][1]], 0], [[TOWER[1][0], TOWER[0][1]], 90], [[TOWER[1][0], TOWER[1][1]], 180], [[TOWER[0][0], TOWER[1][1]], 270]]) translate([side[0][0], side[0][1], 0]) rotate(side[1]) translate([4, 0, 0]) {
    material("stone") translate([0, 0, 14.4]) slab(0.05, 0.08) { translate([-0.75, 0]) square([1.5, 1.4]); for (x = [-0.36, 0.36]) translate([x, 1.4]) circle(r = 0.42, $fn = 16); }
    material("louvres") for (x = [-0.34, 0.34]) translate([x, 0, 14.6]) slab(0.05, 0.12) arch("round", 0.5, 1.6);
  }
  translate([(TOWER[0][0] + TOWER[1][0]) / 2, TOWER[0][1], 0]) {
    material("stone") box([-0.6, -0.1, 10.9], [0.6, 0.05, 12.4]);
    material("black-iron") { translate([0, 0, 9.35]) rotate([90, 0, 0]) cylinder(r = 0.85, h = 0.12, $fn = 32); bar([0, -0.12, 11.9], [0.12, -0.35, 11.4], 0.03); }
    material("gold-paint") translate([0, -0.12, 9.35]) {
      rotate([90, 0, 0]) difference() { cylinder(r = 0.85, h = 0.03, $fn = 32); material("gold-paint") translate([0, 0, -1]) cylinder(r = 0.8, h = 3, $fn = 32); }
      for (i = [0 : 11]) rotate([0, i * 30, 0]) box([-0.035, -0.03, 0.5], [0.035, 0, 0.74]);
    }
    translate([0, -0.12, 9.35]) clock_hands() { material("gold-paint") clock_hand(0.45, out = 0.035); material("gold-paint") clock_hand(0.68, 0.05, 0.12, out = 0.06); }
  }
  // Stone at the corners.
  material("stone") for (at = [[TOWER[0][0], TOWER[0][1]], [TOWER[1][0], TOWER[0][1]], [TOWER[1][0], TOWER[1][1]]], i = [0 : 24]) let (w = i % 2 == 0 ? 0.5 : 0.32, z = i * 0.72) if (z < 17.4) translate([at[0], at[1], z]) box([-0.04 - (at[0] > -14 ? w : 0), -0.04 - (at[1] > 0 ? w : 0), 0], [0.04 + (at[0] > -14 ? 0 : w), 0.04 + (at[1] > 0 ? 0 : w), 0.5]);
  // A small lead cap over the way out to the roof, and the flagpole.
  translate([-17, 0, TOWER_ROOF]) { material(TOWER_WALL) box([-0.7, -0.7, 0], [0.7, 0.7, 1.9]); material("lead") translate([0, 0, 1.9]) dome(0.85, 0.6, sides = 12, rings = 4); }
  material("white-paint") translate([-15.2, 0.5, TOWER_ROOF]) cylinder(r = 0.05, h = 5.5, $fn = 6);
  for (corner = [[TOWER[0], 45], [[TOWER[0][0], TOWER[1][1]], -45], [[TOWER[1][0], TOWER[0][1]], 135]]) translate([corner[0][0], corner[0][1], 0]) rotate(corner[1] - 90)
    material(TOWER_WALL) buttress(0.9, [[1.5, 5.5], [1.05, 10.5], [0.6, 14.5]]);
}

// The windows are from photographs taken from all four sides of the churchyard.
module church_window(wide, high, sill) translate([0, 0, sill]) opening("pointed", wide, high, depth = 0.3, fill = "shadow", sides = "stone", ring = "stone", ring_width = 0.18, sill = "stone");
// Its stone bars: uprights that end in small pointed arches, and a net of lead over the glass.
module bars(wide, high, sill, lights) translate([0, 0, sill]) {
  light = wide / lights;
  low = high - wide * 0.87;
  material("stone") translate([0, 0.2, 0]) slab(0.12) intersection() {
    arch("pointed", wide, high);
    union() {
      difference() {
        translate([-wide / 2, low]) square([wide, high - low]);
        for (i = [0 : lights - 1]) translate([-wide / 2 + (i + 0.5) * light, 0]) arch("pointed", light * 0.82, low + light * 0.6);
        for (i = [1 : lights - 1]) translate([-wide / 2 + i * light, low + light * 0.82]) circle(r = light * 0.36, $fn = 8);
        if (lights > 2) for (i = [1 : lights - 2]) translate([-wide / 2 + (i + 0.5) * light, low + light * 1.65]) circle(r = light * 0.42, $fn = 8);
      }
      for (i = [1 : lights - 1]) translate([-wide / 2 + i * light - light * 0.09, 0]) square([light * 0.18, low + 0.05]);
    }
  }
}
// Each window: how far along, width, height, sill, and number of lights.
SOUTH = [[-11, 1.5, 2.5, 1.9, 2], [0.4, 1.3, 2, 2, 2], [6.4, 1.5, 2.5, 2.1, 2], [12.4, 2.3, 3.7, 1.6, 3]];
module lancet(x, high = 2.3, sill = 2.1) translate([x, 0, sill]) opening("pointed", 0.55, high, depth = 0.3, fill = "leaded-window", sides = "stone", ring = "stone", ring_width = 0.2, sill = "stone");
module bricked() { body(); material("limewashed-brick") box([8.3, NORTH_AISLE[1][1] - 0.2, -0.8], [16.9, NORTH_AISLE[1][1] + 0.06, 6.5]); }
openings() {
  bricked();
  for (w = SOUTH) translate([w[0], SOUTH_AISLE[0][1], 0]) church_window(w[1], w[2], w[3]);
  translate([-2, SOUTH_AISLE[0][1], 0]) lancet(0, 2);
  translate([0, NORTH_AISLE[1][1] + 0.06, 0]) rotate(180) { lancet(-14.8, 2.7, 2); lancet(-10.4, 2.6, 2); translate([-12.7, 0, 0]) opening("pointed", 0.95, 2.1, depth = 0.4, fill = "door", sides = "golden-stone", ring = "golden-stone"); }
  translate([0, NORTH_AISLE[1][1], 0]) rotate(180) { lancet(-5, 2.2); lancet(1.6, 2.2); translate([-1.4, 0, 0]) opening("round", 1.2, 2.3, depth = 0.15, fill = WALL, sides = "stone", ring = "stone"); }
  translate([0, CHANCEL[0][1], 0]) lancet(18.3, 2.2, 1.9);
  translate([0, CHANCEL[1][1], 0]) rotate(180) lancet(-18.4, 2.2, 1.9);
  translate([CHANCEL[1][0], (CHANCEL[0][1] + CHANCEL[1][1]) / 2, 0]) rotate(90) church_window(2.6, 4.6, 2.2);
  translate([SOUTH_AISLE[1][0], (SOUTH_AISLE[0][1] + SOUTH_AISLE[1][1]) / 2, 0]) rotate(90) church_window(2.2, 4.4, 2.1);
  translate([NORTH_AISLE[1][0], (NORTH_AISLE[0][1] + NORTH_AISLE[1][1]) / 2, 0]) rotate(90) church_window(2.2, 4.4, 2.1);
}
for (w = SOUTH) translate([w[0], SOUTH_AISLE[0][1], 0]) bars(w[1], w[2], w[3], w[4]);
translate([CHANCEL[1][0], (CHANCEL[0][1] + CHANCEL[1][1]) / 2, 0]) rotate(90) bars(2.6, 4.6, 2.2, 4);
translate([SOUTH_AISLE[1][0], (SOUTH_AISLE[0][1] + SOUTH_AISLE[1][1]) / 2, 0]) rotate(90) bars(2.2, 4.4, 2.1, 3);
translate([NORTH_AISLE[1][0], (NORTH_AISLE[0][1] + NORTH_AISLE[1][1]) / 2, 0]) rotate(90) bars(2.2, 4.4, 2.1, 3);
translate([TOWER[0][0], 0, 0]) rotate(-90) bars(1.9, 3, 6.4, 3);
// The heavy buttresses at the two outer corners of the east end, patched with cement, and one on the north side.
translate([SOUTH_AISLE[1][0], SOUTH_AISLE[0][1], 0]) { material("weathered-stone") translate([-0.55, 0, 0]) buttress(0.65, [[0.75, 2.2], [0.45, 4.6]]); material("weathered-stone") translate([0, 0.55, 0]) rotate(90) buttress(0.65, [[0.75, 2.2], [0.45, 4.6]]); }
translate([NORTH_AISLE[1][0], NORTH_AISLE[1][1], 0]) { material("weathered-stone") translate([-0.55, 0, 0]) rotate(180) buttress(0.7, [[0.8, 2.4], [0.5, 4.6]]); material("weathered-stone") translate([0, -0.55, 0]) rotate(90) buttress(0.7, [[0.8, 2.4], [0.5, 4.6]]); }
translate([7.7, NORTH_AISLE[1][1], 0]) rotate(180) material("weathered-stone") buttress(0.8, [[1, 2.6], [0.6, 5]]);
porch();
// Lead pipes that bring the rain down from the gutters.
for (x = [5, 9.6, 15.2]) material("lead") translate([x, SOUTH_AISLE[0][1] - 0.1, 0]) cylinder(r = 0.06, h = 6.1, $fn = 8);
for (x = [-9, 16.2]) material("lead") translate([x, NORTH_AISLE[1][1] + 0.16, 0]) cylinder(r = 0.06, h = 6.7, $fn = 8);
// The way into the church inside the porch.
translate([-5, SOUTH_AISLE[0][1] - 0.02, 0]) material("dark-timber") slab(0.1) arch("pointed", 1.4, 2.5);
openings() {
  tower();
  translate([TOWER[0][0], 0, 0]) rotate(-90) { opening("pointed", 1.5, 2.6, depth = 0.3, fill = "door", ring = "stone"); church_window(1.9, 3, 6.4); }
}

// The Church of St Mary and St Finnan. x runs along it from the front, by the loch, to the chancel, about north-north-east, and y
// goes from the side with the porch to the side of the hill. The plan is from OpenStreetMap, and the heights are read off a
// photograph from across the glen, against the length of the plan. The side towards the hill is drawn like the other one.

use <openheritage-1.scad>

MID = 6;                  // the middle of the nave
NAVE = [0, 18.2];         // from the front to the chancel
NAVE_HALF = 3.4;
CHANCEL = 26.2;
CHANCEL_HALF = 3.1;
EAVES = 9.2;
RIDGE = 14.6;
LOW_EAVES = 8.4;          // of the chancel
LOW_RIDGE = 13;
AISLE = [-0.6, 12.5];     // outer walls of the aisles
AISLE_EAVES = 4.8;
AISLE_TOP = 7.4;
PORCH = [12.4, 16.6];     // along x: the foot of a tower that was never finished
PORCH_OUT = -5;
FOOT = -1.8;              // the ground falls away towards the loch

module stone() material("weathered-stone") children();
module dressed() material("stone") children();
module east(x, y, z) translate([x, y, z]) children();                                    // faces the porch side, minus y
module west(x, y, z) translate([x, y, z]) rotate(180) children();                       // faces the hill
module front(x, y, z) translate([x, y, z]) rotate(-90) children();                      // faces the loch, minus x
module back(x, y, z) translate([x, y, z]) rotate(90) children();                        // faces up the glen

// A gable that stands above the roof behind it, with a sloping coping. Drawn across y, `thick` along x
module gable(x, thick, half, eaves, ridge) {
  stone() translate([x, 0, 0]) rotate([90, 0, 90]) linear_extrude(thick)
    polygon([[MID - half, FOOT], [MID + half, FOOT], [MID + half, eaves + 0.25], [MID, ridge + 0.25], [MID - half, eaves + 0.25]]);
  stone() for (side = [-1, 1]) hull() {
    translate([x - 0.08, MID + side * (half + 0.12) - 0.05, eaves + 0.1]) cube([thick + 0.16, 0.1, 0.24]);
    translate([x - 0.08, MID - 0.05, ridge + 0.24]) cube([thick + 0.16, 0.1, 0.24]);
  }
  stone() for (side = [-1, 1]) translate([x - 0.1, MID + side * (half + 0.1) - 0.2, eaves - 0.35]) cube([thick + 0.2, 0.4, 0.55]);
}
module roof(from, to, half, eaves, ridge, over = 0.2) material("slate") translate([from, 0, 0]) rotate([90, 0, 90]) linear_extrude(to - from)
  polygon([[MID - half - over, eaves - over * (ridge - eaves) / half + 0.06], [MID, ridge + 0.06], [MID + half + over, eaves - over * (ridge - eaves) / half + 0.06],
    [MID + half + over, eaves - over - 0.15], [MID - half - over, eaves - over - 0.15]]);

// A cross on a gable
module cross(size = 1.1) dressed() {
  box([-0.12, -0.12, 0], [0.12, 0.12, 0.2]);
  box([-0.05, -0.06, 0.1], [0.05, 0.06, size]);
  box([-0.05, -size * 0.3, size * 0.62], [0.05, size * 0.3, size * 0.74]);
  translate([0, 0, size * 0.68]) rotate([0, 90, 0]) translate([0, 0, -0.04]) linear_extrude(0.08) difference() { circle(size * 0.24, $fn = 20); circle(size * 0.17, $fn = 20); }
}

// A pair of pointed lights under a foil, as in the aisles: the hole, and the stone in it
module two_lights(width, high) opening("pointed", width, high, depth = 0.22, fill = "shadow", sides = "weathered-stone", ring = "weathered-stone", ring_width = 0.16, proud = 0.03, sill = "weathered-stone");
module bars(width, high) translate([0, 0.17, 0]) rotate([90, 0, 0]) dressed() linear_extrude(0.12) difference() {
  arch("pointed", width, high);
  for (side = [-1, 1]) translate([side * width * 0.24, 0.05]) arch("pointed", width * 0.38, high * 0.68);
  translate([0, high * 0.76]) foil(width * 0.17);
}
module foil(r, n = 4) for (i = [0 : n - 1]) rotate(45 + i * 360 / n) translate([r * 0.62, 0]) circle(r * 0.58, $fn = 14);
module lancet(high = 1.3) opening("pointed", 0.42, high, depth = 0.1, fill = "shadow", sides = "weathered-stone", ring = "weathered-stone", ring_width = 0.12, proud = 0.02);

// A round window of stone petals: `r` to the edge of its glass
module rose_hole(r) translate([0, 0.35, 0]) rotate([90, 0, 0]) linear_extrude(1) circle(r, $fn = 40);
module rose(r, petals) translate([0, 0.2, 0]) rotate([90, 0, 0]) {
  dressed() linear_extrude(0.2) difference() { circle(r + 0.06, $fn = 40); circle(r - 0.04, $fn = 40); }
  // circles round the edge and one in the middle, each with four lights in it
  dressed() linear_extrude(0.1) {
    for (i = [0 : petals - 1]) rotate((i + 0.5) * 360 / petals) translate([r * 0.69, 0]) petal(r * 0.29, 45);
    petal(r * 0.4, 0);
  }
  material("shadow") translate([0, 0, -0.1]) linear_extrude(0.05) circle(r, $fn = 40);
}
module petal(r, turn) {
  difference() { circle(r, $fn = 20); circle(r * 0.88, $fn = 20); }
  difference() {
    circle(r * 0.9, $fn = 20);
    rotate(turn) for (a = [0 : 90 : 270]) rotate(a) translate([r * 0.4, 0]) circle(r * 0.35, $fn = 12);
  }
}

BAYS = [1.7, 4.65, 7.6, 10.4];
CLERESTORY = [2.2, 5.4, 8.6, 11.8, 15];

part("nave") {
  openings() {
    stone() box([NAVE[0] + 0.54, MID - NAVE_HALF, FOOT], [NAVE[1], MID + NAVE_HALF, EAVES]);
    for (x = CLERESTORY, d = [-0.32, 0.32]) {
      east(x + d, MID - NAVE_HALF, 7.6) lancet();
      west(x + d, MID + NAVE_HALF, 7.6) lancet();
    }
  }
  roof(NAVE[0] + 0.4, NAVE[1] - 0.1, NAVE_HALF, EAVES, RIDGE);
  // the front, with its door under one large window
  openings() {
    gable(NAVE[0], 0.55, NAVE_HALF, EAVES, RIDGE);
    front(NAVE[0], MID, 0) opening("pointed", 1.9, 3.2, depth = 0.45, fill = "dark-timber", sides = "weathered-stone", ring = "weathered-stone", ring_width = 0.35, proud = 0.12);
    front(NAVE[0], MID, 4.6) opening("pointed", 3.6, 6.2, depth = 0.3, fill = "shadow", sides = "weathered-stone", ring = "weathered-stone", ring_width = 0.25, proud = 0.06, sill = "weathered-stone");
  }
  front(NAVE[0], MID, 4.6) translate([0, 0.22, 0]) rotate([90, 0, 0]) dressed() linear_extrude(0.14) difference() {
    arch("pointed", 3.6, 6.2);
    for (x = [-1.32, -0.44, 0.44, 1.32]) translate([x, 0.08]) arch("pointed", 0.74, 3.4);
    for (x = [-0.86, 0.86]) translate([x, 3.85]) foil(0.5);
    translate([0, 4.9]) foil(0.72, 6);
  }
  gable(NAVE[1] - 0.45, 0.45, NAVE_HALF, EAVES, RIDGE);
  for (x = [NAVE[0] + 0.27, NAVE[1] - 0.22]) translate([x, MID, RIDGE + 0.4]) cross(1.4);
  // small stones under the eaves
  dressed() for (side = [-1, 1], x = [NAVE[0] + 0.8 : 0.55 : NAVE[1] - 0.6]) translate([x, MID + side * (NAVE_HALF + 0.06), EAVES - 0.3]) cube([0.16, 0.2, 0.18], center = true);
  for (side = [-1, 1]) translate([NAVE[0], MID + side * (NAVE_HALF - 0.35), 0]) rotate(-90) stone() buttress(0.7, [[1.1, 3.6], [0.75, 7.4]], base = FOOT);
}

module aisle(side) {
  outer = side < 0 ? AISLE[0] : AISLE[1];
  inner = MID + side * NAVE_HALF;
  end = side < 0 ? PORCH[0] + 0.2 : NAVE[1];
  openings() {
    stone() translate([NAVE[0] + 0.1, 0, 0]) rotate([90, 0, 90]) linear_extrude(end - NAVE[0] - 0.1)
      polygon([[outer, FOOT], [inner, FOOT], [inner, AISLE_TOP - 0.1], [outer, AISLE_EAVES]]);
    for (x = BAYS) if (side < 0) east(x, outer, 1.7) two_lights(1.35, 2.55); else west(x, outer, 1.7) two_lights(1.35, 2.55);
    front(NAVE[0] + 0.1, (outer + inner) / 2, 1.9) two_lights(1.2, 2.4);
  }
  for (x = BAYS) if (side < 0) east(x, outer, 1.7) bars(1.35, 2.55); else west(x, outer, 1.7) bars(1.35, 2.55);
  front(NAVE[0] + 0.1, (outer + inner) / 2, 1.9) bars(1.2, 2.4);
  material("slate") translate([NAVE[0] + 0.35, 0, 0]) rotate([90, 0, 90]) linear_extrude(end - NAVE[0] - 0.35)
    polygon([[outer + side * 0.22, AISLE_EAVES - 0.12], [inner, AISLE_TOP], [inner, AISLE_TOP - 0.2], [outer + side * 0.22, AISLE_EAVES - 0.27]]);
  // the sloping top of the wall at the front
  stone() translate([NAVE[0], 0, 0]) rotate([90, 0, 90]) linear_extrude(0.5) polygon([[outer + side * 0.2, AISLE_EAVES - 0.2], [outer + side * 0.2, AISLE_EAVES + 0.12],
    [inner, AISLE_TOP + 0.28], [inner, AISLE_TOP - 0.1]]);
  stone() for (x = [0.35, 3.18, 6.12, 9, if (side > 0) 12, if (side > 0) 15])
    translate([x, outer, 0]) rotate(side < 0 ? 0 : 180) buttress(0.5, [[0.75, 2.2], [0.45, 4]], base = FOOT);
}
part("aisles") { aisle(-1); aisle(1); }

part("chancel") {
  openings() {
    stone() box([NAVE[1] - 0.1, MID - CHANCEL_HALF, FOOT], [CHANCEL - 0.3, MID + CHANCEL_HALF, LOW_EAVES]);
    for (side = [0, 1]) translate([23.7, MID, 4.6]) rotate(side * 180) translate([0, -CHANCEL_HALF, 0]) two_lights(1.1, 2.7);
  }
  for (side = [0, 1]) translate([23.7, MID, 4.6]) rotate(side * 180) translate([0, -CHANCEL_HALF, 0]) bars(1.1, 2.7);
  roof(NAVE[1] - 0.1, CHANCEL - 0.4, CHANCEL_HALF, LOW_EAVES, LOW_RIDGE);
  difference() {
    gable(CHANCEL - 0.5, 0.5, CHANCEL_HALF, LOW_EAVES, LOW_RIDGE);
    material("weathered-stone") back(CHANCEL, MID, 7.7) rose_hole(1.35);
  }
  back(CHANCEL, MID, 7.7) rose(1.35, 8);
  stone() {
    // the hood over the round window, a ledge under it and one above, with a slit in the gable
    back(CHANCEL, MID, 7.7) rotate([90, 0, 0]) linear_extrude(0.1) difference() { circle(1.62, $fn = 40); circle(1.44, $fn = 40); translate([-2, -4]) square([4, 4]); }
    box([CHANCEL - 0.02, MID - 1.8, 5.75], [CHANCEL + 0.1, MID + 1.8, 5.9]);
    box([CHANCEL - 0.02, MID - 1.2, LOW_RIDGE - 2.3], [CHANCEL + 0.1, MID + 1.2, LOW_RIDGE - 2.16]);
  }
  material("shadow") box([CHANCEL - 0.02, MID - 0.09, LOW_RIDGE - 2.05], [CHANCEL + 0.015, MID + 0.09, LOW_RIDGE - 0.85]);
  // a figure on a bracket
  dressed() { box([CHANCEL - 0.02, MID - 0.2, 3.5], [CHANCEL + 0.3, MID + 0.2, 3.65]); translate([CHANCEL + 0.14, MID, 3.65]) { cylinder(r1 = 0.14, r2 = 0.1, h = 0.65, $fn = 10); translate([0, 0, 0.74]) sphere(0.09, $fn = 10); } }
  translate([CHANCEL - 0.25, MID, LOW_RIDGE + 0.4]) cross();
  // buttresses at the corners, in two pairs
  stone() for (side = [-1, 1]) {
    translate([CHANCEL, MID + side * (CHANCEL_HALF - 0.4), 0]) rotate(90) buttress(0.75, [[1.15, 3.4], [0.8, 6.6]], base = FOOT);
    translate([CHANCEL - 0.5, MID + side * CHANCEL_HALF, 0]) rotate(side < 0 ? 0 : 180) buttress(0.75, [[1.15, 3.4], [0.8, 6.6]], base = FOOT);
  }
  dressed() for (side = [-1, 1], x = [NAVE[1] + 0.3 : 0.45 : CHANCEL - 0.7]) translate([x, MID + side * (CHANCEL_HALF + 0.06), LOW_EAVES - 0.3]) cube([0.16, 0.2, 0.18], center = true);
  // tiles along the ridge
  material("dark-red-sandstone") for (x = [NAVE[1] : 0.42 : CHANCEL - 0.8]) translate([x, MID - 0.05, LOW_RIDGE]) cube([0.3, 0.1, 0.26]);
}

// Two small gabled rooms beside the chancel, side by side, with their gables facing up the glen
SIDE_END = 21.7;
module room(from, to, eaves, ridge) let (mid = (from + to) / 2) {
  stone() translate([PORCH[1] - 0.2, 0, 0]) rotate([90, 0, 90]) linear_extrude(SIDE_END - PORCH[1] + 0.2)
    polygon([[from, FOOT], [to, FOOT], [to, eaves], [mid, ridge], [from, eaves]]);
  material("slate") translate([PORCH[1], 0, 0]) rotate([90, 0, 90]) linear_extrude(SIDE_END - PORCH[1] - 0.35)
    for (s = [-1, 1]) polygon([[mid, ridge + 0.02], [mid, ridge + 0.17], [mid + s * (to - from) / 2, eaves + 0.17], [mid + s * (to - from) / 2, eaves + 0.02]]);
  stone() for (s = [-1, 1]) hull() {
    translate([SIDE_END - 0.35, mid - 0.05, ridge + 0.02]) cube([0.42, 0.1, 0.3]);
    translate([SIDE_END - 0.35, mid + s * (to - from) / 2 - 0.05, eaves - 0.05]) cube([0.42, 0.1, 0.3]);
  }
  stone() translate([SIDE_END - 0.14, mid, ridge + 0.3]) sphere(0.16, $fn = 10);
}
part("vestry") {
  openings() {
    room(-2.4, 0.4, 4.4, 5.8);
    back(SIDE_END, -1, -0.2) opening("pointed", 1, 2.7, depth = 0.35, fill = "dark-timber", sides = "granite", ring = "weathered-stone", ring_width = 0.2, proud = 0.03);
    east(19.4, -2.4, 1.7) two_lights(1.2, 2.3);
  }
  east(19.4, -2.4, 1.7) bars(1.2, 2.3);
  difference() {
    room(0.4, 2.9, 4.6, 5.9);
    material("weathered-stone") back(SIDE_END, 1.65, 4.1) rose_hole(0.45);
  }
  back(SIDE_END, 1.65, 4.1) translate([0, 0.2, 0]) rotate([90, 0, 0]) {
    dressed() linear_extrude(0.22) difference() { circle(0.55, $fn = 30); circle(0.45, $fn = 30); }
    dressed() linear_extrude(0.12) { difference() { circle(0.15, $fn = 16); circle(0.1, $fn = 16); } for (a = [0 : 72 : 359]) rotate(a) translate([0.29, 0]) difference() { circle(0.17, $fn = 14); circle(0.125, $fn = 14); } }
    material("shadow") translate([0, 0, -0.1]) linear_extrude(0.05) circle(0.45, $fn = 30);
  }
  stone() translate([SIDE_END - 0.4, -2.4, 0]) buttress(0.6, [[0.6, 2.6], [0.4, 3.9]], base = FOOT);
  material("lead") for (y = [0.4, 2.8]) translate([SIDE_END + 0.08, y, FOOT]) cylinder(r = 0.07, h = 4.4 - FOOT, $fn = 8);
}

part("porch") {
  openings() {
    stone() box([PORCH[0], PORCH_OUT, FOOT], [PORCH[1], -0.4, 6.6]);
    east(14.5, PORCH_OUT, -0.2) opening("pointed", 1.7, 3.3, depth = 0.7, fill = "dark-timber", sides = "weathered-stone", ring = "weathered-stone", ring_width = 0.4, proud = 0.08);
  }
  stone() box([PORCH[0], -0.5, 0], [PORCH[1], 2.8, 6.6]);
  // smooth later stone at the top, under a low lead roof
  dressed() box([PORCH[0] - 0.08, PORCH_OUT - 0.08, 4.75], [PORCH[1] + 0.08, 2.6, 4.95]);
  dressed() box([PORCH[0] - 0.12, PORCH_OUT - 0.12, 6.4], [PORCH[1] + 0.12, 2.6, 6.62]);
  material("lead") hull() {
    translate([PORCH[0] - 0.25, PORCH_OUT - 0.25, 6.6]) cube([PORCH[1] - PORCH[0] + 0.5, 4.7, 0.1]);
    translate([14.45, -2.95, 7.7]) cube([0.1, 0.1, 0.05]);
  }
  material("lead") box([PORCH[0], -1, 6.5], [PORCH[1], 2.6, 6.68]);
  dressed() for (x = [PORCH[0] - 0.12, PORCH[1] - 0.18]) box([x, PORCH_OUT - 0.12, FOOT], [x + 0.3, PORCH_OUT + 0.3, 0.6]);
  stone() for (x = [PORCH[0] + 0.45, PORCH[1] - 0.45]) translate([x, PORCH_OUT, 0]) buttress(0.8, [[0.7, 2.2], [0.4, 4.4]], base = FOOT);
}

// The belfry, a shelter of its own on the grass. Where it stands is a guess, from what can be seen behind it in a photograph
part("belfry") translate([33, -9, 1.35]) {
  green = "green-paint";
  W = 3.4; D = 2.6; H = 2.5; TOP = 4.2;
  material(green) {
    for (x = [0, W], y = [0, D]) box([x - 0.09, y - 0.09, -0.6], [x + 0.09, y + 0.09, H]);
    for (y = [0, D]) box([-0.5, y - 0.07, H - 0.18], [W + 0.5, y + 0.07, H]);
    for (x = [0, W]) box([x - 0.07, -0.3, H - 0.18], [x + 0.07, D + 0.3, H]);
    // struts at the corners, and the braces of the gables
    for (y = [0, D], s = [0, 1]) {
      bar([s ? W : 0, y, H - 0.9], [s ? W - 0.7 : 0.7, y, H - 0.1], 0.12);
      bar([s ? W : 0, y, 0.9], [s ? W - 0.75 : 0.75, y, -0.05], 0.12);
    }
    for (x = [-0.4, W + 0.4]) {
      for (s = [-1, 1]) { bar([x, D / 2 + s * (D / 2 + 0.45), H - 0.15], [x, D / 2, TOP - 0.05], 0.15); bar([x, D / 2, H], [x, D / 2 + s * 0.7, H + 0.95], 0.08); }
      box([x - 0.05, D / 2 - 0.05, H], [x + 0.05, D / 2 + 0.05, TOP - 0.2]);
      box([x - 0.05, -0.3, H - 0.1], [x + 0.05, D + 0.3, H + 0.05]);
    }
  }
  material("brown-clay-tile") for (s = [-1, 1]) translate([-0.55, 0, 0]) rotate([90, 0, 90]) linear_extrude(W + 1.1)
    polygon([[D / 2, TOP], [D / 2, TOP + 0.12], [D / 2 + s * (D / 2 + 0.55), H - 0.15], [D / 2 + s * (D / 2 + 0.55), H - 0.27]]);
  material("brown-clay-tile") for (x = [-0.45 : 0.24 : W + 0.5], s = [-1, 1]) bar([x, D / 2, TOP + 0.13], [x, D / 2 + s * (D / 2 + 0.55), H - 0.13], 0.09);
  // the bell, its headstock and wheel, on a frame of iron
  material("black-iron") {
    translate([W / 2 - 0.2, D / 2, 0.55]) turned([[0.62, 0], [0.6, 0.1], [0.5, 0.25], [0.42, 0.55], [0.38, 0.85], [0.27, 1], [0.1, 1.05]], sides = 28);
    translate([W / 2 + 0.75, D / 2, 1.75]) rotate([0, 90, 0]) rotate_extrude($fn = 36) translate([0.8, 0]) square([0.06, 0.08], center = true);
    for (a = [0 : 45 : 135]) translate([W / 2 + 0.75, D / 2, 1.75]) rotate([a, 0, 0]) box([-0.02, -0.8, -0.02], [0.02, 0.8, 0.02]);
    for (x = [W / 2 - 1.05, W / 2 + 0.95], s = [-1, 1]) bar([x, D / 2 + s * 0.65, -0.1], [x, D / 2, 1.8], 0.1);
    bar([W / 2 - 1.2, D / 2, 1.78], [W / 2 + 1.1, D / 2, 1.78], 0.08);
  }
  material(green) box([W / 2 - 0.85, D / 2 - 0.2, 1.62], [W / 2 + 0.45, D / 2 + 0.2, 2.1]);
  // netting round it
  material("iron") for (y = [0, D]) { for (x = [0.3 : 0.3 : W - 0.1]) box([x - 0.004, y - 0.004, 0], [x + 0.004, y + 0.004, 1.9]); for (z = [0.1 : 0.3 : 1.9]) box([0, y - 0.004, z], [W, y + 0.004, z + 0.008]); }
  material("iron") for (x = [0, W]) { for (y = [0.3 : 0.3 : D - 0.1]) box([x - 0.004, y - 0.004, 0], [x + 0.004, y + 0.004, 1.9]); for (z = [0.1 : 0.3 : 1.9]) box([x - 0.004, 0, z], [x + 0.004, D, z + 0.008]); }
}

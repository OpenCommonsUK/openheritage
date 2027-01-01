use <openheritage-1.scad>

// The stable courtyard and the riding school behind it. The plan and the heights are from the laser survey. The windows,
// the doors, the arches and the cupola are drawn from photographs. The front with the arch faces minus y. The side
// towards minus x was measured from a photograph of it.
OUTER = [[-6.3, -17.2], [36.3, 23]];
COURT = [[1.8, -8.6], [28, 14.8]];
PARAPET = 8;                // on the outside
ROOF_FROM = 7.35;           // the lead behind it
COURT_EAVES = 7.1;
RIDGE = 9.15;
RIDGES = [[-2.4, -13], [32.3, 19]];
MIDDLE = 15;                // of the front
GABLE = 8.6;                // width of the middle of the front
GABLE_FRONT = -17.9;
GABLE_RIDGE = 9.6;
STAIRS = [[1.8, -8.6], [5.4, -5]];   // the blocks in the corners of the courtyard
SCHOOL = [[-13.4, 22], [-0.1, 53]];
SCHOOL_EAVES = 6.5;
SCHOOL_RIDGE = 10.8;
COTTAGE = [[-0.3, 22.9], [3.7, 28.6]];
PORCH = [[0.6, 28.5], [3.7, 31.7]];
CUPOLA_AT = [15, -13.8];
CUPOLA_TOP = 13.6;
WEATHERVANE = 16.5;
LOWER = [1.35, 0.75, 2.3];     // windows: width, sill and height
UPPER = [1.35, 4.2, 1.6];
COURT_LOWER = [1.25, 1, 1.75];
BAND = [3.4, 3.65];
CORNICE = [6.4, 6.8];
SIDE_BAYS = 10;
SIDE_MARGIN = 0.84;            // from a corner to the middle of the nearest window, in bays
SIDE_DOORS = [1, 5, 8];        // counted from the end nearest the riding school
NORTH_ARCH = 15;
STONE = "dark-stone";

module four_ranges() difference() {
  translate(OUTER[0]) square(OUTER[1] - OUTER[0]);
  translate(COURT[0]) square(COURT[1] - COURT[0]);
}
module bays(from, to, count, margin = 0.5) let (length = norm(to - from), gap = length / (count - 1 + 2 * margin)) stand(from, to)
  for ($bay = [0 : count - 1]) translate([gap * ($bay + margin), 0, 0]) children();
// White wooden frames with a post in the middle and small panes.
module window(row) translate([0, 0, row[1]]) {
  opening("flat", row[0], row[2], depth = 0.16, fill = "shadow", sides = "brick", sill = STONE);
  if (!$hole) material("white-paint") {
    rows = round(row[2] / 0.29);
    for (x = [-1, 0, 1]) box([x * (row[0] / 2 - 0.05) - 0.05, 0.05, 0], [x * (row[0] / 2 - 0.05) + 0.05, 0.16, row[2]]);
    for (z = [0, row[2] - 0.1]) box([-row[0] / 2, 0.05, z], [row[0] / 2, 0.16, z + 0.1]);
    for (x = [-1.5, -0.5, 0.5, 1.5]) if (abs(x) < 1) box([x * row[0] / 2 - 0.015, 0.1, 0], [x * row[0] / 2 + 0.015, 0.16, row[2]]);
    for (i = [1 : rows - 1]) let (z = row[2] * i / rows, half = row[2] > 2 && i == rows / 2 ? 0.045 : 0.015) box([-row[0] / 2, 0.1, z - half], [row[0] / 2, 0.16, z + half]);
  }
}
// Double doors of green boards, with panes over them.
module doorway() {
  opening("flat", 1.7, 3, depth = 0.25, fill = "sage-paint", ring = STONE, ring_width = 0.25);
  if (!$hole) {
    material("shadow") box([-0.75, 0.22, 2.15], [0.75, 0.3, 2.9]);
    material("sage-paint") {
      for (i = [-2 : 2]) box([0.3 * i - 0.02, 0.19, 2.15], [0.3 * i + 0.02, 0.25, 2.9]);
      box([-0.75, 0.19, 2.5], [0.75, 0.25, 2.54]);
      box([-0.85, 0.17, 2.05], [0.85, 0.25, 2.17]);
    }
    material("shadow") box([-0.01, 0.23, 0], [0.01, 0.25, 2.05]);
  }
}
module front_bays() {      // the two halves of the front, where the third bay on the left and the second on the right are doors
  bays(OUTER[0], [MIDDLE - GABLE / 2, OUTER[0][1]], 4) children();
  bays([MIDDLE + GABLE / 2, OUTER[0][1]], [OUTER[1][0], OUTER[0][1]], 4) children();
}
module court_side() { window(UPPER); if ($bay == 3) opening("flat", 1.05, 2.5, depth = 0.15, fill = "sage-paint", sides = "brick"); else window(COURT_LOWER); }
module west_side() bays([OUTER[0][0], OUTER[1][1]], OUTER[0], SIDE_BAYS, SIDE_MARGIN) children();
module east_side() bays([OUTER[1][0], OUTER[0][1]], OUTER[1], SIDE_BAYS, SIDE_MARGIN) children();
module keystone(top) translate([0, -0.03, top]) slab(0.1, 0.05) polygon([[-0.09, 0], [0.09, 0], [0.13, 0.36], [-0.13, 0.36]]);
module hood() box([-1.25, -0.4, BAND[1] - 0.25], [1.25, 0.05, BAND[1] + 0.02]);
module details() { keystone(UPPER[1] + UPPER[2]); if (len(search($bay, SIDE_DOORS)) == 0) keystone(LOWER[1] + LOWER[2]); }
module door_gaps() {       // seen from above
  length = OUTER[1][1] - OUTER[0][1];
  for (d = SIDE_DOORS) let (along = length * (d + SIDE_MARGIN) / (SIDE_BAYS - 1 + 2 * SIDE_MARGIN)) {
    translate([OUTER[0][0], OUTER[1][1] - along]) rotate(90) children();
    translate([OUTER[1][0], OUTER[0][1] + along]) rotate(90) children();
  }
  for (x = [OUTER[0][0], MIDDLE + GABLE / 2]) translate([x + (MIDDLE - GABLE / 2 - OUTER[0][0]) * 0.375, OUTER[0][1]]) children();
}
module gable_windows() translate([MIDDLE, GABLE_FRONT, 0]) for (x = [-3.1, 0, 3.1]) translate([x, 0, 0]) children();

openings() {
  material("brick") {
    translate([0, 0, -0.7]) linear_extrude(COURT_EAVES + 0.7) four_ranges();
    translate([0, 0, COURT_EAVES - 0.01]) linear_extrude(PARAPET - COURT_EAVES) difference() {
      translate(OUTER[0]) square(OUTER[1] - OUTER[0]);
      translate(OUTER[0] + [0.35, 0.35]) square(OUTER[1] - OUTER[0] - [0.7, 0.7]);
    }
    box([MIDDLE - GABLE / 2, GABLE_FRONT, -0.7], [MIDDLE + GABLE / 2, -16, PARAPET - 0.4]);
    for (x = [STAIRS[0][0], 28 - 3.6]) box([x, STAIRS[0][1] - 0.1, -0.7], [x + 3.6, STAIRS[1][1], COURT_EAVES + 0.2]);
  }
  front_bays() { window(UPPER); if ($bay == 1) doorway(); else window(LOWER); }
  west_side() { window(UPPER); if (len(search($bay, SIDE_DOORS)) > 0) doorway(); else window(LOWER); }
  east_side() { window(UPPER); if (len(search($bay, SIDE_DOORS)) > 0) doorway(); else window(LOWER); }
  gable_windows() window(UPPER);
  translate([MIDDLE, GABLE_FRONT, 0]) {
    for (x = [-3.1, 3.1]) translate([x, 0, 0]) window(LOWER);
    opening("round", 2.7, 3.55, depth = 12, ring = STONE, ring_width = 0.5, sides = "brick");
  }
  // The side towards the yard is nearly blank.
  translate([0, OUTER[1][1], 0]) rotate(180) {
    translate([-6.4, 0, 0]) window(UPPER);
    translate([-4.5, 0, 0]) opening("flat", 1.1, 2.9, depth = 0.2, fill = "door", sides = "brick");
    translate([-NORTH_ARCH, 0, 0]) opening("segmental", 2.9, 3.4, depth = 9, sides = "brick");
  }
  // The courtyard.
  bays([COURT[0][0], COURT[1][1]], COURT[1], 9) {
    window(UPPER);
    if ($bay == 4) opening("segmental", 2.9, 3.2, depth = 0.01, sides = "brick", rise = 0.9);
    else if ($bay == 3 || $bay == 5) opening("segmental", 1.9, 3, depth = 0.15, fill = "sage-paint", sides = "brick", rise = 0.2);
    else if ($bay == 8) opening("flat", 1.05, 2.5, depth = 0.15, fill = "sage-paint", sides = "brick");
    else window(COURT_LOWER);
  }
  bays([COURT[0][0], STAIRS[1][1]], [COURT[0][0], COURT[1][1]], 6) court_side();
  bays(COURT[1], [COURT[1][0], STAIRS[1][1]], 6) court_side();
  // No photograph shows the side behind the front, so its windows are a guess.
  bays([28 - 3.6, COURT[0][1]], [STAIRS[1][0], COURT[0][1]], 7) { window(UPPER); if ($bay != 3) window(COURT_LOWER); }
}
// Roofs with a slope each way, joined at the corners.
material("dark-clay-tile") difference() {
  hull() {
    translate([0, 0, ROOF_FROM]) translate(OUTER[0] + [0.4, 0.4]) cube([OUTER[1][0] - OUTER[0][0] - 0.8, OUTER[1][1] - OUTER[0][1] - 0.8, 0.02]);
    translate([RIDGES[0][0], RIDGES[0][1], RIDGE]) cube([RIDGES[1][0] - RIDGES[0][0], RIDGES[1][1] - RIDGES[0][1], 0.01]);
  }
  hull() {
    translate([COURT[0][0] - 0.3, COURT[0][1] - 0.3, COURT_EAVES + 0.05]) cube([COURT[1][0] - COURT[0][0] + 0.6, COURT[1][1] - COURT[0][1] + 0.6, 0.01]);
    translate([RIDGES[0][0], RIDGES[0][1], RIDGE]) cube([RIDGES[1][0] - RIDGES[0][0], RIDGES[1][1] - RIDGES[0][1], 1]);
  }
  translate([COURT[0][0] - 0.3, COURT[0][1] - 0.3, 5]) cube([COURT[1][0] - COURT[0][0] + 0.6, COURT[1][1] - COURT[0][1] + 0.6, 3]);
}
material(STONE) {
  for (band = [[0.12, -0.7, 0.6], [0.08, BAND[0], BAND[1]], [0.14, CORNICE[0], CORNICE[0] + 0.2], [0.34, CORNICE[0] + 0.2, CORNICE[1]], [0.05, PARAPET - 0.08, PARAPET + 0.05]]) translate([0, 0, band[1]]) linear_extrude(band[2] - band[1]) difference() {
    union() {
      translate(OUTER[0] - [band[0], band[0]]) square(OUTER[1] - OUTER[0] + 2 * [band[0], band[0]]);
      translate([MIDDLE - GABLE / 2 - band[0], GABLE_FRONT - band[0]]) square([GABLE + 2 * band[0], band[1] > 7 ? 0 : 1]);
    }
    translate(OUTER[0] + [0.3, 0.3]) square(OUTER[1] - OUTER[0] - [0.6, 0.6]);
    if (band[1] < 5) {
      translate([MIDDLE - 1.8, GABLE_FRONT - 1]) square([3.6, 2]);
      translate([NORTH_ARCH - 1.45, OUTER[1][1] - 1]) square([2.9, 2]);
      if (band[1] < 1) door_gaps() square([2.1, 1.4], center = true);
    }
  }
  // Corner stones, which the middle of the front has too.
  for (c = [[MIDDLE - GABLE / 2 + 0.4, GABLE_FRONT + 0.4], [MIDDLE + GABLE / 2 - 0.4, GABLE_FRONT + 0.4], OUTER[0], [OUTER[1][0], OUTER[0][1]], OUTER[1], [OUTER[0][0], OUTER[1][1]]]) translate(c) for (i = [0 : 15]) let (long = i % 2 == 0 ? 0.47 : 0.43) translate([0, 0, 0.62 + 0.37 * i]) linear_extrude(0.33) square([2 * long, 2 * long], center = true);
  front_bays() { keystone(UPPER[1] + UPPER[2]); if ($bay != 1) keystone(LOWER[1] + LOWER[2]); else hood(); }
  for (i = [0, 1]) {
    if (i == 0) west_side() details(); else east_side() details();
  }
  gable_windows() keystone(UPPER[1] + UPPER[2]);
  // A thin band round the courtyard
  translate([0, 0, 3.4]) linear_extrude(0.12) difference() { translate(COURT[0] - [0.01, 0.01]) square(COURT[1] - COURT[0] + [0.02, 0.02]); translate(COURT[0] + [0.05, 0.05]) square(COURT[1] - COURT[0] - [0.1, 0.1]); }
  // The gable over the arch.
  translate([MIDDLE, GABLE_FRONT, 0]) slab(0.5, 0.3) difference() {
    polygon([[-GABLE / 2 - 0.4, CORNICE[1] - 0.02], [GABLE / 2 + 0.4, CORNICE[1] - 0.02], [0, GABLE_RIDGE]]);
    polygon([[-GABLE / 2 + 0.7, CORNICE[1] + 0.12], [GABLE / 2 - 0.7, CORNICE[1] + 0.12], [0, GABLE_RIDGE - 0.35]]);
  }
}
material("brick") translate([MIDDLE, GABLE_FRONT + 0.05, 0]) slab(2.4) polygon([[-GABLE / 2 - 0.1, CORNICE[1] - 0.1], [GABLE / 2 + 0.1, CORNICE[1] - 0.1], [0, GABLE_RIDGE - 0.1]]);
// Big stones, long and short by turns, stand out round the arch.
material(STONE) translate([MIDDLE, GABLE_FRONT, 0]) {
  for (side = [-1, 1], i = [0 : 4]) let (wide = i % 2 == 0 ? 0.75 : 0.5, x = side * (1.35 + wide / 2)) translate([0, 0, 0.44 * i]) box([x - wide / 2, -0.12, 0.01], [x + wide / 2, 0.05, 0.41]);
  translate([0, 0, 2.2]) for (k = [0 : 10]) let (long = k == 5 ? 0.95 : k % 2 == 0 ? 0.75 : 0.5) rotate([0, -90 + (k + 0.5) * 180 / 11, 0]) translate([-0.17, k == 5 ? -0.2 : -0.12, 1.36]) cube([0.34, k == 5 ? 0.25 : 0.17, long]);
}
// The doors stand open under the arch, folded back against its sides.
material("door") for (side = [-1, 1]) translate([MIDDLE + side * 1.27, GABLE_FRONT, 0]) box([-0.05, 0.2, 0.02], [0.05, 1.6, 2.9]);
// A plain white dial with thin black figures
translate([MIDDLE, GABLE_FRONT - 0.02, 7.95]) {
  material("white-paint") slab(0.1) circle(d = 1.35, $fn = 32);
  material("black-iron") for (h = [0 : 30 : 330]) slab(0.02, 0.01) rotate(h) translate([-0.012, 0.5]) square([0.024, 0.1]);
  clock_hands() { material("black-iron") clock_hand(0.32, 0.05, 0.06, out = 0.015); material("black-iron") clock_hand(0.5, 0.035, 0.08, out = 0.04); }
}

material("lead") {
  for (x = [STAIRS[0][0], 28 - 3.6]) box([x - 0.05, STAIRS[0][1] - 0.1, COURT_EAVES + 0.15], [x + 3.65, STAIRS[1][1] + 0.05, COURT_EAVES + 0.25]);
  translate([MIDDLE, GABLE_FRONT + 0.3, 0]) slab(2.2) polygon([[-GABLE / 2 - 0.3, CORNICE[1] - 0.02], [GABLE / 2 + 0.3, CORNICE[1] - 0.02], [0, GABLE_RIDGE - 0.02]]);
}
// Lead rainwater pipes with square tops, on the two sides that show.
module pipe() { bar([0, -0.12, -0.6], [0, -0.12, 6.1], 0.12); box([-0.2, -0.32, 5.9], [0.2, 0, 6.35]); }
material("lead") {
  bays([OUTER[0][0], OUTER[1][1]], OUTER[0], SIDE_BAYS, SIDE_MARGIN) if ($bay == 2 || $bay == 9) translate([2, 0, 0]) pipe();
  for (x = [MIDDLE - GABLE / 2 - 2.6, MIDDLE + GABLE / 2 + 2.6]) translate([x, OUTER[0][1], 0]) pipe();
}
// The cupola.
module eight_sided(radius, low, high) translate([CUPOLA_AT[0], CUPOLA_AT[1], low]) rotate(22.5) cylinder(r = radius, h = high - low, $fn = 8);
material("lead") {
  translate([CUPOLA_AT[0] - 1.6, CUPOLA_AT[1] - 1.6, 8]) cube([3.2, 3.2, 1.9]);
  translate([CUPOLA_AT[0], CUPOLA_AT[1], CUPOLA_TOP - 1.35]) turned([[1.62, 0], [1.56, 0.4], [1.35, 0.85], [0.95, 1.15], [0.4, 1.32], [0, 1.36]], sides = 8);
}
material("white-paint") {
  difference() {
    eight_sided(1.4, 9.85, CUPOLA_TOP - 1.6);
    for (turn = [0 : 45 : 315]) translate([CUPOLA_AT[0], CUPOLA_AT[1], 0]) rotate(turn) translate([0, -1.3, 10.3]) slab(0.3, 0.2) arch("flat", 0.8, 1.45);
  }
  eight_sided(1.6, CUPOLA_TOP - 1.62, CUPOLA_TOP - 1.32);
}
// Louvres over small panes, with a rail between them
material("louvres") eight_sided(1.27, 11.35, CUPOLA_TOP - 1.65);
material("leaded-window") eight_sided(1.27, 9.9, 11.3);
material("white-paint") eight_sided(1.34, 11.25, 11.4);
material("gold-paint") translate([CUPOLA_AT[0], CUPOLA_AT[1], CUPOLA_TOP + 0.45]) sphere(r = 0.3, $fn = 16);
material("iron") {
  bar([CUPOLA_AT[0], CUPOLA_AT[1], CUPOLA_TOP], [CUPOLA_AT[0], CUPOLA_AT[1], WEATHERVANE], 0.06);
  bar([CUPOLA_AT[0] - 0.5, CUPOLA_AT[1], WEATHERVANE - 0.35], [CUPOLA_AT[0] + 0.5, CUPOLA_AT[1], WEATHERVANE - 0.35], 0.08);
}

// The riding school. Its side towards the yard is blank, and the other has a flat pillar between each pair of big windows.
openings() {
  house(SCHOOL[0], SCHOOL[1], SCHOOL_EAVES, SCHOOL_RIDGE, walls = "brick", roof = "dark-clay-tile", along = "y");
  bays([SCHOOL[0][0], SCHOOL[1][1]], SCHOOL[0], 5) translate([0, 0, 3.2]) opening("flat", 3.4, 1.9, depth = 0.15, fill = "sash-window", sill = STONE, sides = "brick");
  stand([SCHOOL[1][0], SCHOOL[1][1]], [SCHOOL[0][0], SCHOOL[1][1]]) translate([6.65, 0, 0]) opening("segmental", 3.2, 4, depth = 0.4, fill = "door", ring = STONE, ring_width = 0.35);
}
material("brick") for (i = [0 : 5]) let (y = SCHOOL[0][1] + 0.3 + i * (SCHOOL[1][1] - SCHOOL[0][1] - 0.6) / 5)
  box([SCHOOL[0][0] - 0.15, y - 0.35, -0.6], [SCHOOL[0][0] + 0.1, y + 0.35, SCHOOL_EAVES - 0.15]);
// The little house in the corner beside it, with a chimney in its gable, and a porch with a round window.
openings() {
  house(COTTAGE[0], COTTAGE[1], 5.7, 7.3, walls = "brick", roof = "dark-clay-tile", along = "y");
  house(PORCH[0], PORCH[1], 4, 4.9, walls = "brick", roof = "dark-clay-tile", along = "y");
  stand([COTTAGE[1][0], COTTAGE[0][1]], COTTAGE[1]) {
    translate([3.4, 0, 1]) opening("flat", 0.9, 1.4, fill = "sash-window", sides = "brick", sill = STONE);
    translate([3.4, 0, 4.1]) opening("flat", 1, 1.2, fill = "sash-window", sides = "brick", sill = STONE);
    translate([1.5, 0, 0]) opening("flat", 0.95, 2.3, depth = 0.3, fill = "shadow", sides = "brick");
  }
  translate([(PORCH[0][0] + PORCH[1][0]) / 2, PORCH[1][1], 0]) rotate(180) {
    translate([-0.25, 0, 0]) opening("flat", 0.9, 2, fill = "timber", ring = STONE, ring_width = 0.12);
  }
}
translate([(PORCH[0][0] + PORCH[1][0]) / 2, PORCH[1][1], 3.1]) rotate(180) {
  material("glass") slab(0.1, 0.02) circle(d = 0.75, $fn = 20);
  material("brick") slab(0.1, 0.05) difference() { circle(d = 1, $fn = 20); circle(d = 0.75, $fn = 20); }
}
material("brick") {
  box([1.1, 27.9, 6], [2.4, 28.75, 9.1]);
  box([1, 27.8, 8.75], [2.5, 28.85, 8.95]);
}
// Staddle stones along the grass in front: a guess at how many and where
for (x = [-3, 1.5, 6, 22, 27, 32]) translate([x, -21.6, 0]) material("darkened-stone") scale(0.8) { turned([[0.2, -0.5], [0.13, 0.45], [0, 0.45]], sides = 10); translate([0, 0, 0.45]) turned([[0.1, 0], [0.33, 0.06], [0.3, 0.18], [0.12, 0.28], [0, 0.3]], sides = 12); }

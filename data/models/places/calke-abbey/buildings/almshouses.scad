use <openheritage-1.scad>

// A terrace of seven almshouses. Plan and heights are from the laser survey, and the front is drawn from photographs.
// The front faces minus y, which is west, and the back has a long, low roof.
ENDS = [-15.6, 17];
FRONT = -4.1;
BACK = 0.8;
EAVES = 4.5;
RIDGE = 7;
OUTSHUT = [2.8, 2.1, 3.3];    // how far back, and the heights of its roof
MIDDLE = 0.8;
BAYS = 9;
GAP = (ENDS[1] - ENDS[0]) / BAYS;
WINDOW = [1.15, 1.3];
SILLS = [0.85, 2.72];
DOORS = [1, 2, 4, 5, 7, 8];    // which gaps between the bays they stand in, partly hidden by a hedge in the photograph
CHIMNEYS = [-15.1, -7, 1, 7.6, 16.5];

// Two lights in white frames, each with a small pane over a big one.
module window() {
  opening("flat", WINDOW[0], WINDOW[1], fill = "shadow", sides = "white-paint", sill = "white-paint");
  if (!$hole) material("white-paint") {
    for (x = [-WINDOW[0] / 2 + 0.05, 0, WINDOW[0] / 2 - 0.05]) box([x - 0.05, 0.06, 0], [x + 0.05, 0.15, WINDOW[1]]);
    for (z = [0, WINDOW[1] * 0.68, WINDOW[1] - 0.09]) box([-WINDOW[0] / 2, 0.06, z], [WINDOW[0] / 2, 0.15, z + 0.09]);
  }
}
openings() {
  union() {
    house([ENDS[0], FRONT], [ENDS[1], BACK], EAVES, RIDGE, walls = "brick", roof = "dark-clay-tile");
    material("brick") translate([MIDDLE, FRONT - 0.2, 0]) slab(3) polygon([[-1.9, -0.5], [1.9, -0.5], [1.9, EAVES], [0, EAVES + 1.3], [-1.9, EAVES]]);
  }
  stand([ENDS[0], FRONT], [ENDS[1], FRONT]) {
    for (i = [0 : BAYS - 1], z = SILLS) if (i != 4) translate([GAP * (i + 0.5), 0, z]) window();
    for (i = DOORS) translate([GAP * i, 0, 0]) opening("flat", 0.95, 2.05, fill = "door", sides = "white-paint");
  }
  translate([MIDDLE, FRONT - 0.2, 0]) {
    for (z = SILLS) translate([-0.7, 0, z]) window();
    translate([0.9, 0, 0]) opening("flat", 0.9, 2.05, fill = "door", sides = "white-paint");
  }
}
lean_to([ENDS[0], BACK - 0.1], [ENDS[1], OUTSHUT[0]], OUTSHUT[1], OUTSHUT[2], walls = "brick", roof = "dark-clay-tile", up = "-y");
// The roof of the middle house, behind its gable
material("dark-clay-tile") translate([MIDDLE, FRONT + 0.05, 0]) slab(2.6) polygon([[-2.15, EAVES - 0.05], [2.15, EAVES - 0.05], [0, EAVES + 1.42]]);
// Orange brick over the windows and doors.
module lintel(wide, z) material("brick-lintel") translate([0, 0, z]) slab(0.02, 0.03) polygon([[-wide / 2 - 0.05, 0], [wide / 2 + 0.05, 0], [wide / 2 + 0.15, 0.27], [-wide / 2 - 0.15, 0.27]]);
stand([ENDS[0], FRONT], [ENDS[1], FRONT]) {
  for (i = [0 : BAYS - 1], z = SILLS) if (i != 4) translate([GAP * (i + 0.5), 0, 0]) lintel(WINDOW[0], z + WINDOW[1]);
  for (i = DOORS) translate([GAP * i, 0, 0]) lintel(0.95, 2.05);
}
// The porch at the middle door.
translate([MIDDLE + 0.9, FRONT - 0.2, 0]) {
  material("white-paint") for (side = [-1, 1]) translate([side * 0.7, -0.9, -0.3]) box([-0.05, -0.05, 0], [0.05, 0.05, 2.4]);
  material("dark-clay-tile") for (side = [0, 1]) mirror([side, 0, 0]) translate([0, 0.02, 0]) slab(0, 1.05) polygon([[0, 2.85], [0.95, 2.1], [0.95, 2.02], [0, 2.76]]);
}
material("ashlar") {
  // Corner stones and a tablet on the middle house
  for (side = [-1, 1], i = [0 : 10]) translate([MIDDLE + side * 1.9, FRONT - 0.2, 0.35 + i * 0.36]) box([-0.19 - 0.08 * (i % 2), -0.03, 0], [0.19 + 0.08 * (i % 2), 0.1, 0.33]);
  box([MIDDLE - 0.35, FRONT - 0.24, 4.55], [MIDDLE + 0.35, FRONT, 5.05]);
  box([ENDS[0] - 0.08, FRONT - 0.08, -0.5], [ENDS[1] + 0.08, FRONT + 0.2, 0.35]);
  box([ENDS[0] - 0.1, FRONT - 0.2, EAVES - 0.35], [ENDS[1] + 0.1, FRONT + 0.2, EAVES - 0.05]);
  translate([MIDDLE, FRONT - 0.2, 0]) slab(0.3, 0.12) difference() {
    polygon([[-2.2, EAVES - 0.1], [2.2, EAVES - 0.1], [0, EAVES + 1.45]]);
    polygon([[-1.5, EAVES + 0.1], [1.5, EAVES + 0.1], [0, EAVES + 1.15]]);
  }
}
for (x = CHIMNEYS) translate([x, -1.6, RIDGE - 0.6]) chimney([0.9, 0.6], 1.7);
// The hedge along the front gardens, with a gap for the path to the middle. Its height is judged from the photograph.
material("hedge") for (i = [0 : 88]) let (r = rands(0, 1, 3, i + 12), x = ENDS[0] + 0.37 * i) if (abs(x - MIDDLE) > 0.7)
  translate([x, FRONT - 4.2 + 0.2 * r[0], 0.55 - x * 0.02]) scale([0.42, 0.45 + 0.15 * r[1], 0.85 + 0.2 * r[2]]) sphere(r = 1, $fn = 7);

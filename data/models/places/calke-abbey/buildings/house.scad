use <openheritage-1.scad>

// The house. Its plan and heights are from the laser survey, every half metre. The windows, the portico, the pilasters
// and the mouldings are drawn from photographs, by counting how much of the measured height each takes up. The entrance
// front faces minus y. Zero is the lawn in front of it, and the ground behind the house is 4 to 5 metres higher.
PARAPET = 14.85;                 // the top of the balustrade
ROOF = 13.5;                     // flat lead behind it
CORNICE = [12.45, 13.5];         // from, to
STRING = [7.9, 8.2];             // the band under the upper windows
PLINTH = 0.5;
// Rows of windows: how wide, the sill and how high.
BASEMENT = [1.3, 0.85, 2.1];
MAIN = [1.3, 4.15, 3];
UPPER = [1.3, 9, 2.85];
PEDESTAL = 3.75;                 // the pilasters stand on these
CAPITAL = [10.3, 11.3];          // of the pilasters

// Each block of the house, from corner to corner.
BLOCKS = [
  [[-11.7, -22], [19.5, 18.7]],      // the middle
  [[-21.7, -24.4], [-10.4, -11.6]],  // west wing
  [[10.6, -24.4], [22, -15]],        // east wing
  [[-22.8, 6.6], [0, 18.7]],         // north-west
  [[10, 10], [23, 18.7]],            // north-east
];
COURT = [[-0.7, -0.2], [9, 10.3]];
COURT_SOUTH = [[-3.6, -2.4], [10.6, 0]];  // a lower strip of the courtyard

// Walls that are seen: from, to, how many windows across, whether they have the basement row, and what is at each end:
// a pilaster (1) or nothing (0).
WALLS = [
  [[-21.7, -24.4], [-10.4, -24.4], 3, true, [1, 1]],
  [[-10.4, -22], [10.6, -22], 7, true, [0, 0]],
  [[10.6, -24.4], [22, -24.4], 3, true, [1, 1]],
  [[22, -24.4], [22, -15], 2, true, [1, 1]],
  [[19.5, -15], [19.5, 10], 10, true, [0, 0]],
  [[23, 10], [23, 18.7], 2, true, [1, 1]],
  [[-21.7, -11.6], [-21.7, -24.4], 3, true, [1, 1]],
  [[-11.7, 6.6], [-11.7, -11.6], 5, true, [0, 0]],
  [[-22.8, 18.7], [-22.8, 6.6], 3, false, [1, 1]],
  [[-22.8, 6.6], [-11.7, 6.6], 3, true, [1, 0]],
  [[23, 18.7], [-10, 18.7], 9, false, [1, 0]],
];
// Blinds: which windows had a white one down when they were photographed (W), and which showed dark glass (D). In the
// order of WALLS, with the upper row first, then the main one and the basement. Walls without a photograph have none.
BLINDS = [
  ["WWW", "WDW", "WWW"], ["WWDDDWW", "WWDDDWW", "WWDDDWW"], ["WWD", "WWW", "WWW"], ["WW", "DD", "DD"],
  ["WDDWWWWWWW", "DWWWWWWWWW", "DDDDDWDDDD"], ["WW", "WW", "DD"], ["DWD", "DDD", "DDW"], ["DDDDD", "DDDDD", "DDDDD"],
  ["DDD", "DDD", "DDD"], ["DDD", "DDD", "DDD"], ["DDDDDDDDD", "DDDDDDDDD", "DDDDDDDDD"],
];
// Chimneys: x, y, and how wide each way.
CHIMNEYS = [
  [-8.5, 11.7, 2.4, 1.2], [13, 14.6, 1.2, 2.2], [15.5, 11.3, 2.6, 1.2], [-7.8, -6, 2.6, 1.3],
  [5.3, -6.6, 1.6, 1.6], [11.3, -7.8, 1.6, 2.2], [15, -1, 2.8, 1.4], [-10.8, -16, 1.6, 2.6],
];
CHIMNEY_TOP = 16.9;

// A brick stack with a stone cap and a row of pale pots along its longer side, as in the photograph from the front.
module capped_chimney(size, height) {
  material("brown-brick") box([-size[0] / 2, -size[1] / 2, 0], [size[0] / 2, size[1] / 2, height - 0.3]);
  material("weathered-stone") box([-size[0] / 2 - 0.1, -size[1] / 2 - 0.1, height - 0.35], [size[0] / 2 + 0.1, size[1] / 2 + 0.1, height]);
  material("buff-sandstone") for (i = [0 : 3]) translate(((i - 1.5) / 4) * (size[0] > size[1] ? [size[0], 0, 0] : [0, size[1], 0]) + [0, 0, height - 0.01])
    cylinder(d1 = 0.34, d2 = 0.28, h = 0.7, $fn = 8);
}

// The stone balcony along the east side, on piers between the windows.
BALCONY = [3.1, 3.4];
BALCONY_OUT = 1.25;

// The portico. Its columns stand on a porch with three doorways.
PORTICO = [-5.05, 5.05];
PORTICO_FRONT = -24.5;
PODIUM = 4.15;
DOORWAYS = [-2.95, 0, 2.95];
DOORWAY = [1.6, 2.95];            // how wide and high
COLUMNS = [-4.45, -1.48, 1.48, 4.45];
COLUMN = 0.43;                    // radius at the foot
COLUMN_TOP = 11.75;
PORTICO_EAVES = 13.45;
PORTICO_RIDGE = 15.3;

module plan(more = 0) offset(delta = more) for (b = BLOCKS) translate(b[0]) square(b[1] - b[0]);
module court(more = 0) for (c = [COURT, COURT_SOUTH]) translate(c[0] - [more, more]) square(c[1] - c[0] + [2 * more, 2 * more]);
module ring(low, high, out, thick = 0.4) translate([0, 0, low]) linear_extrude(high - low) difference() {
  plan(out);
  plan(-thick);
}
function long(wall) = norm(wall[1] - wall[0]);
// Windows stand between the pilasters, where a wall has them.
function bays(wall) = [wall[4][0] * 1.35, long(wall) - wall[4][1] * 1.35];
module each_bay(wall) let (b = bays(wall), gap = (b[1] - b[0]) / wall[2]) stand(wall[0], wall[1])
  for (i = [0 : wall[2] - 1]) translate([b[0] + gap * (i + 0.5), 0, 0]) let ($bay = i) children();
module window(row) translate([0, 0, row[1]]) opening("flat", row[0], row[2], depth = 0.25, fill = "sash-window", ring = "ashlar", ring_width = 0.2, proud = 0.09, sill = "blackened-stone");
// The ears at the top of a window's surround, its keystone, and the sooty edge above them.
module dressing(row) translate([0, 0, row[1] + row[2]]) {
  material("ashlar") for (side = [-1, 1]) translate([side * (row[0] / 2 + 0.24), 0, 0]) box([-0.08, -0.09, -0.35], [0.08, 0.02, 0.2]);
  material("blackened-stone") {
    box([-0.17, -0.17, 0.01], [0.17, 0.02, 0.36]);
    box([-row[0] / 2 - 0.36, -0.13, 0.2], [row[0] / 2 + 0.36, 0.02, 0.27]);
  }
}
// A white blind behind the bars of a window. The bars are 3 panes wide and 4 high.
module blind(row) translate([0, 0.235, row[1]]) {
  material("white-paint") slab(0.05) translate([-row[0] / 2, 0]) square([row[0], row[2]]);
  material("ashlar") {
    for (n = [-1, 1]) box([n * row[0] / 6 - 0.012, -0.015, 0.05], [n * row[0] / 6 + 0.012, 0.01, row[2] - 0.05]);
    for (n = [1, 3, 5]) box([-row[0] / 2, -0.015, n * row[2] / 6 - (n == 3 ? 0.03 : 0.012)], [row[0] / 2, 0.01, n * row[2] / 6 + (n == 3 ? 0.03 : 0.012)]);
  }
}
for (w = [0 : len(WALLS) - 1], r = [0 : 2]) if (r < 2 || WALLS[w][3]) each_bay(WALLS[w]) if (BLINDS[w][r][$bay] == "W") blind([UPPER, MAIN, BASEMENT][r]);

// The yellower, rendered walls that look on to the courtyard on the west side.
module rendered() {
  box([-11.7, -11.6, -0.8], [-11.2, 7.1, CORNICE[0] + 0.1]);
  box([-21.2, 6.6, -0.8], [-11.2, 7.1, CORNICE[0] + 0.1]);
}
// The walls that face the weather, which are almost black.
module blackened(more = 0) {
  box([-21.7 - more, -24, -0.8 - more], [-21.4, -11.6 + more, CORNICE[0] + 0.1]);
  box([-22.8 - more, 7.1, -0.8 - more], [-22.5, 18.7 + more, CORNICE[0] + 0.1]);
  box([10.6 - more, -24, -0.8 - more], [10.9, -22 + more, CORNICE[0] + 0.1]);
}
// The stone is clean and pale low down, and up to the band in the middle of the front, but dark with weather above.
module clean() {
  box([-30, -30, -1], [30, 25, PEDESTAL]);
  box([-10.4, -23, PEDESTAL - 0.1], [10.6, -20, STRING[0]]);
}
module walls() difference() {
  translate([0, 0, -0.8]) linear_extrude(ROOF + 0.8) difference() {
    plan();
    court();
  }
  rendered();
  blackened(0.1);
}
openings() {
  union() {
    material("grinshill-stone") difference() { walls(); clean(); }
    material("grinshill-stone") intersection() { walls(); clean(); }
    material("blackened-stone") blackened();
    material("render") rendered();
  }
  for (wall = WALLS) each_bay(wall) window(MAIN);
  for (wall = WALLS) each_bay(wall) window(UPPER);
  for (wall = WALLS) if (wall[3]) each_bay(wall) window(BASEMENT);
}
for (wall = WALLS) each_bay(wall) {
  dressing(MAIN);
  dressing(UPPER);
  if (wall[3]) dressing(BASEMENT);
}
// The band under the upper windows stops short of the pilasters.
material("grinshill-stone") for (wall = WALLS) let (b = bays(wall), in = [wall[4][0] * 0.1, wall[4][1] * 0.1]) stand(wall[0], wall[1]) {
  box([b[0] + in[0], -0.14, STRING[0]], [b[1] - in[1], 0.05, STRING[1]]);
  box([b[0] + in[0], -0.2, STRING[1] - 0.12], [b[1] - in[1], 0.05, STRING[1] - 0.02]);
}

// The low flat-roofed block behind, and the strip of the courtyard that is higher than the rest.
material("brick") box([-22.8, 19.2, 0], [-10, 25.3, 8.1]);
material("lead") box([-22.6, 19.2, 8], [-10.2, 25.1, 8.25]);
material("paving") {
  box([COURT[0][0] - 0.1, COURT[0][1] - 0.1, -0.6], [COURT[1][0] + 0.1, COURT[1][1] + 0.1, 0.3]);
  box([COURT_SOUTH[0][0] - 0.1, COURT_SOUTH[0][1] - 0.1, -0.6], [COURT_SOUTH[1][0] + 0.1, COURT_SOUTH[1][1] + 0.1, 2.4]);
}
material("lead") translate([0, 0, ROOF - 0.05]) linear_extrude(0.12) difference() {
  plan(-0.3);
  court(0.1);
}
material("grinshill-stone") {
  ring(CORNICE[0], CORNICE[0] + 0.28, 0.12);
  ring(CORNICE[0] + 0.27, CORNICE[0] + 0.5, 0.26);
}
material("grinshill-stone") ring(-0.8, PLINTH, 0.14);
material("ashlar") {
  ring(CORNICE[0] + 0.49, CORNICE[0] + 0.68, 0.45);
}
material("blackened-stone") ring(CORNICE[0] + 0.67, CORNICE[1] - 0.12, 0.72);
material("lead") ring(CORNICE[1] - 0.13, CORNICE[1] + 0.02, 0.8);

// The balustrade, darker than the walls: turned balusters between solid blocks.
module baluster() turned([[0.08, 0], [0.12, 0.22], [0.055, 0.72]], sides = 4);
material("blackened-stone") {
  ring(CORNICE[1] + 0.01, CORNICE[1] + 0.3, 0, 0.34);
  ring(PARAPET - 0.32, PARAPET - 0.12, 0.02, 0.36);
  ring(PARAPET - 0.13, PARAPET, 0.08, 0.42);
  for (wall = WALLS) stand(wall[0], wall[1]) let (
    groups = max(1, round((long(wall) - 1.6) / 3.2)),
    group = (long(wall) - 1.6) / groups,
    count = floor((group - 0.55) / 0.38)
  ) {
    for (x = [0.4, long(wall) - 0.4]) translate([x, 0, 0]) box([-0.42, -0.03, CORNICE[1]], [0.42, 0.37, PARAPET - 0.1]);
    if (groups > 1) for (i = [1 : groups - 1]) translate([0.8 + group * i, 0, 0]) box([-0.25, -0.03, CORNICE[1]], [0.25, 0.37, PARAPET - 0.1]);
    for (i = [0 : groups - 1], j = [0 : count - 1])
      translate([0.8 + group * i + 0.275 + (group - 0.55) * (j + 0.5) / count, 0.17, CORNICE[1] + 0.29]) baluster();
  }
}

// A giant pilaster with grooves down it, on a tall pedestal, under a carved capital.
module pilaster(foot = "grinshill-stone", shaft = "grinshill-stone") {
  material(foot) {
    box([-0.78, -0.34, -0.8], [0.7, 0.1, PEDESTAL - 0.4]);
    box([-0.86, -0.42, PEDESTAL - 0.41], [0.78, 0.1, PEDESTAL - 0.12]);
    box([-0.72, -0.34, PEDESTAL - 0.13], [0.72, 0.1, PEDESTAL + 0.15]);
    box([-0.64, -0.28, PEDESTAL + 0.14], [0.64, 0.1, PEDESTAL + 0.32]);
  }
  material(shaft) {
    translate([0, 0, PEDESTAL + 0.31]) linear_extrude(CAPITAL[0] - PEDESTAL - 0.3) difference() {
      translate([-0.57, -0.22]) square([1.14, 0.3]);
      for (i = [-3 : 3]) translate([i * 0.152 - 0.045, -0.3]) square([0.09, 0.15]);
    }
  }
  material("blackened-stone") {
    box([-0.62, -0.28, -0.8], [0.62, -0.1, 0.5]);
    box([-0.62, -0.27, CAPITAL[0] - 0.02], [0.62, 0.1, CAPITAL[0] + 0.08]);
    hull() {
      box([-0.52, -0.22, CAPITAL[0]], [0.52, 0.1, CAPITAL[0] + 0.05]);
      box([-0.62, -0.32, CAPITAL[1] - 0.2], [0.62, 0.1, CAPITAL[1] - 0.15]);
    }
    // Two rows of leaves, and a scroll at each side
    for (i = [-1.5 : 1.5]) translate([i * 0.29, -0.24, CAPITAL[0] + 0.06]) leaf(0.24, 0.36);
    for (i = [-1 : 1]) translate([i * 0.32, -0.28, CAPITAL[0] + 0.34]) leaf(0.26, 0.38);
    for (side = [-1, 1]) translate([side * 0.58, -0.4, CAPITAL[1] - 0.24]) rotate([-90, 0, 0]) cylinder(r = 0.15, h = 0.45, $fn = 10);
    box([-0.72, -0.4, CAPITAL[1] - 0.16], [0.72, 0.1, CAPITAL[1]]);
    // The piece of moulding that the pilaster carries
    box([-0.58, -0.24, CAPITAL[1] - 0.01], [0.58, 0.1, CAPITAL[1] + 0.35]);
    box([-0.64, -0.32, CAPITAL[1] + 0.34], [0.64, 0.1, CAPITAL[1] + 0.48]);
    box([-0.58, -0.26, CAPITAL[1] + 0.47], [0.58, 0.1, CAPITAL[1] + 0.8]);
    box([-0.7, -0.42, CAPITAL[1] + 0.79], [0.7, 0.1, CORNICE[0] + 0.3]);
  }
}
module leaf(width, height) hull() {
  box([-width / 2, 0, 0], [width / 2, 0.1, 0.03]);
  box([-width * 0.3, -0.14, height - 0.05], [width * 0.3, 0.05, height]);
}
for (wall = WALLS) stand(wall[0], wall[1]) {
  // Those on the west side are as black as the walls
  west = wall[1][1] < wall[0][1];
  foot = west ? "blackened-stone" : "grinshill-stone";
  shaft = west ? "blackened-stone" : "grinshill-stone";
  if (wall[4][0] == 1) translate([0.74, 0, 0]) pilaster(foot, shaft);
  if (wall[4][1] == 1) translate([long(wall) - 0.74, 0, 0]) mirror([1, 0, 0]) pilaster(foot, shaft);
}
for (c = CHIMNEYS) translate([c[0], c[1], ROOF - 0.2]) capped_chimney([c[2], c[3]], CHIMNEY_TOP - ROOF + 0.1);
material("white-paint") translate([-1, -19.5, ROOF - 0.1]) cylinder(r1 = 0.07, r2 = 0.04, h = 6, $fn = 8);  // the flagpole

// The balcony on the east side.
stand([19.5, -15], [19.5, 10]) {
  material("grinshill-stone") {
    box([0, -BALCONY_OUT, BALCONY[0]], [25, 0.05, BALCONY[1]]);
    for (i = [0 : 10]) translate([min(max(i * 2.5, 0.3), 24.7), 0, 0]) {
      box([-0.28, -BALCONY_OUT + 0.15, -0.6], [0.28, 0.05, BALCONY[0] - 0.3]);
      box([-0.38, -BALCONY_OUT + 0.05, BALCONY[0] - 0.31], [0.38, 0.05, BALCONY[0] + 0.01]);
    }
  }
  material("iron") {
    for (z = [BALCONY[1] + 0.1, BALCONY[1] + 0.85]) translate([0, -BALCONY_OUT + 0.1, z]) box([0, 0, 0], [25, 0.04, 0.04]);
    for (x = [0.1 : 0.62 : 24.95]) translate([x, -BALCONY_OUT + 0.1, BALCONY[1] - 0.01]) box([-0.015, 0, 0], [0.015, 0.03, 0.88]);
  }
}

// The way in from the portico: a small gable on brackets over the middle window.
stand([-10.4, -22], [10.6, -22]) translate([10.5, 0, 0]) {
  material("ashlar") {
    for (side = [-1, 1]) translate([side * 1.05, 0, 0]) box([-0.15, -0.35, 6.9], [0.15, 0.05, 7.6]);
    translate([0, 0, 7.6]) slab(0.05, 0.45) polygon([[-1.5, 0], [1.5, 0], [1.5, 0.14], [0, 0.85], [-1.5, 0.14]]);
  }
}

module column() turned([[0.58, 0], [0.58, 0.12], [0.5, 0.18], [0.55, 0.3], [COLUMN, 0.4], [COLUMN, 2.8], [0.37, COLUMN_TOP - PODIUM - 0.62], [0.42, COLUMN_TOP - PODIUM - 0.58], [0.42, COLUMN_TOP - PODIUM - 0.2]], sides = 20);
PORCH_BACK = -22.1;
material("grinshill-stone") {
  // The porch: a wall with three doorways, whose piers have a groove down the middle
  translate([0, PORTICO_FRONT + 0.1, 0]) difference() {
    slab(0.9) translate([PORTICO[0] + 0.05, -0.8]) square([PORTICO[1] - PORTICO[0] - 0.1, PODIUM + 0.6]);
    for (x = DOORWAYS) translate([x, 0, -0.9]) box([-DOORWAY[0] / 2, -0.5, 0], [DOORWAY[0] / 2, 1.5, DOORWAY[1] + 0.9]);
    for (x = [-4.45, -1.48, 1.48, 4.45]) translate([x, 0, -0.9]) box([-0.05, -0.5, 0], [0.05, 0.14, DOORWAY[1] + 0.9]);
  }
  for (x = [PORTICO[0] + 0.05, PORTICO[1] - 0.95]) box([x, PORTICO_FRONT + 0.99, DOORWAY[1]], [x + 0.9, PORCH_BACK + 0.2, PODIUM - 0.2]);
}
// It is dark inside, and the front door is in the middle, between two lamps
material("shadow") box([PORTICO[0] + 0.9, PORCH_BACK - 0.35, 0.02], [PORTICO[1] - 0.9, PORCH_BACK - 0.2, PODIUM - 0.4]);
material("shadow") translate([0, PORCH_BACK - 0.36, 0.05]) slab(0.05, 0) translate([-0.75, 0]) square([1.5, 2.45]);
material("grinshill-stone") for (side = [-1, 1]) box([side * 0.95 - 0.18, PORCH_BACK - 0.42, 0], [side * 0.95 + 0.18, PORCH_BACK - 0.3, 2.75]);
material("grinshill-stone") {
  for (x = COLUMNS) translate([x, PORTICO_FRONT + 0.78, PODIUM]) {
    box([-0.62, -0.62, -0.05], [0.62, 0.62, 0.02]);
    column();
    box([-0.56, -0.5, COLUMN_TOP - PODIUM - 0.24], [0.56, 0.5, COLUMN_TOP - PODIUM - 0.1]);
    box([-0.6, -0.56, COLUMN_TOP - PODIUM - 0.11], [0.6, 0.56, COLUMN_TOP - PODIUM + 0.01]);
  }
  // Flat pilasters on the wall behind the end columns
  for (x = [COLUMNS[0], COLUMNS[3]]) box([x - 0.45, -22.2, PODIUM], [x + 0.45, -21.9, COLUMN_TOP]);
}
material("ashlar") {
  box([PORTICO[0] - 0.02, PORTICO_FRONT + 0.02, DOORWAY[1] + 0.12], [PORTICO[1] + 0.02, PORTICO_FRONT + 0.3, DOORWAY[1] + 0.22]);
  for (i = [0 : 12]) translate([PORTICO[0] + 0.35 + i * (PORTICO[1] - PORTICO[0] - 0.7) / 12, PORTICO_FRONT, 0]) box([-0.16, 0, 3.4], [0.16, 0.3, 3.75]);
  box([PORTICO[0] - 0.2, PORTICO_FRONT - 0.2, PODIUM - 0.32], [PORTICO[1] + 0.2, -21.9, PODIUM - 0.02]);
}
material("grinshill-stone") {
  box([PORTICO[0] + 0.12, PORTICO_FRONT + 0.2, COLUMN_TOP], [PORTICO[1] - 0.12, -21.9, COLUMN_TOP + 0.62]);
  box([PORTICO[0] + 0.02, PORTICO_FRONT + 0.1, COLUMN_TOP + 0.61], [PORTICO[1] - 0.02, -21.9, COLUMN_TOP + 0.75]);
  box([PORTICO[0] + 0.12, PORTICO_FRONT + 0.2, COLUMN_TOP + 0.74], [PORTICO[1] - 0.12, -21.9, COLUMN_TOP + 1.2]);
  box([PORTICO[0] - 0.25, PORTICO_FRONT - 0.15, COLUMN_TOP + 1.19], [PORTICO[1] + 0.25, -21.9, COLUMN_TOP + 1.45]);
  box([PORTICO[0] - 0.45, PORTICO_FRONT - 0.35, COLUMN_TOP + 1.44], [PORTICO[1] + 0.45, -21.9, PORTICO_EAVES + 0.03]);
}
// The gable above the columns: a flat middle, set well back behind its sloping edges.
MIDDLE = (PORTICO[0] + PORTICO[1]) / 2;
material("grinshill-stone") translate([0, PORTICO_FRONT + 0.35, 0]) slab(2.7) polygon([[PORTICO[0], PORTICO_EAVES], [PORTICO[1], PORTICO_EAVES], [MIDDLE, PORTICO_RIDGE - 0.2]]);
material("blackened-stone") for (edge = [[-0.35, 0.02], [-0.05, 0.3]]) translate([0, PORTICO_FRONT + edge[0], 0]) slab(0.6) difference() {
  polygon([[PORTICO[0] - 0.45, PORTICO_EAVES], [PORTICO[1] + 0.45, PORTICO_EAVES], [MIDDLE, PORTICO_RIDGE - 0.05]]);
  polygon([[PORTICO[0] + 0.45 + edge[1] * 3, PORTICO_EAVES - 0.1], [PORTICO[1] - 0.45 - edge[1] * 3, PORTICO_EAVES - 0.1], [MIDDLE, PORTICO_RIDGE - 0.32 - edge[1] * 0.9]]);
}
material("lead") translate([0, PORTICO_FRONT - 0.36, 0]) slab(4.6) polygon([[PORTICO[0] - 0.5, PORTICO_EAVES], [MIDDLE, PORTICO_RIDGE - 0.06], [PORTICO[1] + 0.5, PORTICO_EAVES], [PORTICO[1] + 0.5, PORTICO_EAVES + 0.06], [MIDDLE, PORTICO_RIDGE], [PORTICO[0] - 0.5, PORTICO_EAVES + 0.06]]);
// Two scrolls at the top of each column, seen from the front
material("blackened-stone") for (x = COLUMNS, side = [-1, 1]) translate([x + side * 0.5, PORTICO_FRONT + 0.28, COLUMN_TOP - 0.38]) rotate([-90, 0, 0]) cylinder(r = 0.27, h = 1, $fn = 16);

// Attingham Hall. Lengths are in metres. x runs along the entrance front, from the west to the east, and y runs back towards
// the courtyard. Zero is in the middle of the house, 18 m behind the front, at the height of the lawn. The lawn is 50.6 m
// above the sea, and the courtyard behind is two metres lower. Every wall, parapet, roof and chimney here is from the laser
// survey, unless a line says something else.

use <openheritage-1.scad>

// The main house, which is a U with its open side to the courtyard.
WALL_X = 19.6;
FRONT = -17.6;
BACK = 12.4;
EAVES_OUT = 1.05;        // how far the cornice stands out
COURT_X = 7.9;           // inside the U
COURT_Y = 2.0;           // back of the picture gallery
CORNICE = 15.5;
PARAPET = 16.2;
RIDGE = 17.5;            // a ring, half way over each side of the U
// The portico.
PORTICO_X = 5.75;
PORTICO_Y = -22.3;
FLOOR = 1.5;             // of the portico
PORTICO_RIDGE = 18.1;
// The picture gallery and the round staircase behind it.
GALLERY = [[-10.4, -8.4], [9.2, COURT_Y]];
GALLERY_WALL = 11.0;
GALLERY_GLASS = 13.0;
STAIR_R = 4.0;
// The low wings, and the pavilions at their ends.
WING_FRONT = 23.2;       // the line of the colonnade
WING_WALL = 27.2;        // the wall behind the colonnade
WING_BACK = 32.6;
WING_TOP = 6.55;
WING_EAVES = 6.3;
WING_RIDGE = 7.55;
PAVILION = [41.8, 55.3]; // from the middle of the house, the same on both sides
PAVILION_Y = [22.9, 41.0];
PAVILION_CORNICE = 9.0;
PAVILION_TOP = 9.85;
PAVILION_RIDGE = 10.55;
COURT_GROUND = -2.0;
STONE = "grinshill-stone";
// The front, from photographs. Its eleven windows and the four columns between them are evenly spaced.
BAY = 3.44;
SILLS = [1.55, 8, 12.25];        // the three rows of windows, and their sizes
WINDOWS = [[1.75, 3.95], [1.5, 2.4], [1.5, 1.3]];
PIPES = 3.5 * BAY;               // the iron rainwater pipes
// The west side of the house, from a photograph: three pairs of windows, with a pair of flat pillars between one and the next.
SIDE_MIDDLE = -3.8;
SIDE_WINDOWS = [-11.3, -7.5, -1.75, 1.75, 7.5, 11.3];
SIDE_PILLARS = [-5.05, -3.75, 3.75, 5.05];
// The colonnade, from photographs.
WALK = 0.85;                     // the height of its floor, up a few steps
COLUMN = 3.9;
WING_CORNICE = 5.75;             // under the parapet
WING_PARAPET = 6.7;
BALUSTERS = [7.2, 8.2];          // the foot and the top of the row that stands behind it
// The side towards the courtyard, from a photograph. Heights are above the courtyard.
COURT_FRONT = 32.6;
COURT_HALF = 15.4;
COURT_WINDOWS = [5.3, 8.85, 12.4];

module mirrored() for (side = [0, 1]) mirror([side, 0, 0]) children();

// A stone cornice and the plain parapet over it, round a block.
module crown(from, to, cornice, parapet, out = 0.5) material(STONE) {
  box([from[0] - out * 0.5, from[1] - out * 0.5, cornice - 0.45], [to[0] + out * 0.5, to[1] + out * 0.5, cornice - 0.2]);
  box([from[0] - out, from[1] - out, cornice - 0.21], [to[0] + out, to[1] + out, cornice]);
  difference() {
    box([from[0], from[1], cornice - 0.1], [to[0], to[1], parapet]);
    box([from[0] + 0.45, from[1] + 0.45, cornice], [to[0] - 0.45, to[1] - 0.45, parapet + 1]);
  }
}

// A slate roof that is highest along a ring, with a lead valley inside it.
module ring_roof(from, to, low, high, half) difference() {
  material("slate") hull() {
    box([from[0], from[1], low - 0.3], [to[0], to[1], low]);
    box([from[0] + half, from[1] + half, low], [to[0] - half, to[1] - half, high]);
  }
  material("slate") hull() {
    box([from[0] + half + 0.1, from[1] + half + 0.1, high], [to[0] - half - 0.1, to[1] - half - 0.1, high + 0.5]);
    inner = min(to[0] - from[0], to[1] - from[1]) / 2 - 0.3;
    box([from[0] + inner, from[1] + inner, low], [to[0] - inner, to[1] - inner, high + 0.5]);
  }
}

// One slim Ionic column, standing on 0.
module column(height, r) material(STONE) {
  box([-r * 1.4, -r * 1.4, 0], [r * 1.4, r * 1.4, r * 0.45]);
  turned([[r * 1.35, r * 0.44], [r * 1.35, r * 0.75], [r * 1.1, r * 0.95], [r, r * 1.1], [r, height * 0.35], [r * 0.84, height - r * 1.2],
    [r * 1.05, height - r * 1.1], [r * 1.1, height - r * 0.7]], sides = 20);
  // The two scrolls on each face of the capital.
  for (side = [-1, 1]) translate([side * r * 1.05, 0, height - r * 0.85]) rotate([90, 0, 0])
    cylinder(r = r * 0.45, h = r * 2.3, center = true, $fn = 12);
  box([-r * 1.35, -r * 1.2, height - r * 0.5], [r * 1.35, r * 1.2, height]);
}

// Windows in a row along a wall that stands from [0, 0]: each of `at` is a distance along it.
module windows(at, sill, size, hood = false) for (x = at) translate([x, 0, sill]) {
  opening("flat", size[0], size[1], depth = 0.2, fill = "sash-window", sides = STONE, ring = hood ? STONE : undef, ring_width = 0.24, proud = 0.06);
}
module hoods(at, sill, size) material(STONE) for (x = at) {
  box([x - size[0] / 2 - 0.42, -0.3, sill + size[1] + 0.42], [x + size[0] / 2 + 0.42, 0.1, sill + size[1] + 0.58]);
  box([x - size[0] / 2 - 0.3, -0.16, sill + size[1] + 0.22], [x + size[0] / 2 + 0.3, 0.1, sill + size[1] + 0.43]);
}

module house_plan() difference() {
  // Each arm of the U has its corners cut off at the end.
  polygon([for (side = [-1, 1]) let (end = [[7.9, BACK - 2.4], [10.5, BACK], [17.2, BACK], [WALL_X, BACK - 2.4], [WALL_X, FRONT]])
    for (i = side < 0 ? [0 : 4] : [4 : -1 : 0]) [side * end[i][0], end[i][1]]]);
  translate([-COURT_X, COURT_Y - 0.1]) square([2 * COURT_X, BACK]);
  translate([GALLERY[0][0], GALLERY[0][1]]) square([GALLERY[1][0] - GALLERY[0][0], GALLERY[1][1] - GALLERY[0][1]]);
}
// A band round the plan of the house, standing out from it.
module band(low, high, out) translate([0, 0, low]) linear_extrude(high - low) offset(delta = out) house_plan();

module slope(from, to, along, hip_from, hip_to) material("slate") {
  low = CORNICE - 0.2;
  half = (along == "x" ? to[1] - from[1] : to[0] - from[0]) / 2;
  hull() {
    box([from[0], from[1], low - 0.3], [to[0], to[1], low + 0.35]);
    if (along == "x") box([from[0] + hip_from, from[1] + half - 0.15, RIDGE - 0.1], [to[0] - hip_to, from[1] + half + 0.15, RIDGE]);
    else box([from[0] + half - 0.15, from[1] + hip_from, RIDGE - 0.1], [from[0] + half + 0.15, to[1] - hip_to, RIDGE]);
  }
}

module main_walls() {
  outer = [for (side = [-1, 1], i = [2 : 5]) side * i * BAY + WALL_X];
  inner = [WALL_X - BAY, WALL_X + BAY];
  openings() {
    material(STONE) translate([0, 0, -2.6]) linear_extrude(CORNICE + 2.6) house_plan();
    translate([-WALL_X, FRONT, 0]) {
      windows(outer, SILLS[0], WINDOWS[0], hood = true);
      windows(inner, SILLS[0] + 0.1, [1.5, 3.1]);
    }
    translate([-WALL_X, FRONT, 0]) windows(concat(outer, inner, [WALL_X]), SILLS[1], WINDOWS[1]);
    translate([-WALL_X, FRONT, 0]) windows(concat(outer, inner, [WALL_X]), SILLS[2], WINDOWS[2]);
    translate([0, FRONT, FLOOR]) opening("round", 1.4, 4.1, depth = 0.4, fill = "shadow", sides = STONE, ring = STONE, ring_width = 0.24, proud = 0.1);
    // The half-round windows of the basement.
    translate([-WALL_X, FRONT, 0]) for (x = outer) translate([x, 0, 0.05])
      opening("round", 1.35, 0.68, depth = 0.25, fill = "shadow", sides = STONE, ring = STONE, ring_width = 0.2, proud = 0.06);
    // Both sides of the house. The two tall windows nearest the front are blank.
    for (side = [-1, 1]) translate([side * WALL_X, SIDE_MIDDLE, 0]) rotate(side * 90) {
      windows(SIDE_WINDOWS, SILLS[1], WINDOWS[1]);
      windows(SIDE_WINDOWS, SILLS[2], WINDOWS[2]);
      windows([for (y = SIDE_WINDOWS) if (y > -7) y * side], SILLS[0], WINDOWS[0], hood = true);
      for (y = SIDE_WINDOWS) if (y < -7) translate([y * side, 0, SILLS[0]])
        opening("flat", WINDOWS[0][0], WINDOWS[0][1], depth = 0.14, fill = STONE, sides = STONE, ring = STONE, ring_width = 0.24, proud = 0.06);
      for (y = SIDE_WINDOWS) translate([y, 0, 0.05])
        opening("round", 1.35, 0.68, depth = 0.25, fill = "shadow", sides = STONE, ring = STONE, ring_width = 0.2, proud = 0.06);
    }
  }
  for (side = [-1, 1]) translate([side * WALL_X, SIDE_MIDDLE, 0]) rotate(side * 90) {
    hoods(SIDE_WINDOWS, SILLS[0], WINDOWS[0]);
    material(STONE) for (y = SIDE_PILLARS) {
      box([y - 0.42, -0.2, FLOOR], [y + 0.42, 0.1, 13.3]);
      box([y - 0.55, -0.32, 12.7], [y + 0.55, 0.1, 13.3]);
      box([y - 0.52, -0.28, FLOOR], [y + 0.52, 0.1, FLOOR + 0.35]);
    }
    material(STONE) for (y = [-4.4, 4.4]) box([y - 1.3, -0.4, 13.3], [y + 1.3, 0.1, 13.75]);
    material("black-iron") translate([0, -0.12, 0]) cylinder(r = 0.075, h = 13.2, $fn = 8);
    material("black-iron") box([-0.24, -0.34, 13.2], [0.24, 0.05, 13.6]);
  }
  translate([-WALL_X, FRONT, 0]) hoods(outer, SILLS[0], WINDOWS[0]);
  // The fanlight over the door, and plain panels over the windows beside it.
  material("white-paint") translate([0, FRONT + 0.3, FLOOR]) {
    box([-0.7, -0.06, 2.9], [0.7, 0.1, 3.02]);
    for (a = [30 : 30 : 150]) bar([0, 0, 3.3], [0.72 * cos(a), 0, 3.4 + 0.72 * sin(a)], 0.05);
  }
  material(STONE) for (side = [-1, 1]) box([side * BAY - 0.75, FRONT - 0.05, 6.1], [side * BAY + 0.75, FRONT + 0.1, 6.8]);
  for (side = [-1, 1]) material("black-iron") {
    translate([side * PIPES, FRONT - 0.12, 0]) cylinder(r = 0.075, h = 13.4, $fn = 8);
    hull() {
      box([side * PIPES - 0.24, FRONT - 0.34, 13.7], [side * PIPES + 0.24, FRONT + 0.05, 14.1]);
      box([side * PIPES - 0.1, FRONT - 0.2, 13.3], [side * PIPES + 0.1, FRONT + 0.05, 13.4]);
    }
  }
  material(STONE) {
    band(FLOOR - 0.25, FLOOR, 0.1);
    band(SILLS[1] - 0.22, SILLS[1], 0.1);
    band(SILLS[2] - 0.18, SILLS[2], 0.08);
    band(CORNICE - 1.15, CORNICE - 0.95, 0.1);
    band(CORNICE - 0.6, CORNICE - 0.38, 0.35);
    band(CORNICE - 0.39, CORNICE - 0.05, EAVES_OUT);
    difference() {
      band(CORNICE - 0.1, PARAPET, 0);
      translate([0, 0, CORNICE - 0.2]) linear_extrude(3) offset(delta = -0.45) house_plan();
    }
  }
}
module main_roof() {
  slope([-WALL_X + 0.55, FRONT + 0.5], [WALL_X - 0.55, FRONT + 8.5], "x", 4, 4);
  mirrored() slope([-WALL_X + 0.55, FRONT + 0.5], [-COURT_X - 3.4, BACK - 0.5], "y", 4, 4);
  material("lead") band(CORNICE - 0.06, CORNICE + 0.02, EAVES_OUT + 0.03);
  material("lead") translate([0, 0, CORNICE - 0.4]) linear_extrude(0.25) offset(delta = -0.4) house_plan();
  // Chimneys, where the laser found them.
  for (c = [[-14.6, -8.4, 2.6, 1], [14.6, -8.4, 2.6, 1], [-14.4, 1.3, 2.8, 1.2], [14.6, 1.3, 2.8, 1.2], [-14.4, 5, 2.8, 1.2], [14.6, 5.2, 2.8, 1.2],
      [-5, -12.6, 1, 2.8], [5, -12.6, 1, 2.8]])
    translate([c[0], c[1], PARAPET - 0.8]) chimney([c[2], c[3]], 3.6, stone = STONE, pots = 0);
}

// Railings along a line of points, each [x, y, the height of their foot].
module railing(line) material("black-iron") for (i = [0 : len(line) - 2]) {
  a = line[i];
  b = line[i + 1];
  n = max(1, round(norm(b - a) / 0.3));
  for (up = [0.12, 0.98]) bar(a + [0, 0, up], b + [0, 0, up], 0.045);
  for (k = [0 : n]) let (p = a + (b - a) * k / n) bar(p, p + [0, 0, 1], k == 0 ? 0.05 : 0.025);
}

module portico() {
  // A floor on a plain base, with curved steps down from both of its sides. There are none in front.
  foot = PORTICO_X + 0.35;
  deep = FRONT - PORTICO_Y;
  material(STONE) box([-foot, PORTICO_Y, -0.6], [foot, FRONT + 0.1, FLOOR]);
  material(STONE) box([-foot - 0.08, PORTICO_Y - 0.08, FLOOR - 0.2], [foot + 0.08, FRONT + 0.1, FLOOR + 0.02]);
  STEPS = 8;
  mirrored() material(STONE) translate([foot, FRONT, 0]) for (i = [1 : STEPS])
    intersection() {
      translate([0, 0, -0.5]) cylinder(r = 0.7 + (deep - 0.8) * i / STEPS, h = 0.5 + FLOOR * (STEPS + 1 - i) / (STEPS + 1), $fn = 48);
      box([-0.1, -9, -1], [9, 0.1, 3]);
    }
  // Black iron railings along the front, and round the outside of the steps.
  railing([[-foot, PORTICO_Y + 0.1, FLOOR], [foot, PORTICO_Y + 0.1, FLOOR]]);
  mirrored() railing([for (i = [0 : 6]) let (a = 90 * i / 6) [foot + (deep - 0.15) * sin(a), FRONT - (deep - 0.15) * cos(a), FLOOR * (1 - i / 6) + 0.05]]);
  top = CORNICE - 2.1;
  for (x = [-1.5, -0.5, 0.5, 1.5]) translate([x * BAY, PORTICO_Y + 0.8, FLOOR]) column(top - FLOOR, 0.47);
  // Flat pillars on the wall, one behind each column.
  material(STONE) for (x = [-1.5, -0.5, 0.5, 1.5] * BAY) {
    box([x - 0.42, FRONT - 0.2, FLOOR], [x + 0.42, FRONT + 0.1, top]);
    box([x - 0.55, FRONT - 0.3, top - 0.45], [x + 0.55, FRONT + 0.1, top]);
    box([x - 0.52, FRONT - 0.28, FLOOR], [x + 0.52, FRONT + 0.1, FLOOR + 0.35]);
  }
  material(STONE) {
    box([-PORTICO_X, PORTICO_Y + 0.25, top], [PORTICO_X, FRONT + 0.2, top + 0.6]);
    box([-PORTICO_X + 0.06, PORTICO_Y + 0.31, top + 0.55], [PORTICO_X - 0.06, FRONT + 0.2, top + 1.65]);
    box([-PORTICO_X - 0.25, PORTICO_Y, top + 1.6], [PORTICO_X + 0.25, FRONT + 0.2, top + 1.85]);
    box([-PORTICO_X - 0.75, PORTICO_Y - 0.55, top + 1.84], [PORTICO_X + 0.75, FRONT + 0.2, CORNICE]);
  }
  // The pediment, whose roof runs back over the front range.
  half = PORTICO_X + 0.75;
  material(STONE) translate([0, PORTICO_Y + 0.3, 0]) slab(0.4) polygon([[-half, CORNICE - 0.05], [half, CORNICE - 0.05], [0, PORTICO_RIDGE - 0.3]]);
  material(STONE) translate([0, PORTICO_Y - 0.55, 0]) slab(1.1) difference() {
    polygon([[-half, CORNICE - 0.05], [half, CORNICE - 0.05], [half, CORNICE + 0.1], [0, PORTICO_RIDGE], [-half, CORNICE + 0.1]]);
    polygon([[-half + 1.4, CORNICE - 0.1], [half - 1.4, CORNICE - 0.1], [0, PORTICO_RIDGE - 0.5]]);
  }
  material("lead") translate([0, PORTICO_Y + 0.4, 0]) slab(8.7) polygon([[-half + 0.2, CORNICE - 0.05], [half - 0.2, CORNICE - 0.05],
    [half - 0.2, CORNICE + 0.05], [0, PORTICO_RIDGE - 0.04], [-half + 0.2, CORNICE + 0.05]]);
}

// The gallery's walls are hidden by the house. The new glass roof over it is higher, and stands on them.
module gallery() {
  material("lead") box([GALLERY[0][0] - 0.1, GALLERY[0][1] - 0.1, -2.5], [GALLERY[1][0] + 0.1, GALLERY[1][1], GALLERY_WALL]);
  for (y = [GALLERY[0][1] + 0.3 : 3.3 : -1.5]) let (to = min(y + 3.1, COURT_Y - 0.4))
    material("glass") hull() {
      box([GALLERY[0][0] + 0.6, y, GALLERY_WALL - 0.1], [GALLERY[1][0] - 0.6, to, GALLERY_WALL + 1.0]);
      box([GALLERY[0][0] + 0.6, (y + to) / 2 - 0.1, GALLERY_GLASS - 0.1], [GALLERY[1][0] - 0.6, (y + to) / 2 + 0.1, GALLERY_GLASS]);
    }
  // The staircase, half round, with its lantern, and a lower room round its foot.
  translate([-0.2, COURT_Y, 0]) {
    material("brick") translate([0, 0, -2.6]) cylinder(r = STAIR_R, h = GALLERY_WALL + 2.4, $fn = 32);
    material(STONE) translate([0, 0, GALLERY_WALL - 0.35]) cylinder(r = STAIR_R + 0.15, h = 0.4, $fn = 32);
    material("glass") translate([0, 0.6, GALLERY_WALL]) dome(2.4, 1.6, sides = 20, rings = 4);
    material("brick") translate([0, 0, -2.6]) cylinder(r = 6.1, h = 7, $fn = 32);
    material("lead") translate([0, 0, 4.35]) cylinder(r = 6.2, h = 0.15, $fn = 32);
  }
}

// The corner of the colonnade next to the house is a quarter of an oval, [middle, sizes].
BEND = [[-23, 13.2], [5.4, 10]];
function bend(a, out = 0) = BEND[0] + [(BEND[1][0] - out) * sin(a), (BEND[1][1] - out) * cos(a)];

// The ground plan of a piece of the parapet that follows the bend, between two angles.
module round_strip(from, to, outer, inner) polygon(concat([for (i = [0 : 6]) bend(from + (to - from) * i / 6, outer)],
  [for (i = [6 : -1 : 0]) bend(from + (to - from) * i / 6, inner)]));

module wings() mirrored() {
  far = -PAVILION[0] - 0.1;
  // The colonnade: a flat roof on columns, in front of a plain wall. It bends towards the house at its end.
  curve = [for (i = [0 : 10]) bend(9 * i)];
  floor_plan = concat([[far, WING_WALL], [far, WING_FRONT]], curve, [[-15.7, 13.2], [-15.7, WING_WALL]]);
  material(STONE) translate([0, 0, -0.8]) linear_extrude(WALK + 0.8) polygon(floor_plan);
  material(STONE) translate([0, 0, WALK - 0.16]) linear_extrude(0.18) offset(delta = 0.06) polygon(floor_plan);
  material(STONE) translate([0, 0, WALK + COLUMN]) linear_extrude(WING_CORNICE - WALK - COLUMN - 0.1) polygon(floor_plan);
  material(STONE) translate([0, 0, WALK + COLUMN + 0.42]) linear_extrude(0.1) offset(delta = 0.06) polygon(floor_plan);
  material(STONE) translate([0, 0, WING_CORNICE - 0.25]) linear_extrude(0.25) offset(delta = 0.32) polygon(floor_plan);
  material("lead") translate([0, 0, WING_CORNICE - 0.1]) linear_extrude(0.15) offset(delta = -0.2) polygon(floor_plan);
  material("lead") box([far, WING_FRONT + 0.3, WING_CORNICE], [BEND[0][0], WING_WALL, 6.2]);
  material(STONE) box([far, WING_FRONT, WING_CORNICE - 0.05], [BEND[0][0] + 0.05, WING_FRONT + 0.35, WING_PARAPET]);
  material(STONE) box([far, WING_FRONT - 0.07, WING_PARAPET - 0.14], [BEND[0][0] + 0.05, WING_FRONT + 0.42, WING_PARAPET]);
  material(STONE) translate([0, 0, WING_CORNICE - 0.05]) linear_extrude(WING_PARAPET - WING_CORNICE - 0.05) round_strip(0, 90, 0, 0.35);
  material(STONE) translate([0, 0, WING_PARAPET - 0.14]) linear_extrude(0.14) round_strip(0, 90, -0.07, 0.42);
  material("cream-render") box([far, WING_WALL - 0.1, -0.8], [-15, WING_WALL + 0.5, WING_CORNICE]);
  material(STONE) box([-16.4, 13.1, -0.8], [-15.6, WING_WALL, WING_CORNICE]);
  STRAIGHT = [for (i = [0 : 6]) -39.4 + i * 2.68];
  AROUND = [20, 40, 58, 74];
  for (x = STRAIGHT) translate([x, WING_FRONT + 0.4, WALK]) small_column(COLUMN);
  for (a = AROUND) translate(concat(bend(a, 0.4), WALK)) rotate(-a) small_column(COLUMN);
  // The last bay is walled in, with a window.
  openings() {
    material(STONE) box([-17.75, 13, WALK - 0.1], [-16.9, 15.5, WALK + COLUMN + 0.1]);
    translate([-17.75, 14.15, WALK + 0.75]) rotate(-90) opening("flat", 1.15, 2.4, depth = 0.15, fill = "sash-window", sides = STONE, sill = STONE);
  }
  // Iron railings between the columns, but for the two bays with steps.
  railing([for (x = STRAIGHT) [x, WING_FRONT + 0.4, WALK]]);
  railing([for (a = [0, 10, 20, 30, 40, 49, 58]) concat(bend(a, 0.4), WALK)]);
  material(STONE) for (i = [0 : 3]) {
    box([-41.5, WING_FRONT - 0.35 * (i + 1), -0.6], [-39.8, WING_FRONT + 0.05, WALK - 0.19 * (i + 1)]);
    translate(concat(bend(66), 0)) rotate(-66 - 8) box([-0.95, 0, -0.6], [0.95, 0.35 * (i + 1), WALK - 0.19 * (i + 1)]);
  }
  // Small trees in tubs along the walk.
  for (at = [[-37.9, 23.95], [-32.5, 23.95], [-29.9, 23.95], [-27.2, 23.95], [-19.8, 20.5]]) translate([at[0], at[1] + 0.3, WALK]) {
    material("white-paint") box([-0.32, -0.32, 0], [0.32, 0.32, 0.6]);
    material("hedge") translate([0, 0, 1.15]) dome(0.5, 0.55, sides = 9, rings = 3);
    material("hedge") translate([0, 0, 1.16]) mirror([0, 0, 1]) dome(0.5, 0.45, sides = 9, rings = 3);
    material("timber") box([-0.04, -0.04, 0.5], [0.04, 0.04, 1.2]);
  }
  // The range behind it, of brick with stone bands, and windows to the courtyard.
  openings() {
    house([far, WING_WALL + 0.3], [-COURT_HALF + 0.1, WING_BACK], WING_EAVES, WING_RIDGE, walls = "brick", roof = "slate", overhang = 0.12, base = -2.6);
    for (x = [-17.2 : -3.6 : -40]) translate([x, WING_BACK, COURT_GROUND]) rotate(180) {
      translate([0, 0, 4]) opening("flat", 1.1, 2.35, fill = "sash-window", sides = "brick", sill = STONE);
      translate([0, 0, 1.35]) opening("flat", 1.1, 1.3, fill = "sash-window", sides = "brick", sill = STONE);
    }
  }
  material(STONE) for (z = [0, 2.7, 3.8]) box([far, WING_BACK - 0.1, COURT_GROUND + z], [-COURT_HALF, WING_BACK + 0.06, COURT_GROUND + z + (z == 0 ? 0.4 : 0.16)]);
  material(STONE) box([far, WING_BACK - 0.1, WING_EAVES - 0.5], [-COURT_HALF, WING_BACK + 0.16, WING_EAVES - 0.1]);
  // The link from the house to the range, seen from the courtyard, with a higher wall along it.
  material("brick") box([-14.1, 12.5, -2.6], [-COURT_X, WING_WALL + 1, 4.5]);
  material("lead") box([-14.1, 12.6, 4.4], [-COURT_X - 0.1, WING_WALL + 0.8, 4.55]);
  // The wall that runs back from the house, higher than the colonnade, with rows of balusters along its top.
  material(STONE) {
    box([-15.6, 11.8, -2.6], [-14.2, WING_BACK - 0.1, BALUSTERS[0]]);
    box([-15.7, 11.8, BALUSTERS[0] - 0.2], [-14.1, WING_BACK - 0.1, BALUSTERS[0] + 0.08]);
    box([-15.68, 11.8, BALUSTERS[1]], [-15.2, WING_BACK - 0.1, BALUSTERS[1] + 0.2]);
    for (i = [0 : 6]) let (y = 13.2 + i * 3.1) box([-15.6, y - 0.55, BALUSTERS[0]], [-15.28, y + 0.55, BALUSTERS[1] + 0.05]);
    for (i = [0 : 5], k = [0 : 6]) translate([-15.44, 13.2 + i * 3.1 + 0.7 + k * 0.283, BALUSTERS[0] + 0.05]) turned([[0.07, 0], [0.12, 0.28], [0.05, 0.65], [0.08, 0.96]], sides = 6);
  }
  material(STONE) box([-17.7, 11.8, -0.8], [-15.5, 13.1, WING_CORNICE]);
}
module small_column(height) material(STONE) {
  box([-0.34, -0.34, 0], [0.34, 0.34, 0.14]);
  turned([[0.31, 0.13], [0.31, 0.24], [0.25, 0.3], [0.21, height - 0.3], [0.24, height - 0.28], [0.24, height - 0.2], [0.33, height - 0.1]], sides = 12);
  for (side = [-1, 1]) translate([side * 0.27, 0, height - 0.2]) rotate([90, 0, 0]) cylinder(r = 0.1, h = 0.5, center = true, $fn = 10);
  box([-0.35, -0.35, height - 0.12], [0.35, 0.35, height + 0.05]);
}

// The front towards the courtyard: stone below and brick above, with a balustrade, and an arch through to the inner court.
module court_front() {
  base = COURT_GROUND;
  half = COURT_HALF;
  sides = [-1, 1];
  // The plain wall towards the inner court, which is painted the colour of sand.
  openings() {
    material("weathered-sandstone") box([-COURT_X - 0.1, 23.4, base - 0.6], [COURT_X + 0.1, WING_WALL + 0.8, 5.65]);
    for (x = [-6.2, -1.8, 1, 3.8, 6.4]) translate([x, 23.4, 2.8]) opening("flat", 1, 1.7, fill = "sash-window", sides = "weathered-sandstone");
    translate([0, 23.4, base - 0.02]) opening("segmental", 3.35, 3.35, depth = 9, sides = STONE, rise = 0.75);
  }
  material("lead") box([-COURT_X - 0.1, 23.3, 5.6], [COURT_X + 0.1, WING_WALL + 0.8, 5.72]);
  openings() {
    union() {
      material(STONE) box([-half, WING_WALL + 0.8, base - 0.6], [half, COURT_FRONT, base + 4.9]);
      material("brick") box([-half, WING_BACK - 0.6, base + 4.8], [half, COURT_FRONT, base + 9.1]);
      house([-half + 0.1, WING_WALL + 0.3], [half - 0.1, WING_BACK - 0.1], WING_EAVES, WING_RIDGE, "brick", "slate", overhang = 0, base = -2);
    }
    translate([0, COURT_FRONT, base - 0.02]) rotate(180) opening("segmental", 3.35, 3.35, depth = 9, sides = STONE, rise = 0.75);
    translate([0, WING_WALL, base - 0.02]) opening("segmental", 3.35, 3.35, depth = 2, sides = STONE, rise = 0.75);
    for (side = sides, x = COURT_WINDOWS) translate([side * x, COURT_FRONT, base]) rotate(180) {
      translate([0, 0, 1.3]) opening("flat", 1.2, 2.2, fill = "sash-window", sides = STONE, sill = STONE);
      translate([0, 0, 5.1]) opening("round", 1.1, 2.4, fill = "sash-window", sides = "brick", sill = STONE);
    }
    translate([0, COURT_FRONT, base + 5.1]) rotate(180) opening("round", 1.1, 2.4, fill = "sash-window", sides = "brick", sill = STONE);
  }
  material(STONE) {
    box([-half, COURT_FRONT - 0.1, base], [-1.68, COURT_FRONT + 0.1, base + 0.3]);
    box([1.68, COURT_FRONT - 0.1, base], [half, COURT_FRONT + 0.1, base + 0.3]);
    box([-half - 0.04, COURT_FRONT - 0.1, base + 4.8], [half + 0.04, COURT_FRONT + 0.1, base + 5]);
    for (side = sides) box([side * half - 0.3, COURT_FRONT - 0.3, base + 4.9], [side * half + 0.3, COURT_FRONT + 0.04, base + 8.8]);
    box([-half - 0.1, COURT_FRONT - 0.3, base + 8.6], [half + 0.1, COURT_FRONT + 0.12, base + 8.95]);
    box([-half - 0.35, COURT_FRONT - 0.5, base + 8.94], [half + 0.35, COURT_FRONT + 0.4, base + 9.2]);
    // The balustrade: a rail and a foot, and solid pieces between the openings over the windows.
    box([-half, COURT_FRONT - 0.4, base + 9.15], [half, COURT_FRONT - 0.05, base + 9.4]);
    box([-half - 0.06, COURT_FRONT - 0.45, base + 10.2], [half + 0.06, COURT_FRONT, base + 10.42]);
    at = [-half - 1.1, -12.4, -8.85, -5.3, 0, 5.3, 8.85, 12.4, half + 1.1];
    for (i = [0 : 7]) box([at[i] + 1.1, COURT_FRONT - 0.38, base + 9.3], [at[i + 1] - 1.1, COURT_FRONT - 0.07, base + 10.25]);
    for (i = [1 : 7], k = [-3 : 3]) translate([at[i] + k * 0.3, COURT_FRONT - 0.23, base + 9.38])
      turned([[0.07, 0], [0.12, 0.28], [0.05, 0.6], [0.08, 0.84]], sides = 6);
  }
}

module pavilion() {
  from = [PAVILION[0], PAVILION_Y[0]];
  to = [PAVILION[1], PAVILION_Y[1]];
  middle = (from[0] + to[0]) / 2;
  openings() {
    material(STONE) box([from[0], from[1], -2.6], [to[0], to[1], PAVILION_CORNICE - 0.1]);
    for (x = [-4.35, -1.45, 1.45, 4.35]) translate([middle + x, from[1], 0]) {
      translate([0, 0, 0.9]) opening("flat", 1.5, 3.6, depth = 0.2, fill = "sash-window", sides = STONE);
      translate([0, 0, 6]) opening("flat", 1.5, 1.3, depth = 0.2, fill = "sash-window", sides = STONE);
    }
    // The outer side: a tall blank arch at each end, and a window over a door between them.
    translate([to[0], 0, 0]) {
      for (y = [25.7, 37.2]) translate([0, y, 0.45]) rotate(90) opening("round", 2.3, 6.9, depth = 0.14, fill = STONE, sides = STONE);
      translate([0, 31.4, 5.7]) rotate(90) opening("flat", 1, 1.7, depth = 0.2, fill = "sash-window", sides = STONE);
      translate([0, 31.4, 0.45]) rotate(90) opening("flat", 1.1, 3.2, depth = 0.2, fill = "sash-window", sides = STONE);
    }
  }
  translate([to[0] - 0.14, 37.2, 0.45]) rotate(90) material("door") box([-0.55, -0.05, 0], [0.55, 0.05, 2.6]);
  material(STONE) box([to[0] - 0.1, from[1], 5.1], [to[0] + 0.06, to[1], 5.28]);
  for (x = [-4.35, -1.45, 1.45, 4.35]) railing([[middle + x - 0.75, from[1] - 0.08, 0.9], [middle + x + 0.75, from[1] - 0.08, 0.9]]);
  // Five flat pillars the full height of the front.
  material(STONE) for (x = [-6.2, -2.9, 0, 2.9, 6.2]) {
    box([middle + x - 0.45, from[1] - 0.18, 0.4], [middle + x + 0.45, from[1] + 0.1, PAVILION_CORNICE - 0.8]);
    box([middle + x - 0.52, from[1] - 0.25, 0.4], [middle + x + 0.52, from[1] + 0.1, 0.75]);
    box([middle + x - 0.55, from[1] - 0.26, PAVILION_CORNICE - 1.15], [middle + x + 0.55, from[1] + 0.1, PAVILION_CORNICE - 0.8]);
  }
  material(STONE) box([from[0] - 0.22, from[1] - 0.22, PAVILION_CORNICE - 0.82], [to[0] + 0.1, to[1] + 0.1, PAVILION_CORNICE - 0.4]);
  material(STONE) box([from[0] - 0.1, from[1] - 0.1, 0.2], [to[0] + 0.1, to[1] + 0.1, 0.45]);
  crown(from, to, PAVILION_CORNICE, PAVILION_TOP, 0.4);
  ring_roof([from[0] + 0.8, from[1] + 0.8], [to[0] - 0.8, to[1] - 0.8], PAVILION_CORNICE - 0.2, PAVILION_RIDGE, 3.7);
  for (y = [28.8, 34.5]) translate([48.5, y, PAVILION_CORNICE - 0.6]) chimney([2.9, 1.1], 3.8, stone = STONE, pots = 0);
}

part("house") {
  main_walls();
  main_roof();
}
part("portico") portico();
part("gallery") gallery();
part("wings") {
  wings();
  court_front();
  material("brick") box([-14.1, 12.5, -2.6], [-COURT_X, WING_WALL + 1, 5.6]);  // higher on the west
  material("lead") box([-14.1, 12.6, 5.5], [-COURT_X - 0.1, WING_WALL + 0.8, 5.65]);
}
part("pavilions") mirrored() pavilion();

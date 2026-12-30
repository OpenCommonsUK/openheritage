use <openheritage-1.scad>

// The great house, its two wings and the curved corridors that join them. The garden front faces minus y.
// Plan, floors, parapets, urns and chimneys are from the laser survey, whose heights are given to a few centimetres.
// Windows, pilasters, columns and mouldings are from photographs, measured against those heights.
WALL = "cream-render";
TRIM = "weathered-stone";  // the cornices and parapets have gone grey
FINE = "ashlar";           // pilasters, surrounds, balusters and urns are paler

// The main block.
HALF = 14.95;            // from the middle to the end walls
SOUTH = -9.5;
NORTH = 9.75;
CORNICE = 15.3;
ROOF = 16.05;
BAY = 3.15;              // from one window to the next, on the long fronts
END_BAY = 3.6;           // and at the ends
PARAPET = 16.77;
URNS = [-14.4, -11.1, -7.8, -4.6, -1.6, 1.6, 4.6, 7.8, 11.1, 14.4];  // between the windows
FLOOR = 6.22;            // top of the cornice over the ground floor, which runs round everything but the wings
// The rooms one storey high at each side.
SIDE_HALF = 22.6;
SIDE_NORTH = 3.8;
SIDE_ROOF = 6.9;
SIDE_PARAPET = 7.7;
// The wings.
WING_CORNICE = 8.86;
WING_PARAPET = 10.57;
WING_TOP = 10.82;

module both_sides() for (side = [0, 1]) mirror([side, 0, 0]) children();

// A moulded cornice round a rectangle. `top` is its highest point.
module cornice(from, to, top, out = 0.6, high = 0.55) material(TRIM) for (step = [0 : 1]) let (o = out * (2 - step) / 2, z = top - high * (step + 1) / 2)
  box([from[0] - o, from[1] - o, z - 0.01], [to[0] + o, to[1] + o, z + high / 2]);
module band(from, to, low, high, out) material(TRIM) box([from[0] - out, from[1] - out, low], [to[0] + out, to[1] + out, high]);

// The rails of a balustrade between two points on the ground, with its thickness to both sides of the line. A file of their
// own has the balusters, each one drawn.
module balustrade(from, to, low, high) translate([from[0], from[1], 0]) rotate(atan2(to[1] - from[1], to[0] - from[0])) let (length = norm(to - from)) {
  material(TRIM) box([0, -0.17, low], [length, 0.17, low + 0.18]);
  material(TRIM) box([0, -0.19, high - 0.17], [length, 0.19, high]);
}
module pedestal(at, low, high, size = 0.6) material(TRIM) translate([at[0], at[1], 0]) {
  box([-size / 2, -size / 2, low], [size / 2, size / 2, high]);
  box([-size / 2 - 0.06, -size / 2 - 0.06, high - 0.14], [size / 2 + 0.06, size / 2 + 0.06, high + 0.02]);
}
module urn(at, low, height = 1.12) material(FINE) translate([at[0], at[1], low]) scale([height, height, height])
  turned([[0.2, 0], [0.09, 0.12], [0.26, 0.36], [0.3, 0.55], [0.08, 0.72], [0.1, 0.78], [0, 1]], sides = 5);

// The long fronts have nine windows and the ends five. Each is drawn from its middle at ground level, facing minus y.
module fronts() { translate([0, SOUTH, 0]) children(); translate([0, NORTH, 0]) rotate(180) children(); }
module ends() { translate([-HALF, MIDDLE, 0]) rotate(-90) children(); translate([HALF, MIDDLE, 0]) rotate(90) children(); }
MIDDLE = (SOUTH + NORTH) / 2;
ARCH = [1.75, 4, 0.65];       // width, height, sill
FIRST = [1.25, 2.65, 7.45];
SECOND = [1.15, 1.35, 11.9];

module upper_windows() {
  translate([0, 0, FIRST[2]]) opening("flat", FIRST[0], FIRST[1], depth = 0.3, fill = "sash-window", ring = FINE, ring_width = 0.16);
  translate([0, 0, SECOND[2]]) opening("flat", SECOND[0], SECOND[1], depth = 0.25, fill = "sash-window", ring = FINE, ring_width = 0.2, sill = FINE);
}
module main_block() {
  openings() {
    material(WALL) box([-HALF, SOUTH, -0.6], [HALF, NORTH, CORNICE - 0.2]);
    fronts() for (i = [-4 : 4]) translate([i * BAY, 0, 0]) {
      upper_windows();
      translate([0, 0, ARCH[2]]) opening("round", ARCH[0], ARCH[1], depth = 0.45, fill = "black-iron", ring = FINE, ring_width = 0.32, proud = 0.07);
    }
    ends() for (i = [-2 : 2]) translate([i * END_BAY, 0, 0]) upper_windows();
  }
  material("lead") box([-HALF, SOUTH, CORNICE - 0.21], [HALF, NORTH, ROOF]);
}
// A window with an arched head has a glazing bar up the middle and two across.
module arched_frame(width, height, sill, back) translate([0, back, sill]) material("dark-timber") {
  box([-0.05, -0.04, 0], [0.05, 0.04, height - 0.05]);
  for (z = [0.05, (height - width / 2) / 2, height - width / 2]) box([-width / 2, -0.04, z - 0.05], [width / 2, 0.04, z + 0.05]);
}
// The glass of an arched window, in front of the dark room.
module glazing(width, height, sill, back) material("glass") translate([0, back - 0.06, sill]) slab(0.03) arch("round", width - 0.02, height - 0.02);
// The blocks and keystone of a rusticated arch.
module arch_blocks(width, height, sill) material(FINE) {
  translate([0, 0, sill + height - width / 2]) for (a = [-50, 0, 50]) rotate([0, a, 0]) translate([0, 0, width / 2]) box([-0.14, -0.13, -0.02], [0.14, 0.05, a == 0 ? 0.6 : 0.44]);
  for (side = [-1, 1]) translate([side * (width / 2 + 0.2), 0, 0]) box([-0.2, -0.11, sill + height - width / 2 - 0.3], [0.2, 0.05, sill + height - width / 2 - 0.08]);
}
module pediment(width, z) material(FINE) {
  box([-width / 2, -0.32, z], [width / 2, 0.05, z + 0.13]);
  translate([0, 0, z + 0.12]) slab(0.05, 0.12) polygon([[-width / 2, 0], [width / 2, 0], [0, 0.62]]);
  for (side = [-1, 1]) hull() { translate([side * width / 2, 0, z + 0.1]) box([-0.06, -0.36, 0], [0.06, 0.05, 0.12]); translate([0, 0, z + 0.68]) box([-0.06, -0.36, 0], [0.06, 0.05, 0.12]); }
  for (side = [-1, 1]) translate([side * (width / 2 - 0.2), 0, 0]) box([-0.09, -0.24, z - 0.42], [0.09, 0.05, z]);
}
// An Ionic pilaster stands on a pedestal, with a blank balcony between it and the next.
module pilaster(width = 0.62) {
  material(TRIM) box([-width / 2 - 0.1, -0.36, FLOOR - 0.02], [width / 2 + 0.1, 0.05, 7.28]);
  material(FINE) {
    box([-width / 2 - 0.07, -0.24, 7.27], [width / 2 + 0.07, 0.05, 7.5]);
    box([-width / 2, -0.16, 7.49], [width / 2, 0.05, 13.35]);
    box([-width / 2 - 0.06, -0.22, 13.45], [width / 2 + 0.06, 0.05, 13.7]);
    for (side = [-1, 1]) translate([side * (width / 2 + 0.02), 0.03, 13.42]) rotate([90, 0, 0]) cylinder(r = 0.15, h = 0.3, $fn = 5);
  }
}
module balcony(width) {
  material(TRIM) box([-width / 2, -0.3, FLOOR - 0.02], [width / 2, 0.05, FLOOR + 0.2]);
  material(TRIM) box([-width / 2, -0.32, 7.12], [width / 2, 0.05, 7.27]);
}
// One front: how many windows, and how far apart.
module dressing(count, bay, lines = true) {
  half = (count - 1) / 2;
  for (i = [-half : half]) translate([i * bay, 0, 0]) { pediment(2, 10.32); balcony(1.6); }
  for (i = [-half - 1 : half]) let (x = (i + 0.5) * bay, edge = i == -half - 1 || i == half) translate([edge ? sign(x) * (abs(x) - 0.02) : x, 0, 0]) pilaster(edge ? 0.85 : 0.62);
  long = count * bay + 0.9;
  material(FINE) {
    box([-long / 2, -0.2, 13.69], [long / 2, 0.05, 13.95]);
    box([-long / 2, -0.1, 13.94], [long / 2, 0.05, 14.55]);
  }
  // The carved Latin words of the frieze. The letters of the north and west sides have a file of their own, and here, where no
  // photograph is close enough to read them, are three fine lines.
  if (lines) material(TRIM) for (i = [0 : 2]) box([-long / 2 + 0.4, -0.13, 14.1 + i * 0.12], [long / 2 - 0.4, 0, 14.15 + i * 0.12]);
  // The brackets under the cornice.
  material(FINE) for (i = [0 : round(long / 0.8)]) translate([-long / 2 + i * long / round(long / 0.8), 0, 0]) box([-0.12, -0.45, 14.56], [0.12, 0.05, 14.74]);
}
module ground_floor() fronts() {
  for (i = [-4 : 4]) translate([i * BAY, 0, 0]) { arched_frame(ARCH[0], ARCH[1], ARCH[2], 0.36); glazing(ARCH[0], ARCH[1], ARCH[2], 0.36); arch_blocks(ARCH[0], ARCH[1], ARCH[2]); }
  // Broad joints between the blocks of the wall.
  material(FINE) for (i = [-5 : 4]) let (x = (i + 0.5) * BAY) for (z = [0.7 : 0.95 : 2.7]) translate([x, 0, z]) box([abs(x) > 14 ? -0.4 : -0.55, -0.05, 0], [abs(x) > 14 ? 0.4 : 0.55, 0.05, 0.85]);
}
module main_trim() {
  cornice([-HALF, SOUTH], [HALF, NORTH], CORNICE);
  cornice([-HALF, SOUTH], [HALF, NORTH], FLOOR);
  inset = 0.05;
  corners = [[-HALF + inset, SOUTH + inset], [HALF - inset, SOUTH + inset], [HALF - inset, NORTH - inset], [-HALF + inset, NORTH - inset]];
  for (i = [0 : 3]) balustrade(corners[i], corners[(i + 1) % 4], CORNICE - 0.01, PARAPET);
  for (y = [SOUTH + inset, NORTH - inset], x = URNS) {
    pedestal([x, y], CORNICE - 0.01, PARAPET);
    urn([x, y], PARAPET);
  }
  for (x = [-HALF + inset, HALF - inset], i = [-1.5 : 1.5]) {
    pedestal([x, MIDDLE + i * END_BAY], CORNICE - 0.01, PARAPET);
    urn([x, MIDDLE + i * END_BAY], PARAPET);
  }
  translate([0, SOUTH, 0]) dressing(9, BAY);
  translate([0, NORTH, 0]) rotate(180) dressing(9, BAY, lines = false);
  translate([HALF, MIDDLE, 0]) rotate(90) dressing(5, END_BAY);
  translate([-HALF, MIDDLE, 0]) rotate(-90) dressing(5, END_BAY, lines = false);
}
module chimneys() {
  for (x = [-6.6, 6.7]) {
    material(WALL) box([x - 2.6, -1.9, ROOF - 0.1], [x + 2.4, 0.5, 17.5]);
    material(TRIM) box([x - 2.7, -2, 17.3], [x + 2.5, 0.6, 17.55]);
    for (i = [0 : 5]) translate([x - 2.2 + i * 0.82, -0.7, 17.5]) material("clay-pot") cylinder(r = 0.17, h = 1.15, $fn = 8);
  }
  material("lead") house([-13.3, 3.6], [-10.8, 6.6], 16.6, 16.8, "lead", "lead", base = ROOF - 0.1);
}

SIDE_MID = (HALF + SIDE_HALF) / 2;
// A plain Tuscan column.
module column(high, radius = 0.29) material(FINE) {
  box([-radius * 1.3, -radius * 1.3, 0], [radius * 1.3, radius * 1.3, 0.2]);
  turned([[radius * 1.25, 0.19], [radius * 1.2, 0.32], [radius, 0.4], [radius * 0.85, high - 0.38], [radius * 1.2, high - 0.13]], sides = 9);
  box([-radius * 1.3, -radius * 1.3, high - 0.14], [radius * 1.3, radius * 1.3, high]);
}
module side_rooms() both_sides() {
  openings() {
    material(WALL) box([HALF - 0.1, SOUTH, -0.6], [SIDE_HALF, SIDE_NORTH, SIDE_ROOF - 0.1]);
    translate([SIDE_MID, SOUTH, 0.65]) opening("round", 1.6, 3.95, depth = 0.4, fill = "black-iron", ring = FINE, ring_width = 0.3);
    for (x = [-2.55, 2.55]) translate([SIDE_MID + x, SOUTH, 0]) {
      translate([0, 0, 0.75]) opening("flat", 0.75, 1.5, depth = 0.25, fill = "sash-window", ring = FINE, ring_width = 0.14);
      translate([0, 0, 3.3]) opening("flat", 0.9, 1.1, depth = 0.12, fill = FINE, ring = FINE, ring_width = 0.1);
    }
    for (i = [-1 : 1]) translate([SIDE_HALF, (SOUTH + SIDE_NORTH) / 2 + i * 3.7, 0.65]) rotate(90) opening("round", 1.6, 3.95, depth = 0.4, fill = "black-iron", ring = FINE, ring_width = 0.3);
  }
  translate([SIDE_MID, SOUTH, 0]) { arched_frame(1.6, 3.95, 0.65, 0.3); glazing(1.6, 3.95, 0.65, 0.31); arch_blocks(1.6, 3.95, 0.65); }
  translate([SIDE_MID, SOUTH, 0]) for (x = [-1.65, 1.65]) translate([x, -0.12, 0]) column(5.6);
  translate([SIDE_HALF, (SOUTH + SIDE_NORTH) / 2, 0]) rotate(90) {
    for (i = [-1 : 1]) translate([i * 3.7, 0, 0]) { arched_frame(1.6, 3.95, 0.65, 0.3); glazing(1.6, 3.95, 0.65, 0.31); arch_blocks(1.6, 3.95, 0.65); }
    for (i = [-1.5 : 1.5]) translate([i * 3.7, 0, 0]) material(FINE) { box([-0.28, -0.12, 0.6], [0.28, 0.05, 5.1]); box([-0.36, -0.18, 5.09], [0.36, 0.05, 5.4]); box([-0.36, -0.18, 0], [0.36, 0.05, 0.61]); }
  }
  material(FINE) for (z = [0 : 1.02 : 5]) box([SIDE_HALF - 0.75, SOUTH - 0.08, z], [SIDE_HALF + 0.08, SOUTH + 0.75, z + 0.92]);
  material("lead") box([HALF, SOUTH + 0.1, SIDE_ROOF - 0.11], [SIDE_HALF - 0.1, SIDE_NORTH - 0.1, SIDE_ROOF]);
  cornice([HALF, SOUTH], [SIDE_HALF, SIDE_NORTH], FLOOR);
  line = [[HALF, SOUTH + 0.05], [SIDE_HALF - 0.05, SOUTH + 0.05], [SIDE_HALF - 0.05, SIDE_NORTH - 0.05], [HALF, SIDE_NORTH - 0.05]];
  for (i = [0 : 2]) balustrade(line[i], line[i + 1], FLOOR - 0.01, SIDE_PARAPET);
  for (at = [line[1], line[2], [HALF + 0.75, line[0][1]], [HALF + 0.75, line[3][1]]]) {
    pedestal(at, FLOOR - 0.01, SIDE_PARAPET);
    urn(at, SIDE_PARAPET, 0.9);
  }
}

// The curved corridors. Their front follows a quarter of a circle round MIDDLE.
CURVE = [14.95, 19.8];
CURVE_FRONT = 10.15;
CURVE_BACK = 14.1;
CURVE_ROOF = 5.22;
CURVE_STEPS = 9;         // one length of wall, or bay, each
module quarter_ring(inner, outer, low, high) translate([CURVE[0], CURVE[1], low]) linear_extrude(high - low) polygon(concat(
  [for (i = [0 : 2 : 18]) let (a = -90 + i * 5) inner * [cos(a), sin(a)]], [for (i = [18 : -2 : 0]) let (a = -90 + i * 5) outer * [cos(a), sin(a)]]));
module on_curve(turn, radius) translate([CURVE[0], CURVE[1], 0]) rotate(turn) translate([0, -radius, 0]) children();

module corridors() both_sides() {
  material(WALL) quarter_ring(CURVE_FRONT, CURVE_BACK, -0.6, CURVE_ROOF - 0.1);
  material("lead") quarter_ring(CURVE_FRONT + 0.2, CURVE_BACK, CURVE_ROOF - 0.11, CURVE_ROOF);
  material(TRIM) for (step = [0 : 2]) quarter_ring(CURVE_FRONT - 0.5 + step * 0.17, CURVE_FRONT + 0.4, FLOOR - 0.19 * (step + 1), FLOOR - 0.19 * step);
  for (i = [0 : CURVE_STEPS - 1]) let (a = i * 90 / CURVE_STEPS, b = (i + 1) * 90 / CURVE_STEPS, r = CURVE_FRONT + 0.05) {
    balustrade(CURVE + r * [sin(a), -cos(a)], CURVE + r * [sin(b), -cos(b)], FLOOR - 0.01, SIDE_PARAPET);
    on_curve(a, r) { pedestal([0, 0], FLOOR - 0.01, SIDE_PARAPET); urn([0, 0], SIDE_PARAPET, 0.9); }
    on_curve(a, CURVE_FRONT - 0.1) column(5.65, 0.25);
    // A sunk panel high up in each bay, and a small window low down.
    on_curve((a + b) / 2, CURVE_FRONT - 0.06) {
      material(FINE) for (e = [[[-0.62, 3.4], [0.62, 3.5]], [[-0.62, 4.3], [0.62, 4.4]], [[-0.62, 3.4], [-0.52, 4.4]], [[0.52, 3.4], [0.62, 4.4]]]) box([e[0][0], -0.03, e[0][1]], [e[1][0], 0.2, e[1][1]]);
      material(FINE) for (k = [-4 : 4]) translate([k * 0.11, -0.02, 3.78 + 0.022 * k * k]) sphere(r = 0.09 - 0.004 * abs(k), $fn = 5);
      if (i % 2 == 1) { material("sash-window") box([-0.4, -0.02, 0.9], [0.4, 0.2, 2.1]); material(FINE) box([-0.55, -0.05, 2.09], [0.55, 0.2, 2.25]); material(FINE) box([-0.55, -0.07, 0.78], [0.55, 0.2, 0.91]); }
    }
  }
  // The outer side of the corridor has windows and a cornice.
  material(TRIM) for (step = [0 : 1]) quarter_ring(CURVE_BACK - 0.2, CURVE_BACK + 0.35 - step * 0.17, CURVE_ROOF - 0.2 * (step + 1), CURVE_ROOF - 0.2 * step);
  material(TRIM) quarter_ring(CURVE_BACK - 0.2, CURVE_BACK + 0.12, -0.6, 0.7);
  for (i = [0 : CURVE_STEPS - 1]) on_curve((i + 0.5) * 90 / CURVE_STEPS, CURVE_BACK) plain_window(1.4, 2.4);
  for (y = [5.6, 8.1]) translate([SIDE_HALF, y, 0]) rotate(90) plain_window(1.4, 2.4);
  // What fills the corner behind.
  material(WALL) box([HALF - 0.1, SIDE_NORTH - 0.1, -0.6], [SIDE_HALF, 9.7, CURVE_ROOF - 0.1]);
  material("lead") box([HALF - 0.1, SIDE_NORTH - 0.1, CURVE_ROOF - 0.11], [SIDE_HALF, 9.7, CURVE_ROOF]);
}

// The wings are not quite alike. Each is a list of rectangles, [from, to].
EAST = [[[24.2, 19.6], [36.3, 41.9]], [[24.2, 41], [30.6, 42.9]], [[36.2, 19.6], [38.4, 26.6]], [[36.2, 36.6], [43.4, 41.9]]];
WEST = [[[-37.1, 20.4], [-24.4, 26.8]], [[-33.9, 26.7], [-24.4, 36.2]], [[-37.1, 36.1], [-24.4, 41.6]]];
module hipped(from, to, low, high, run) material("lead") hull() {
  box([from[0], from[1], low - 0.05], [to[0], to[1], low]);
  box([from[0] + run, from[1] + run, high - 0.02], [to[0] - run, to[1] - run, high]);
}
module wing_blocks(blocks) {
  for (b = blocks) {
    material(WALL) box([b[0][0], b[0][1], -0.8], [b[1][0], b[1][1], WING_CORNICE - 0.1]);
    cornice(b[0], b[1], WING_CORNICE, out = 0.5);
  }
}
// The seven windows of each wing's front, in two rows, with the middle three in the part that stands out.
module wing_front(ends, middle) for (i = [-3 : 3]) let (x = i * 3.05) translate([x, abs(i) < 2 ? middle : ends, 0]) children();
module wing_windows() {
  translate([0, 0, 0.9]) opening("flat", 1.15, 2.7, depth = 0.22, fill = "sash-window", ring = FINE, ring_width = 0.17, sill = FINE);
  translate([0, 0, 5.35]) opening("flat", 1.1, 2.1, depth = 0.22, fill = "sash-window", ring = FINE, ring_width = 0.15, sill = FINE);
}
module wing_band() {
  material(FINE) for (e = [[-10.6, -4.6, 0], [-4.6, 4.6, -0.5], [4.6, 10.4, 0]]) box([e[0], e[2] - 0.08, 4.65], [e[1], e[2] + 0.05, 4.9]);
  // The balcony over the door.
  material(FINE) box([-1.7, -1.4, 4.7], [1.7, -0.4, 4.92]);
  for (x = [-1.2, 1.2]) material(FINE) hull() { translate([x, 0, 0]) box([-0.12, -1.3, 4.6], [0.12, -0.4, 4.72]); translate([x, 0, 0]) box([-0.12, -0.6, 3.95], [0.12, -0.4, 4.05]); }
  balustrade([-1.6, -1.3], [1.6, -1.3], 4.9, 5.8);
  for (x = [-1.6, 1.6]) balustrade([x, -1.3], [x, -0.5], 4.9, 5.8);
}
module wing_trim() { material(FINE) box([-0.85, -0.22, 3.75], [0.85, 0.05, 3.9]); }
module wings() {
  openings() {
    union() {
      wing_blocks(EAST);
      wing_blocks(WEST);
      material(WALL) box([23.7, 26.8, -0.6], [24.3, 36, WING_CORNICE - 0.1]);
      material(WALL) box([-24.5, 26.8, -0.6], [-23.9, 36, WING_CORNICE - 0.1]);
    }
    translate([24.2, 31.4, 0]) rotate(-90) wing_front(0, -0.5) wing_windows();
    translate([-24.4, 31.4, 0]) rotate(90) wing_front(0, -0.5) wing_windows();
    for (i = [-1.5 : 1.5]) translate([30.2 + i * 2.9, 19.6, 0]) wing_windows();
    for (i = [-1.5 : 1.5]) translate([-30.6 + i * 2.9, 20.4, 0]) wing_windows();
  }
  translate([24.2, 31.4, 0]) rotate(-90) { wing_front(0, -0.5) wing_trim(); wing_band(); }
  translate([-24.4, 31.4, 0]) rotate(90) { wing_front(0, -0.5) wing_trim(); wing_band(); }
  cornice([23.7, 26.8], [24.3, 36], WING_CORNICE, out = 0.5);
  cornice([-24.5, 26.8], [-23.9, 36], WING_CORNICE, out = 0.5);
  // Roofs behind the parapets.
  hipped([25, 20.4], [35.6, 41.8], WING_CORNICE, WING_TOP, 2.4);
  hipped([25, 20.4], [37.8, 26], WING_CORNICE, 10.3, 2);
  hipped([33, 37.2], [42.8, 41.3], WING_CORNICE, 10.4, 1.9);
  hipped([-33.3, 21.1], [-25.1, 41], WING_CORNICE, 10.6, 3.2);
  hipped([-36.5, 21.1], [-25.1, 26.2], WING_CORNICE, 10.8, 2.4);
  hipped([-36.5, 36.8], [-25.1, 41], WING_CORNICE, 10.8, 2);
  east = [[43.3, 41.8], [30.5, 41.8], [30.5, 42.8], [24.3, 42.8], [24.3, 36], [23.8, 36], [23.8, 26.8], [24.3, 26.8], [24.3, 19.7], [38.3, 19.7], [38.3, 26.5], [36.2, 26.5], [36.2, 36.7], [43.3, 36.7], [43.3, 41.8]];
  west = [[-37, 41.5], [-24.5, 41.5], [-24.5, 36], [-24, 36], [-24, 26.8], [-24.5, 26.8], [-24.5, 20.5], [-37, 20.5], [-37, 26.7], [-33.8, 26.7], [-33.8, 36.2], [-37, 36.2], [-37, 41.5]];
  for (line = [east, west], i = [0 : len(line) - 2]) {
    balustrade(line[i], line[i + 1], WING_CORNICE - 0.01, WING_PARAPET);
    pedestal(line[i], WING_CORNICE - 0.01, WING_PARAPET);
  }
  // Chimneys: middle, size.
  for (c = [[[-30.2, 35.6], [5.2, 1.5], 12.55], [[-29.8, 26.7], [4.6, 1.5], 12.5], [[30.1, 32.2], [1.4, 2.6], 12.45], [[33.1, 26], [2.6, 1.2], 12.4], [[31, 40.2], [1.6, 2.4], 12.1], [[38.3, 41.4], [2.6, 1.5], 12.1], [[28.6, 20.2], [2, 1.3], 12.05]])
    translate([c[0][0], c[0][1], 9]) chimney(c[1], c[2] - 9.5, "render", pots = 3);
  // The slanting corner behind the east wing.
  material(WALL) translate([0, 0, -0.8]) linear_extrude(9.5) polygon([[36.2, 36.7], [36.2, 34.5], [40.3, 33.2], [42, 33.2], [44.6, 36], [44.6, 36.9]]);
  material("lead") translate([0, 0, 8.69]) linear_extrude(0.15) polygon([[36.1, 36.7], [36.1, 34.4], [40.2, 33.1], [42.1, 33.1], [44.8, 36], [44.8, 36.9]]);
}

main_block();
ground_floor();
main_trim();
chimneys();
side_rooms();
corridors();
wings();

// The backs of the wings, which no photograph shows, have the same windows, drawn more simply.
module plain_window(z, high) { material("sash-window") box([-0.55, -0.05, z], [0.55, 0.05, z + high]); material(FINE) { box([-0.75, -0.1, z - 0.15], [0.75, 0.05, z]); box([-0.75, -0.1, z + high], [0.75, 0.05, z + high + 0.18]); } }
module plain_windows() { plain_window(0.9, 2.7); plain_window(5.35, 2.1); }
for (y = [22, 25.1, 37.5, 40.2]) translate([-37.1, y, 0]) rotate(-90) plain_windows();
for (x = [-34.6, -30.8, -27]) translate([x, 41.6, 0]) rotate(180) plain_windows();
for (y = [21.4, 24.8]) translate([38.4, y, 0]) rotate(90) plain_windows();
for (x = [32.6, 36.6, 40.6]) translate([x, 41.9, 0]) rotate(180) plain_windows();

// The Court House, the corridor that links it to the former North West Sound Archive, and that building.
// Lengths are in metres. Zero is the south-east corner of the Court House's upper floor, at the level of the small courtyard,
// 108.9 m above the sea. x runs east and y north along the Court House. The ground on the west is 1 to 3 m lower.
// Plans and heights are from the measured drawings of 2008 (oxford-archaeology-2008, figures 10 to 14), moved as one piece
// by about half a metre to fit the laser survey of 2018, which agrees with their heights within 0.2 m.

use <openheritage-1.scad>

BASE = -4;
COURT = [8, 6.2];         // the Court House's upper floor, west to east and south to north
JETTY = 0.22;             // how far that floor stands out over the lower one
ARCHIVE = [-4.17, -17.13]; // the south-east corner of the Sound Archive
ARCHIVE_TURN = -18.1;
DEEP = 9.75;              // the Sound Archive from east to west
LONG = 11.1;              // and from south to north
GABLET = [5.38, 9.9];     // the west gable, along the same line
RIDGE = [-3.47, 7.5];     // [x, height]
SLOPE_EAST = 0.65;        // metres down for each metre out, from the laser points
SLOPE_WEST = 0.61;
GABLET_RIDGE = 7.05;
GABLET_EAVE = 5.0;
MIDDLE = (GABLET[0] + GABLET[1]) / 2;
function roof(x) = RIDGE[1] - (x > RIDGE[0] ? (x - RIDGE[0]) * SLOPE_EAST : (RIDGE[0] - x) * SLOPE_WEST);
function line(from, to) = [[to, roof(to)], RIDGE, [from, roof(from)]];
WALL = "worn-grey-stone";
ROUGH = "rubble";
SQUARED = "worn-grey-stone";
TRIM = "buff-sandstone";
COPING = "york-stone";

module east(y, z = 0, x = 0) translate([x, y, z]) rotate(90) children();
module west(y, z = 0, x = 0) translate([x, y, z]) rotate(-90) children();
module north(x, z = 0, y = 0) translate([x, y, z]) rotate(180) children();
module south(x, z = 0, y = 0) translate([x, y, z]) children();
module along_y(from, to) translate([0, to, 0]) rotate([90, 0, 0]) linear_extrude(to - from) children();
module along_x(from, to) translate([from, 0, 0]) rotate([90, 0, 90]) linear_extrude(to - from) children();
module lower(line, d) polygon(concat([for (p = line) p], [for (i = [len(line) - 1 : -1 : 0]) line[i] - [0, d]]));
module block(outline, from, to) translate([0, 0, from]) linear_extrude(to - from) polygon(outline);
module body(from) polygon(concat([for (p = line(from, 0)) p - [0, 0.08]], [[from, BASE], [0, BASE]]));
module archive() translate([ARCHIVE[0], ARCHIVE[1], 0]) rotate(ARCHIVE_TURN) children();

// A stone bracket under a jetty: 0 is the middle of its top, on the face of the lower wall
module corbel(out, high, wide = 0.2) material(TRIM) translate([-wide / 2, 0, 0]) rotate([90, 0, 90]) linear_extrude(wide)
  polygon([[0.05, 0], [-out, 0], [-out, -high * 0.35], [-out * 0.55, -high * 0.5], [-out * 0.5, -high * 0.8], [0.05, -high]]);

// The windows with stone bars that both buildings have
module lattice(width, height, lights, transoms = [], hood = false, glass = "diamond-leads")
  mullioned_window(width, height, lights, transoms, depth = 0.24, stone = TRIM, glass = glass, bar = 0.11, hood = hood,
    ring = TRIM, ring_width = 0.16, proud = 0.03, sill = TRIM);

part("court-house") {
  outline = [[0, 0], [0, COURT[1]], [-COURT[0], COURT[1]], [-COURT[0], 0]];
  corners = [[0, 0], [0, COURT[1]], [-COURT[0], COURT[1]], [-COURT[0], 0], [0, 0]];
  openings() {
    union() {
      material(WALL) block(outline, 2.65, 6.95);
      material(ROUGH) box([-COURT[0] + JETTY, 0.02, BASE], [-JETTY, COURT[1], 2.7]);
      // the east side of the lower floor is squared like the upper one
      material(WALL) box([-1, 0.45, BASE], [-JETTY + 0.02, COURT[1], 2.7]);
    }
    for (x = [-4.29, -1.83]) south(x, 4.1) lattice(1.2, 1.56, 2, [0.85]);
    east(3.05, 3.7) lattice(2.75, 1.9, 5, [1.2], hood = true);
    west(3.05, 3.7, -COURT[0]) lattice(2.75, 1.9, 5, [1.2], hood = true);
    for (y = [1.91, 3.09, 4.27]) east(y, 1.6, 0.02 - JETTY) opening("flat", 0.13, 0.7, depth = 0.3, fill = "window-glass", sides = WALL);
    for (y = [1.7, 2.95, 4.2]) west(y, 1.6, JETTY - COURT[0]) opening("flat", 0.2, 0.75, depth = 0.3, fill = "window-glass", ring = WALL, ring_width = 0.22, proud = 0.02);
    // the small windows that look into the courtyard, below its roof
    for (w = [[-5.15, 0.35], [-3.83, 0.32], [-2.25, 0.78]]) south(w[0], 1.45, 0.02)
      opening("flat", w[1], 0.72, depth = 0.2, fill = "window-glass", ring = TRIM, ring_width = 0.12, proud = 0.02);
  }
  // sill band, brackets and cornice
  cornice([[-5.05, 0], [0, 0], [0, COURT[1]]], 3.6, out = 0.1, high = 0.18, stone = TRIM, kind = "plain");
  cornice([[-COURT[0], COURT[1]], [-COURT[0], 0]], 3.6, out = 0.12, high = 0.18, stone = TRIM, kind = "plain");
  material(TRIM) box([-0.04, -0.03, 2.62], [0.05, COURT[1], 2.78]);
  material(TRIM) box([-COURT[0] - 0.05, 0, 2.62], [-COURT[0] + 0.04, COURT[1], 2.78]);
  for (i = [0 : 9]) {
    east(0.16 + i * (COURT[1] - 0.32) / 9, 2.66, 0.02 - JETTY) corbel(JETTY, 0.36);
    west(0.16 + i * (COURT[1] - 0.32) / 9, 2.66, JETTY - COURT[0]) corbel(JETTY, 0.3);
  }
  cornice(corners, 6.7, out = 0.2, high = 0.2, stone = TRIM);
  // battlements: eight merlons on the long sides and six on the short ones
  material(WALL) for (side = [[[-8, 0], [0, 0]], [[0, 0], [0, 6.2]], [[0, 6.2], [-8, 6.2]], [[-8, 6.2], [-8, 0]]])
    battlements(side, 0.32, 6.9, 7.15, 7.64, merlon = 0.55, gap = 0.52, cap = 0);
  material(TRIM) for (side = [[[-8, 0], [0, 0]], [[0, 0], [0, 6.2]], [[0, 6.2], [-8, 6.2]], [[-8, 6.2], [-8, 0]]])
    battlements(side, 0.36, 7.13, 7.18, 7.7, merlon = 0.55, gap = 0.52, cap = 0.12);
  // the point in the north battlements over the ridge of the stables
  north(-3.05, 0, COURT[1]) {
    material(WALL) slab(0.32) polygon([[-0.7, 6.9], [0.7, 6.9], [0.7, 7.3], [0, 7.75], [-0.7, 7.3]]);
    material(TRIM) slab(0.36, 0.04) polygon([[-0.75, 7.25], [0, 7.73], [0.75, 7.25], [0.75, 7.37], [0, 7.87], [-0.75, 7.37]]);
  }
  // the hipped roof
  material("stone-slate") hull() {
    box([-7.7, 0.3, 6.9], [-0.3, 5.9, 7.02]);
    box([-5.35, 3.45, 8.1], [-2.65, 3.65, 8.18]);
  }
  material("lead") {
    box([-5.45, 3.4, 8.1], [-2.55, 3.7, 8.23]);
    for (a = [[-5.4, -7.65], [-2.6, -0.35]], y = [0.35, 5.85]) hull() {
      translate([a[0], 3.55, 8.15]) cube(0.12, center = true);
      translate([a[1], y, 7.02]) cube(0.12, center = true);
    }
    box([-4.3, 3.25, 8.1], [-3.7, 3.85, 8.45]);
  }
  // the tall chimney at the north-west
  translate([-6.6, COURT[1] + 0.02, BASE + 7]) {
    material(WALL) translate([-0.4, -0.3, 0]) cube([0.8, 0.62, 5.7]);
    material(TRIM) {
      translate([-0.48, -0.38, 5.65]) cube([0.96, 0.78, 0.16]);
      translate([0, 0, 5.8]) linear_extrude(0.35, scale = [0.8, 0.75]) square([0.84, 0.66], center = true);
    }
    material("shadow") translate([-0.2, -0.1, 6.1]) cube([0.4, 0.2, 0.06]);
  }
  // the stone post with a ball beside the east wall
  translate([0.12, 3.3, 0]) material(TRIM) {
    box([-0.2, -0.2, -0.5], [0.2, 0.2, 1.75]);
    box([-0.26, -0.26, 1.7], [0.26, 0.26, 1.85]);
    translate([0, 0, 1.85]) turned([[0.1, 0], [0.07, 0.08], [0.17, 0.2], [0.17, 0.32], [0.05, 0.42]], 10);
  }
}

// The two-storey corridor, 2 m wide, with one slope of roof that falls to the courtyard
CORRIDOR_WEST = [[-8.6, -4.7], [-7.98, 0.1]];
CORRIDOR_EAST = [[-6.35, -4.9], [-5.13, 0.1]];
part("corridor") {
  outline = [CORRIDOR_WEST[0], CORRIDOR_EAST[0], CORRIDOR_EAST[1], CORRIDOR_WEST[1]];
  openings() {
    union() {
      material(WALL) block(outline, 2.65, 5.4);
      material(ROUGH) block([for (i = [0 : 3]) outline[i] + [i == 0 || i == 3 ? 0.18 : 0, 0]], BASE, 2.7);
      material(WALL) block([CORRIDOR_EAST[0] - [0.5, 0], CORRIDOR_EAST[0], CORRIDOR_EAST[1], CORRIDOR_EAST[1] - [0.5, 0]], 0, 2.7);
      material(WALL) block([CORRIDOR_WEST[0], CORRIDOR_WEST[0] + [0.5, 0], CORRIDOR_WEST[1] + [0.5, 0], CORRIDOR_WEST[1]], 5.3, 6.4);
    }
    for (d = [1.7, 3.67]) stand(CORRIDOR_EAST[0], CORRIDOR_EAST[1]) translate([d, 0, 3.75])
      opening("pointed", 0.26, 1.0, depth = 0.25, fill = "diamond-leads", ring = TRIM, ring_width = 0.2, proud = 0.04, sill = TRIM);
    // the wide arch to the courtyard, closed by a dark door between two windows
    stand(CORRIDOR_EAST[0], CORRIDOR_EAST[1]) translate([3.55, 0, 0])
      opening("segmental", 2.45, 2.05, depth = 0.3, fill = "dark-blue-paint", ring = TRIM, ring_width = 0.3, proud = 0.03, rise = 0.5);
  }
  stand(CORRIDOR_EAST[0], CORRIDOR_EAST[1]) for (x = [2.82, 4.28]) translate([x, 0.2, 0.85]) material("diamond-leads") box([-0.24, 0, 0], [0.24, 0.1, 0.75]);
  cornice(CORRIDOR_EAST, 5.6, out = 0.18, high = 0.35, stone = TRIM);
  cornice(CORRIDOR_EAST, 3.6, out = 0.1, high = 0.18, stone = TRIM, kind = "plain");
  cornice([CORRIDOR_WEST[1], CORRIDOR_WEST[0]], 5.05, out = 0.14, high = 0.14, stone = TRIM, kind = "plain");
  stand(CORRIDOR_WEST[1], CORRIDOR_WEST[0]) for (i = [0 : 5]) translate([0.5 + i * 0.75, 0.19, 2.68]) corbel(0.19, 0.22, 0.34);
  // roof: a wedge between the west parapet and the courtyard eave
  material("stone-slate") hull() {
    block([CORRIDOR_EAST[0] - [0.05, 0], CORRIDOR_EAST[0] + [0.12, 0], CORRIDOR_EAST[1] + [0.12, 0], CORRIDOR_EAST[1] - [0.05, 0]], 5.45, 5.6);
    block([CORRIDOR_WEST[0] + [0.45, 0], CORRIDOR_WEST[0] + [0.55, 0], CORRIDOR_WEST[1] + [0.55, 0], CORRIDOR_WEST[1] + [0.45, 0]], 5.4, 6.3);
  }
  material(COPING) block([CORRIDOR_WEST[0] - [0.05, 0], CORRIDOR_WEST[0] + [0.55, 0], CORRIDOR_WEST[1] + [0.55, 0], CORRIDOR_WEST[1] - [0.05, 0]], 6.36, 6.46);
  // the buttress on the west
  material("brown-brick") stand([-7.9, -2.35], [-8.05, -3.25]) box([0, -1, BASE], [0.88, 0.3, 1.05]);
}

part("sound-archive") archive() {
  openings() {
    union() {
      material(SQUARED) {
        along_y(-0.12, GABLET[0] + 0.1) body(-DEEP);
        along_y(GABLET[0], LONG) body(-8.2);
        along_x(-DEEP - 0.12, RIDGE[0]) polygon([[GABLET[0], 2.65], [GABLET[1], 2.65], [GABLET[1], GABLET_EAVE - 0.1], [MIDDLE, GABLET_RIDGE - 0.1], [GABLET[0], GABLET_EAVE - 0.1]]);
      }
      material(ROUGH) {  // the west side is of rough stone below the gable and beside it
        box([-DEEP + 0.12, GABLET[0], BASE], [-7, GABLET[1], 2.7]);
        box([-DEEP - 0.02, -0.1, BASE], [-DEEP + 0.4, GABLET[0], roof(-DEEP) - 0.1]);
        box([-8.22, GABLET[1], BASE], [-7.8, LONG - 0.02, roof(-8.2) - 0.1]);
      }
    }
    // east
    for (y = [1.34, 4.27]) east(y, 3.3) lattice(1.15, 1.4, 2);
    east(2.95, 0.75) lattice(2.3, 1.3, 4);
    east(8.3, 0.75) lattice(2.7, 1.75, 5, [1.15], hood = true);
    // south
    south(-5.45, 3.12, -0.12) lattice(1.1, 1.45, 2);
    south(-5.45, 0.42, -0.12) lattice(1.1, 1.45, 2);
    // north, over the entrance
    for (x = [-4.7, -2.1]) north(x, 3.8, LONG) lattice(1.2, 1.55, 2, [0.75], hood = true);
    // west
    west(3.85, 1.2, -DEEP) lattice(1.2, 2.0, 2, [1.05], glass = "window-glass", hood = true);
    west(1.25, 2.8, -DEEP) sash_window(0.8, 0.7, panes = [2, 1], ring = TRIM, sill = TRIM);
    west(1.25, 0.4, -DEEP) sash_window(0.8, 1.2, panes = [2, 1], ring = TRIM, sill = TRIM);
    west(10.35, 0.65, -8.2) sash_window(0.6, 1.0, panes = [2, 1], ring = TRIM, sill = TRIM);
    west(MIDDLE, 4.0, -DEEP - 0.12) lattice(1.75, 1.35, 3, [0.75], glass = "window-glass");
  }
  // corner stones
  for (c = [[0, -0.12, 90, 5], [0, LONG, 180, 5], [-DEEP, -0.12, 0, 3.4]]) translate([c[0], c[1], -2]) rotate(c[2]) corner_stones(c[3] + 2, stone = TRIM, course = 0.36, proud = 0.025);
  for (c = [[GABLET[0], 0], [GABLET[1], -90]]) translate([-DEEP - 0.12, c[0], 2.75]) rotate(c[1]) corner_stones(2.1, stone = TRIM, course = 0.35, proud = 0.025);
  // brackets under the west gable
  material(TRIM) box([-DEEP - 0.17, GABLET[0] - 0.05, 2.6], [-DEEP, GABLET[1] + 0.05, 2.76]);
  for (i = [0 : 7]) west(GABLET[0] + 0.2 + i * (GABLET[1] - GABLET[0] - 0.4) / 7, 2.62, -DEEP + 0.12) corbel(0.24, 0.5, 0.18);
  // roofs
  material("stone-slate") {
    along_y(-0.1, GABLET[0]) lower([for (p = line(-DEEP - 0.25, 0.3)) p], 0.14);
    along_y(GABLET[0] - 0.05, LONG) lower([for (p = line(-8.4, 0.3)) p], 0.14);
    along_x(-DEEP - 0.1, RIDGE[0] - 0.4) lower([[GABLET[0] - 0.22, GABLET_EAVE - 0.2], [MIDDLE, GABLET_RIDGE], [GABLET[1] + 0.22, GABLET_EAVE - 0.2]], 0.14);
  }
  material(COPING) {
    along_y(-0.1, LONG) polygon([[RIDGE[0] - 0.17, RIDGE[1] - 0.12], RIDGE + [0, 0.1], [RIDGE[0] + 0.17, RIDGE[1] - 0.12]]);
    along_x(-DEEP, RIDGE[0] - 0.6) polygon([[MIDDLE - 0.17, GABLET_RIDGE - 0.14], [MIDDLE, GABLET_RIDGE + 0.1], [MIDDLE + 0.17, GABLET_RIDGE - 0.14]]);
    // flat stones up the gables
    along_y(-0.17, 0.2) lower([for (p = line(-DEEP - 0.1, 0.2)) p + [0, 0.07]], 0.2);
    along_y(LONG - 0.32, LONG + 0.05) lower([for (p = line(-8.3, 0.2)) p + [0, 0.07]], 0.2);
    along_x(-DEEP - 0.2, -DEEP + 0.15) lower([[GABLET[0] - 0.22, GABLET_EAVE - 0.1], [MIDDLE, GABLET_RIDGE + 0.1], [GABLET[1] + 0.22, GABLET_EAVE - 0.1]], 0.2);
    for (y = [-0.17, LONG - 0.32]) box([-0.05, y, roof(0.25) - 0.5], [0.38, y + 0.37, roof(0.25) + 0.05]);
    box([-DEEP - 0.35, -0.17, roof(-DEEP) - 0.6], [-DEEP + 0.05, 0.2, roof(-DEEP) - 0.02]);
    for (y = GABLET) box([-DEEP - 0.19, y - 0.16, GABLET_EAVE - 0.55], [-DEEP + 0.15, y + 0.16, GABLET_EAVE - 0.12]);
    translate([-DEEP - 0.03, MIDDLE, GABLET_RIDGE]) turned([[0.12, 0], [0.12, 0.2], [0.05, 0.28], [0.08, 0.36], [0.05, 0.42], [0.14, 0.53], [0.14, 0.63], [0.05, 0.74]], 10);
  }
  cornice([[0, 0.2], [0, LONG - 0.3]], roof(0.3) + 0.02, out = 0.32, high = 0.3, stone = COPING);
  cornice([[-DEEP, GABLET[0] - 0.05], [-DEEP, 0.2]], roof(-DEEP - 0.25) + 0.02, out = 0.25, high = 0.14, stone = "black-iron", kind = "plain");
  // chimneys: across the south gable, on the north gable, and in the middle of the west gable's ridge
  translate([RIDGE[0] - 0.02, 0.24, 6.6]) chimney_stack([1.57, 0.6], 2.35, stone = TRIM, cap = "moulded", trim = COPING, pots = 3, pot_height = 0.12);
  translate([RIDGE[0] - 0.02, LONG - 0.35, 6.6]) chimney_stack([0.93, 0.6], 2.35, stone = TRIM, cap = "moulded", trim = COPING, pots = 2, pot_height = 0.12);
  translate([-6.4, MIDDLE, 6.4]) chimney_stack([0.62, 1.08], 2.8, stone = TRIM, cap = "moulded", trim = COPING, foot = 0.9, pots = 2, pot = "crown", pot_height = 0.65, clay = "clay-pot");
}

// The single-storey entrance with a flat roof, and the wall with an arch in front of the courtyard
part("porch") {
  archive() {
    openings() {
      union() {
        material(SQUARED) box([-6.6, LONG - 0.1, BASE], [-0.2, 13.2, 2.75]);
        material(TRIM) box([-1, 10.92, BASE], [0.28, 13.24, 2.75]);
      }
      east(12.05, -0.4, 0.28) opening("four-centred", 1.05, 2.25, depth = 0.4, fill = "timber", ring = TRIM, ring_width = 0.16, proud = 0.06, rise = 0.28);
      for (x = [-5.72, -4.06, -1.5]) north(x, 0.55, 13.2) opening("flat", 0.45, 1.15, depth = 0.2, fill = "diamond-leads", ring = TRIM, ring_width = 0.08);
    }
    material("black-iron") for (z = [0.05, 1.3]) box([-0.16, 11.62, z], [-0.1, 12.45, z + 0.06]);
    // square moulding over the door, plinth, cornice and the low blocks above it
    material(TRIM) {
      box([0.2, 11.2, 2.08], [0.38, 12.9, 2.2]);
      for (y = [11.2, 12.8]) box([0.2, y, 1.8], [0.38, y + 0.1, 2.2]);
      for (y = [10.86, 12.86]) box([0, y, BASE], [0.35, y + 0.44, 0.05]);
      box([-1, 10.95, 2.7], [0.24, 13.2, 3.0]);
    }
    cornice([[-0.05, 10.92], [0.28, 10.92], [0.28, 13.24], [-1, 13.24]], 2.78, out = 0.16, high = 0.28, stone = TRIM);
    material("weathered-lead") {
      for (y = [11, 11.8, 12.6]) box([-0.25, y, 2.95], [0.27, y + 0.55, 3.1]);
      box([-6.6, LONG - 0.1, 2.72], [-1, 13.2, 2.84]);
    }
  }
  // the wall: solid beside the porch, then an arch that springs across to the Court House
  stand([-0.72, -4.4], [-0.28, 0.1]) {
    material(ROUGH) slab(0.42) polygon(concat([[0, BASE], [2.05, BASE], [2.05, 2.05]],
      [for (i = [1 : 9]) let (t = i / 10) [2.05 + 2.47 * t, 2.05 + 0.5 * 4 * t * (1 - t)]], [[4.52, 2.05], [4.52, 3.05], [0, 3.05]]));
    material(COPING) translate([0, 0.21, 3.0]) rotate([90, 0, 90]) linear_extrude(4.5) polygon([[-0.26, 0], [0.26, 0], [0.26, 0.06], [0, 0.18], [-0.26, 0.06]]);
    material(TRIM) translate([4.3, 0, 1.75]) box([-0.1, -0.04, 0], [0.22, 0.46, 0.35]);
  }
}

// Laser points of 2018 show a flat roof here, where the drawings of 2008 have an open courtyard
part("courtyard-roof") material("lead") block([[-5.3, 0.05], [-0.4, 0.05], [-0.85, -4.6], [-6.4, -3.1], [-5.9, -2.7]], 2.7, 2.84);

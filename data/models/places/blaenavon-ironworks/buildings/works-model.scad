use <openheritage-1.scad>

// A model in rusted steel of the ironworks at work, on a drum of brick. The sizes and places of its parts were worked out
// from two photographs. The middle of the steel plate is the zero, x runs along the furnaces and y towards the hill,
// as at the real works. Heights are above the plate.
RUST = "clay-pot";             // the plain colour that is nearest to the orange rust
HOLE = "rail";                 // windows, doors and tracks, darker than the rest
PLATE = 0.9;
STEP = 0.0115;                // one sheet of steel in the banks
TERRACE = 0.175;              // the ground behind the furnaces
HILL = 0.24;                  // the top of the hill

function mix(a, b, t) = [for (i = [0 : len(a) - 1]) a[i] * (1 - t) + b[i] * t];
// Cuts the corners off a shape, so that it looks like a curve
function softened(shape) = [for (i = [0 : len(shape) - 1]) let (next = shape[(i + 1) % len(shape)]) each [mix(shape[i], next, 0.2), mix(shape[i], next, 0.8)]];
module sheet(low, high, shape, soft = false) translate([0, 0, low]) linear_extrude(high - low) polygon(soft ? softened(shape) : shape);
// Sheets of steel one on another, whose edges go from the shape `first` to the shape `last`
module sheets(low, high, count, first, last, soft = false) {
  rise = (high - low) / count;
  for (i = [0 : count - 1]) sheet(low + i * rise - 0.002, low + (i + 1) * rise, mix(first, last, i / max(1, count - 1)), soft);
}
// A building with a pitched roof. The library's `house` has a roof as thick as a real one, which is too thick here.
module home(from, to, base, eaves, ridge, along = "x", hip = 0) {
  middle = (from + to) / 2;
  long = (along == "x" ? to - from : [to[1] - from[1], 0])[0] / 2;
  half = (along == "x" ? to[1] - from[1] : to[0] - from[0]) / 2;
  material(RUST) translate(middle) rotate(along == "x" ? 0 : 90) if (hip > 0) hull() {
    translate([-long, -half, base]) cube([2 * long, 2 * half, eaves - base]);
    translate([-long + hip, -0.001, base]) cube([2 * (long - hip), 0.002, ridge - base]);
  } else translate([-long, 0, 0]) rotate([90, 0, 90]) linear_extrude(2 * long)
    polygon([[-half, base], [half, base], [half, eaves], [0, ridge], [-half, eaves]]);
}

// A small arched or square opening. `face` is the way the wall looks.
module hole(at, wide, high, face = "front", round = true) {
  shape = round ? [[-wide / 2, 0], [wide / 2, 0], [wide / 2, high * 0.65], [wide / 4, high * 0.95], [-wide / 4, high * 0.95], [-wide / 2, high * 0.65]]
    : [[-wide / 2, 0], [wide / 2, 0], [wide / 2, high], [-wide / 2, high]];
  material(HOLE) translate(at) rotate([90, 0, face == "left" ? -90 : 0]) translate([0, 0, -0.002]) linear_extrude(0.003) polygon(shape);
}
module pipe(from, to, radius) {
  way = to - from;
  translate(from) rotate([0, acos(way[2] / norm(way)), atan2(way[1], way[0])]) cylinder(r = radius, h = norm(way), $fn = 8);
}
module post(x, y, top, wide = 0.006) box([x - wide / 2, y - wide / 2, -0.002], [x + wide / 2, y + wide / 2, top]);

module drum() {
  material("paving") translate([0, 0, -0.3]) cylinder(r = 1.9, h = 0.34, $fn = 32);
  material("old-red-brick") translate([0, 0, -0.2]) cylinder(r = 1.2, h = PLATE + 0.18, $fn = 40);
  material(RUST) translate([0, 0, PLATE - 0.03]) cylinder(r = 1.27, h = 0.03, $fn = 48);
}

// The ground: two wide steps in front, the hill behind, and the banks between them
module ground() material(RUST) {
  nose = [[-0.56, -0.36], [-0.635, -0.40], [-0.41, -0.75], [-0.22, -1.04], [-0.04, -1.17], [0.14, -1.21], [0.32, -1.17], [0.49, -1.02], [0.70, -0.69], [0.93, -0.10], [0.99, 0.15], [0.60, 0.15], [0.28, -0.12], [-0.2, -0.2]];
  second = [[-0.50, -0.35], [-0.557, -0.39], [-0.36, -0.73], [-0.19, -0.99], [-0.03, -1.10], [0.14, -1.14], [0.32, -1.10], [0.49, -0.97], [0.69, -0.67], [0.925, -0.10], [0.985, 0.15], [0.60, 0.13], [0.28, -0.13], [-0.2, -0.21]];
  sheet(-0.002, STEP, nose, true);
  sheet(0, 2 * STEP, second, true);
  // Under the cottages in front
  sheets(2 * STEP, 5 * STEP, 3,
    [[-0.21, -0.74], [-0.22, -0.84], [-0.17, -0.95], [-0.03, -1.05], [0.14, -1.09], [0.32, -1.05], [0.49, -0.93], [0.68, -0.65], [0.92, -0.10], [0.98, 0.15], [0.60, 0.11], [0.31, -0.2], [0.31, -0.70]],
    [[-0.19, -0.74], [-0.20, -0.83], [-0.15, -0.90], [-0.03, -0.95], [0.14, -0.98], [0.32, -0.95], [0.48, -0.86], [0.66, -0.62], [0.91, -0.10], [0.97, 0.15], [0.60, 0.09], [0.33, -0.2], [0.33, -0.70]], true);
  box([-0.17, -0.72, 0.001], [0.30, -0.16, 0.045]);
  // Under the cottages on the right
  sheets(5 * STEP, 9 * STEP, 4,
    [[0.36, -0.28], [0.35, -0.64], [0.31, -0.70], [0.32, -0.78], [0.45, -0.84], [0.62, -0.73], [0.78, -0.46], [0.91, -0.08], [0.97, 0.15], [0.60, 0.08]],
    [[0.52, -0.24], [0.52, -0.40], [0.53, -0.47], [0.58, -0.54], [0.64, -0.54], [0.70, -0.46], [0.78, -0.30], [0.90, -0.02], [0.965, 0.15], [0.60, 0.07]], true);
  // The bank at the left end
  sheets(0, TERRACE, 15,
    [[-1.133, 0.217], [-0.90, 0.217], [-0.74, 0.40], [-0.74, 0.78], [-0.99, 0.70]],
    [[-0.955, 0.745], [-0.93, 0.725], [-0.74, 0.76], [-0.74, 0.78], [-0.95, 0.785]]);
  intersection() {
    translate([0, 0, -0.01]) cylinder(r = 1.255, h = 0.3, $fn = 48);
    union() {
      sheet(0, TERRACE, [[-0.955, 0.77], [-0.70, 0.77], [-0.69, 0.83], [0.56, 0.83], [0.8, 0.9], [0.9, 1.2], [-1, 1.2]]);
      sheet(0, TERRACE + 0.012, [[-1.0, 0.93], [-0.52, 1.0], [-0.52, 1.2], [-1.0, 1.2]]);
      sheet(0, HILL, [[-0.50, 1.02], [-0.157, 0.965], [0.46, 0.965], [0.7, 1.0], [0.84, 0.82], [0.87, 0.39], [1.0, 0.39], [1.1, 0.7], [0.9, 1.3], [-0.5, 1.3]]);
      // From the furnaces round to the bridge
      sheets(0, HILL, 14,
        [[0.52, 0.60], [0.60, 0.56], [0.62, 0.38], [1.02, 0.38], [1.02, 0.70], [0.8, 1.1], [0.46, 0.99]],
        [[0.50, 0.955], [0.70, 0.985], [0.86, 0.38], [1.005, 0.38], [1.005, 0.70], [0.8, 1.1], [0.46, 0.99]]);
      // In front of the bridge
      sheets(7 * STEP, HILL, 12,
        [[0.72, 0.30], [0.65, 0.18], [0.64, 0.02], [0.70, -0.06], [0.79, -0.08], [0.90, 0.00], [0.975, 0.14], [1.02, 0.39], [0.72, 0.39]],
        [[0.84, 0.30], [0.845, 0.26], [0.85, 0.24], [0.87, 0.225], [0.885, 0.22], [0.90, 0.215], [0.94, 0.215], [0.965, 0.24], [1.005, 0.39], [0.84, 0.39]]);
      sheets(0, 8 * STEP, 6, [[0.575, 0.05], [0.8, 0.0], [0.8, 0.39], [0.575, 0.39]], [[0.575, 0.21], [0.8, 0.17], [0.8, 0.39], [0.575, 0.39]]);
    }
  }
}

module furnace(left, right) {
  middle = (left + right) / 2;
  wide = right - left;
  material(RUST) {
    translate([middle, 0.765, -0.002]) hull() {
      translate([-wide / 2 - 0.012, -0.10, 0]) cube([wide + 0.024, 0.18, 0.001]);
      translate([-wide / 2, -0.06, TERRACE + 0.002]) cube([wide, 0.14, 0.001]);
    }
    for (x = [left, right - 0.006]) box([x, 0.705, TERRACE], [x + 0.006, 0.84, TERRACE + 0.012]);
    box([left + 0.003, 0.705, TERRACE], [right - 0.003, 0.711, TERRACE + 0.012]);
    translate([middle, 0.77, TERRACE]) cylinder(r = 0.028, h = 0.018, $fn = 12);
  }
}

module furnaces() {
  furnace(-0.678, -0.551);
  furnace(-0.525, -0.380);
  furnace(-0.191, -0.063);
  furnace(0.180, 0.315);
  furnace(0.375, 0.523);
  material(RUST) translate([0.03, 0.73, 0]) {
    cylinder(r1 = 0.062, r2 = 0.05, h = TERRACE - 0.01, $fn = 16);
    translate([0, 0, TERRACE - 0.012]) cylinder(r = 0.066, h = 0.016, $fn = 16);
    translate([0, 0, TERRACE]) cylinder(r = 0.028, h = 0.022, $fn = 12);
  }
  // The houses where the furnaces were filled
  for (x = [-0.44, 0.247, 0.449]) {
    home([x - 0.062, 0.845], [x + 0.062, 0.955], TERRACE - 0.01, 0.228, 0.258, "y");
    hole([x, 0.845, TERRACE + 0.004], 0.07, 0.06);
  }
  home([-0.86, 0.83], [-0.665, 0.915], TERRACE - 0.01, 0.203, 0.235);
  // Arches along the foot of the hill
  for (i = [0 : 5]) translate([-0.45 + i * 0.054, 1.012 - i * 0.0086, 0]) hole([0, 0, TERRACE], 0.03, 0.026);
  for (i = [0 : 7]) hole([-0.12 + i * 0.054, 0.965, TERRACE], 0.03, 0.026);
}

// The cast houses, whose gables look at the yard
module cast_house(left, right, arch) {
  middle = (left + right) / 2;
  home([left, 0.365], [right, 0.70], -0.002, 0.063, 0.108, "y");
  hole([middle, 0.365, 0], arch, 0.045);
  for (side = [-1, 1]) {
    hole([middle + side * 0.052, 0.365, 0], 0.022, 0.034);
    hole([middle + side * 0.035, 0.365, 0.056], 0.015, 0.015);
  }
  hole([middle, 0.365, 0.068], 0.013, 0.022);
}

module cast_houses() {
  cast_house(-0.735, -0.576, 0.04);
  cast_house(-0.574, -0.420, 0.04);
  cast_house(-0.398, -0.234, 0.065);
  cast_house(-0.224, -0.060, 0.05);
  cast_house(0.190, 0.338, 0.04);
  cast_house(0.347, 0.500, 0.04);
  material(RUST) {
    translate([0.035, 0.70, 0]) rotate([90, 0, 0]) linear_extrude(0.335)
      polygon([[-0.082, -0.002], [0.082, -0.002], [0.082, 0.06], [0.062, 0.084], [0.034, 0.099], [0, 0.104], [-0.034, 0.099], [-0.062, 0.084], [-0.082, 0.06]]);
    box([0.02, 0.38, 0.09], [0.05, 0.69, 0.114]);
  }
  hole([0.035, 0.365, 0], 0.05, 0.045);
  for (x = [-0.02, 0.09]) hole([x, 0.365, 0], 0.02, 0.034);
  for (x = [0.005, 0.065]) hole([x, 0.365, 0.062], 0.015, 0.015);
}

// The engine house with its round roof, the boilers beside it and the pipes that took the blast to the furnaces
module engines() {
  material(RUST) {
    translate([-0.474, 0.04, 0]) rotate([90, 0, 0]) linear_extrude(0.35)
      polygon([[-0.086, -0.002], [0.086, -0.002], [0.086, 0.102], [0.074, 0.123], [0.054, 0.139], [0.028, 0.149], [0, 0.153], [-0.028, 0.149], [-0.054, 0.139], [-0.074, 0.123], [-0.086, 0.102]]);
    for (i = [0 : 4]) translate([-0.355 + i * 0.053, 0.03, 0.03]) rotate([90, 0, 0]) cylinder(r = 0.025, h = 0.23, $fn = 12);
    for (y = [-0.098, 0]) {
      box([-0.388, y - 0.004, 0.075], [-0.04, y + 0.004, 0.083]);
      for (i = [0 : 4]) post(-0.36 + i * 0.064, y, 0.078);
    }
    pipe([-0.352, 0.74, 0.12], [-0.468, 0.03, 0.125], 0.012);
    pipe([-0.215, 0.79, 0.12], [-0.27, -0.09, 0.105], 0.012);
    pipe([-0.02, 0.72, 0.12], [-0.095, -0.215, 0.1], 0.012);
    pipe([-0.12, -0.2, 0.1], [-0.03, -0.17, 0.1], 0.01);
    pipe([0.332, 0.72, 0.12], [0.326, 0.0, 0.055], 0.006);
    post(-0.41, 0.33, 0.12);
    post(-0.24, 0.30, 0.11);
    post(-0.265, -0.05, 0.11);
    post(-0.06, 0.30, 0.11);
  }
  home([-0.607, -0.318], [-0.555, -0.235], -0.002, 0.034, 0.052);
  for (x = [-0.525, -0.474, -0.423]) {
    hole([x, -0.31, 0.05], 0.022, 0.036, round = false);
    hole([x, -0.31, 0], 0.024, 0.018);
  }
  hole([-0.474, -0.31, 0.118], 0.014, 0.014);
  for (y = [-0.17, -0.07, 0]) hole([-0.56, y, 0.04], 0.034, 0.045, "left");
}

module yard_buildings() {
  home([-0.045, -0.177], [0.06, 0.092], -0.002, 0.145, 0.19, "y", hip = 0.05);
  for (z = [0.02, 0.062, 0.104]) {
    for (y = [-0.13, -0.07, -0.01, 0.05]) hole([-0.045, y, z], 0.018, 0.026, "left", false);
    for (x = [-0.018, 0.033]) hole([x, -0.177, z], 0.018, 0.026, round = false);
  }
  for (i = [0 : 2]) home([0.125 + i * 0.09, -0.05], [0.213 + i * 0.09, 0.125], -0.002, 0.042, 0.072, "y");
  translate([-0.907, 0.272]) rotate(10) {
    home([0, 0], [0.085, 0.065], -0.002, 0.058, 0.084);
    hole([0.025, 0, 0.03], 0.012, 0.016);
    hole([0.062, 0, 0], 0.014, 0.03);
  }
  // The great chimney
  material(RUST) translate([0.064, -0.369, 0.04]) {
    translate([-0.054, -0.054, 0]) cube([0.108, 0.108, 0.02]);
    translate([-0.048, -0.048, 0.01]) cube([0.096, 0.096, 0.085]);
    translate([0, 0, 0.09]) cylinder(r1 = 0.043, r2 = 0.038, h = 0.02, $fn = 16);
    translate([0, 0, 0.1]) cylinder(r1 = 0.037, r2 = 0.03, h = 0.5, $fn = 16);
    translate([0, 0, 0.55]) cylinder(r = 0.032, h = 0.008, $fn = 16);
    translate([0, 0, 0.592]) cylinder(r = 0.033, h = 0.013, $fn = 16);
  }
  material(HOLE) translate([0.064, -0.369, 0.644]) cylinder(r = 0.024, h = 0.002, $fn = 12);
}

module stack(x, y, top) material(RUST) box([x - 0.007, y - 0.007, top - 0.035], [x + 0.007, y + 0.007, top]);
module cottages() {
  // Round the chimney
  home([-0.21, -0.66], [-0.12, -0.285], 0, 0.073, 0.105, "y");
  home([-0.12, -0.50], [-0.075, -0.41], 0.03, 0.062, 0.08);
  home([-0.203, -0.755], [0.235, -0.585], 0.03, 0.108, 0.15);
  home([-0.203, -0.81], [-0.078, -0.715], 0.03, 0.105, 0.145);
  home([0.152, -0.79], [0.234, -0.66], 0.03, 0.112, 0.15, "y");
  home([0.188, -0.70], [0.28, -0.205], 0.03, 0.095, 0.13, "y");
  for (y = [-0.62 : 0.062 : -0.30]) for (z = [0.025, 0.05]) hole([-0.21, y, z], 0.013, 0.015, "left");
  for (y = [-0.79, -0.74]) for (z = [0.055, 0.085]) hole([-0.203, y, z], 0.013, 0.018, "left", false);
  for (x = [-0.18, -0.14, -0.10]) for (z = [0.06, 0.084]) hole([x, -0.81, z], 0.013, 0.015, round = false);
  for (x = [-0.05 : 0.045 : 0.14]) for (z = [0.06, 0.085]) hole([x, -0.755, z], 0.013, 0.015, round = false);
  for (x = [0.175, 0.211]) for (z = [0.06, 0.09]) hole([x, -0.79, z], 0.013, 0.015, round = false);
  stack(-0.165, -0.30, 0.118);
  stack(-0.165, -0.52, 0.118);
  for (x = [-0.14, 0.06, 0.15]) stack(x, -0.67, 0.164);
  stack(-0.09, -0.762, 0.16);
  for (y = [-0.23, -0.42]) stack(0.234, y, 0.144);
  // On the right
  home([0.28, -0.285], [0.42, -0.20], 0.02, 0.082, 0.108);
  home([0.42, -0.285], [0.575, -0.19], 0.02, 0.105, 0.133);
  stack(0.425, -0.235, 0.148);
  stack(0.562, -0.235, 0.148);
  home([0.582, -0.27], [0.668, -0.14], 0.08, 0.132, 0.17, "y");
  for (y = [-0.262, -0.15]) stack(0.625, y, 0.187);
  home([0.53, -0.462], [0.668, -0.385], 0.08, 0.127, 0.148);
  stack(0.6, -0.42, 0.16);
  hole([0.6, -0.462, 9 * STEP], 0.013, 0.018);
  for (x = [0.555, 0.645]) hole([x, -0.462, 0.108], 0.012, 0.012, round = false);
}

// The water balance tower, and the bridge from it to the hill
module balance_tower() {
  material(RUST) {
    hull() {
      box([0.518, 0.205, -0.002], [0.59, 0.41, 0]);
      box([0.532, 0.215, 0.219], [0.59, 0.40, 0.22]);
    }
    box([0.526, 0.209, 0.22], [0.88, 0.406, 0.228]);
    difference() {
      box([0.58, 0.225, 0], [0.875, 0.39, 0.222]);
      translate([0.67, 0.5, 8 * STEP]) rotate([90, 0, 0]) linear_extrude(0.4)
        polygon([[-0.04, 0], [0.04, 0], [0.04, 0.065], [0.032, 0.085], [0.014, 0.1], [-0.014, 0.1], [-0.032, 0.085], [-0.04, 0.065]]);
    }
  }
  hole([0.5215, 0.308, 0.02], 0.042, 0.07, "left");
  hole([0.5285, 0.308, 0.12], 0.042, 0.08, "left");
}

module track(from, to) {
  way = to - from;
  long = norm(way);
  material(HOLE) translate([from[0], from[1], 0]) rotate(atan2(way[1], way[0])) {
    for (y = [-0.012, 0.009]) box([0, y, -0.001], [long, y + 0.003, 0.004]);
    for (x = [0.02 : 0.07 : long - 0.01]) box([x, -0.017, -0.001], [x + 0.008, 0.017, 0.002]);
  }
}

module tracks() {
  track([-1.235, 0.10], [-0.42, 0.118]);
  track([-1.25, -0.03], [-0.56, 0.028]);
  track([-0.69, 0.14], [-0.66, 0.36]);
}

drum();
translate([0, 0, PLATE]) {
  ground();
  furnaces();
  cast_houses();
  engines();
  yard_buildings();
  cottages();
  balance_tower();
  tracks();
  // The strip with the names of the parts
  material(RUST) translate([0, 0, -0.001]) linear_extrude(0.005)
    polygon([for (a = [202 : 6 : 238]) 1.235 * [cos(a), sin(a)], for (a = [238 : -6 : 202]) 1.17 * [cos(a), sin(a)]]);
}

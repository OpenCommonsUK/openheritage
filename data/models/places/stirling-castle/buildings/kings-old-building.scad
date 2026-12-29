use <openheritage-1.scad>
// x runs along the main range, away from the tower, and y towards the courtyard. Heights are above 100 m. The rock falls
// away behind the building, so that side goes deeper.

// A gabled roof between two walls. `profile` is drawn across the range, as [across, height].
module along_x(from, to) translate([from, 0, 0]) rotate([90, 0, 90]) linear_extrude(to - from) children();
module along_y(from, to) translate([0, to, 0]) rotate([90, 0, 0]) linear_extrude(to - from) children();
module gable(low, high, eaves, ridge, thick = 0.12) {
  middle = (low + high) / 2;
  polygon([[low, eaves], [middle, ridge], [high, eaves], [high, eaves + thick], [middle, ridge + thick], [low, eaves + thick]]);
}
module end(low, high, eaves, ridge, up = 0.35) {
  middle = (low + high) / 2;
  polygon([[low, eaves - 0.1], [low, eaves + up], [middle - 0.3, ridge + up], [middle + 0.3, ridge + up], [high, eaves + up],
    [high, eaves - 0.1]]);
}
// A gabled block: its walls, its slates and a raised end where `ends` says so.
module range_x(x, y, eaves, ridge, base, ends = [true, true]) {
  material("whinstone") {
    along_x(x[0], x[1]) polygon([[y[0], base], [y[1], base], [y[1], eaves], [(y[0] + y[1]) / 2, ridge], [y[0], eaves]]);
    if (ends[0]) along_x(x[0], x[0] + 0.6) end(y[0], y[1], eaves, ridge);
    if (ends[1]) along_x(x[1] - 0.6, x[1]) end(y[0], y[1], eaves, ridge);
  }
  material("dark-slate") along_x(x[0] + (ends[0] ? 0.55 : 0), x[1] - (ends[1] ? 0.55 : 0)) gable(y[0], y[1], eaves, ridge);
}
module range_y(x, y, eaves, ridge, base, ends = [true, true]) {
  material("whinstone") {
    along_y(y[0], y[1]) polygon([[x[0], base], [x[1], base], [x[1], eaves], [(x[0] + x[1]) / 2, ridge], [x[0], eaves]]);
    if (ends[0]) along_y(y[0], y[0] + 0.5) end(x[0], x[1], eaves, ridge);
    if (ends[1]) along_y(y[1] - 0.5, y[1]) end(x[0], x[1], eaves, ridge);
  }
  material("dark-slate") along_y(y[0] + (ends[0] ? 0.45 : 0), y[1] - (ends[1] ? 0.45 : 0)) gable(x[0], x[1], eaves, ridge);
}
module stack(from, to, base, top) material("whinstone") {
  box([from[0], from[1], base], [to[0], to[1], top]);
  box([from[0] - 0.1, from[1] - 0.1, top - 0.5], [to[0] + 0.1, to[1] + 0.1, top - 0.25]);
}

// The main range.
range_x([-14.7, 12.8], [-8, 2.9], 14.3, 19.6, -4, [false, true]);
for (x = [-12, -6.6, -1.3, 3.5, 8.6]) range_y([x - 1.1, x + 1.1], [-8.1, -4.5], 16.3, 17.4, 13, [true, false]);
for (x = [-1.8, 5.8]) range_y([x - 1, x + 1], [-0.5, 3], 15.9, 17, 13, [false, true]);
stack([-4.1, -5], [-3, -0.6], 17, 21.6);
stack([5.9, -4.6], [7, -1.8], 18, 21.5);

// Windows over the cliff, from commons-61084386 and commons-47040477, and in the dormers. The courtyard side isn't in any open
// photograph, so its windows are a guess.
module pane(w, h) {
  material("sash-window") translate([0, -0.03, 0]) slab(0.06) arch("flat", w, h);
  material("dark-stone") {
    for (s = [-1, 1]) box([s * (w / 2 + 0.09) - 0.09, -0.06, -0.12], [s * (w / 2 + 0.09) + 0.09, 0.05, h + 0.14]);
    for (z = [-0.14, h]) box([-w / 2 - 0.18, -0.07, z], [w / 2 + 0.18, 0.05, z + 0.14]);
  }
}
// Each is its distance from the tower, sill, width and height, measured on commons-61084386
CLIFF = [[14.5, 11.2, 1.9, 2.1], [18.7, 11.2, 1.3, 2.1], [23.6, 11.2, 1.3, 2.1],
  [3.3, 9.3, 0.95, 1.9], [8, 9.3, 1.2, 1.9], [14.5, 8.5, 1.8, 2.2], [18.7, 8.5, 1.3, 2.2], [23.6, 8.5, 1.3, 2.2],
  [2.2, 6.2, 0.9, 1.6], [4.5, 6.2, 0.95, 1.7], [13, 5.9, 1.1, 1.9], [18.7, 5.9, 1.25, 2], [23.6, 5.9, 1.3, 2]];
module white_window(w, h) {
  pane(w, h);
  material("white-paint") {
    for (s = [-1, 1]) box([s * (w / 2 - 0.05) - 0.06, -0.05, 0], [s * (w / 2 - 0.05) + 0.06, 0, h]);
    for (z = [0, h / 2 - 0.05, h - 0.1]) box([-w / 2, -0.055, z], [w / 2, 0, z + 0.1]);
    if (w > 1.6) box([-0.06, -0.055, 0], [0.06, 0, h]);
  }
}
stand([-14.7, -8], [12.7, -8]) for (w = CLIFF) translate([w[0], 0, w[1]]) white_window(w[2], w[3]);
stand([12.7, -8], [22, -8]) for (w = [[4, 9.4, 1.4, 2], [1.6, 5.8, 0.8, 1.2], [7, 6, 0.8, 1.2]]) translate([w[0], 0, w[1]]) white_window(w[2], w[3]);
for (x = [-12, -6.6, -1.3, 3.5, 8.6]) stand([x, -8.1], [x + 1, -8.1]) translate([0, 0, 14.5]) white_window(1.05, 1.5);
stand([12.7, 2.9], [-4.2, 2.9]) for (x = [3.9, 6.9, 11.4, 14.5]) for (z = [2.4, 6.4, 10.4]) translate([x, 0, z]) pane(1.05, 2);
stand([22, 5.9], [15.8, 5.9]) for (x = [1.6, 4.6]) for (z = [2.4, 6.2]) translate([x, 0, z]) pane(1.05, 1.9);
stand([-13.9, 12], [-20.7, 12]) for (x = [2, 4.8]) for (z = [2.4, 6.4, 10.4]) translate([x, 0, z]) pane(1.05, 2);
for (x = [-1.8, 5.8]) stand([x, 3], [x - 1, 3]) translate([0, 0, 14.1]) pane(0.9, 1.5);

// The lower end of the range, whose roof comes down much further on the courtyard side.
material("whinstone") {
  along_x(12.7, 22) polygon([[-8, -4], [5.9, 2], [5.9, 10.2], [-2.5, 18.2], [-8, 13]]);
  along_x(21.5, 22.1) polygon([[-8, 12.9], [-8, 13.4], [-3.2, 18.8], [-1.8, 18.8], [5.9, 10.7], [5.9, 10.1]]);
}
material("dark-slate") along_x(12.7, 21.6) polygon([[-8, 13], [-2.5, 18.2], [5.9, 10.2], [5.9, 10.35], [-2.5, 18.35], [-8, 13.15]]);
range_y([10.6, 15.8], [-2, 6], 15.3, 17.3, 1, [false, true]);

// The stair, and the block between it and the tower.
range_y([-8.6, -4.2], [-1, 5.4], 15.9, 17.9, 1, [false, true]);
material("whinstone") box([-14.8, 0, 1], [-8.5, 5, 15.2]);
material("lead") box([-14.7, 0, 15.1], [-8.5, 4.9, 15.5]);

// The north wing.
range_y([-20.7, -13.9], [1, 12], 15.1, 18.3, 1, [false, true]);
stack([-17.9, 11.2], [-15.9, 12.1], 16, 20.6);
range_x([-14, -6.6], [5.6, 11.9], 7.6, 9.7, 1);

// The block at the north end, rebuilt after the fire of 1855. Its north front is from commons-148818468.
module parapet(from, to) {
  long = norm(to - from);
  n = round(long / 0.62);
  m = round(long / 2.2);
  stand(from, to) {
    for (i = [0 : n]) translate([i * long / n, 0, 0]) {
      box([-0.17, -0.2, 20.35], [0.17, 0.1, 20.6]);
      box([-0.17, -0.35, 20.6], [0.17, 0.1, 21]);
    }
    box([-0.35, -0.45, 20.95], [long + 0.35, 0.2, 21.2]);
    box([-0.35, -0.35, 21.15], [long + 0.35, 0.1, 21.85]);
    for (i = [0 : m - 1]) box([i * long / m - (i == 0 ? 0.35 : -0.12), -0.35, 21.8], [(i + 1) * long / m + (i == m - 1 ? 0.35 : -0.12), 0.1, 22.65]);
  }
}
NORTH_STONE = "dark-stone";
module sash(x, z, w, h) translate([x, 0, z]) {
  material("sash-window") translate([0, -0.02, 0]) slab(0.06) arch("flat", w, h);
  material(NORTH_STONE) {
    for (s = [-1, 1]) box([s * (w / 2 + 0.08) - 0.08, -0.07, -0.1], [s * (w / 2 + 0.08) + 0.08, 0.05, h + 0.12]);
    box([-w / 2 - 0.16, -0.1, h], [w / 2 + 0.16, 0.05, h + 0.14]);
    box([-w / 2 - 0.16, -0.12, -0.16], [w / 2 + 0.16, 0.05, 0]);
  }
}
NW = [-20.7, -8.2];
NE = [-20.7, 1.6];
SE = [-14.6, 1.6];
SW = [-14.6, -8.2];
material(NORTH_STONE) {
  box([NW[0], NW[1], -8], [SE[0], SE[1], 21.1]);
  parapet(NE, NW);
  parapet(NW, SW);
  parapet(SW, SE);
  parapet(SE, NE);
  // The top of the stair, at the corner towards the range
  box([-18.2, -8.35, 21], [-15.2, -6.4, 24]);
  box([-18.35, -8.5, 23.6], [-15.05, -6.25, 23.85]);
  for (x = [-18.35, -17.1, -15.9]) box([x, -8.5, 23.8], [x + 0.85, -6.25, 24.4]);
}
material("lead") box([-20.6, -8.1, 21], [-14.7, 1.5, 21.15]);
// Distances run from the corner at the end by the courtyard, 9.8 m from the cliff.
stand(NE, NW) {
  for (x = [3.5, 5.9, 8.2]) sash(x, 17.6, 0.85, 2.1);
  for (x = [3.5, 5.9]) sash(x, 13.7, 0.85, 2.4);
  for (x = [3.5, 5.9]) sash(x, 9.4, 0.95, 2.5);
  material("weathered-sandstone") {
    for (x = [3.5, 5.9]) for (s = [-1, 1]) box([x + s * 0.8 - 0.22, -0.2, 9], [x + s * 0.8 + 0.22, 0.05, 12.1]);
    box([2.3, -0.4, 12.1], [4.7, 0.05, 12.35]);
    box([4.8, -0.25, 12.1], [6.95, 0.05, 12.3]);
  }
  // An older piece of wall at the corner by the cliff, with its own small roof
  material("whinstone") box([7.4, -0.6, 0], [9.9, 0.1, 14]);
  material("dark-slate") translate([7.5, 0, 0]) rotate([90, 0, 90]) linear_extrude(2.3) polygon([[-0.7, 13.95], [0, 15.6], [0, 13.95]]);
}

// The range that goes on towards the palace. It bends, so it is in two pieces.
module run(from, to, half, eaves, ridge, base) {
  long = norm(to - from);
  translate([from[0], from[1], 0]) rotate(atan2(to[1] - from[1], to[0] - from[0]) - 90)
    range_y([-half, half], [0, long], eaves, ridge, base);
}
run([25.6, -12.5], [27, -4.5], 4.4, 8.4, 11.4, -3);
run([26.8, -6], [31.3, 2.6], 4.2, 8.8, 12.4, -2);
stack([26.6, -4], [29.2, -3], 11, 14.1);
stack([31.4, 0.4], [32.5, 2.3], 10, 14.3);
// Windows of the small houses towards the cliff, seen from far below
module along(from, to) translate([from[0], from[1], 0]) rotate(atan2(to[1] - from[1], to[0] - from[0]) - 90) children();
along([25.6, -12.5], [27, -4.5]) stand([-4.4, 8], [-4.4, 0]) for (w = [[2, 5.4], [5.6, 5.4], [3.8, 1.8]]) translate([w[0], 0, w[1]]) white_window(0.9, 1.5);
along([25.6, -12.5], [27, -4.5]) stand([-4.4, 0], [4.4, 0]) for (w = [[2.6, 5.2], [6, 5.2]]) translate([w[0], 0, w[1]]) white_window(0.9, 1.5);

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
  material("stone") {
    along_x(x[0], x[1]) polygon([[y[0], base], [y[1], base], [y[1], eaves], [(y[0] + y[1]) / 2, ridge], [y[0], eaves]]);
    if (ends[0]) along_x(x[0], x[0] + 0.6) end(y[0], y[1], eaves, ridge);
    if (ends[1]) along_x(x[1] - 0.6, x[1]) end(y[0], y[1], eaves, ridge);
  }
  material("slate") along_x(x[0] + (ends[0] ? 0.55 : 0), x[1] - (ends[1] ? 0.55 : 0)) gable(y[0], y[1], eaves, ridge);
}
module range_y(x, y, eaves, ridge, base, ends = [true, true]) {
  material("stone") {
    along_y(y[0], y[1]) polygon([[x[0], base], [x[1], base], [x[1], eaves], [(x[0] + x[1]) / 2, ridge], [x[0], eaves]]);
    if (ends[0]) along_y(y[0], y[0] + 0.5) end(x[0], x[1], eaves, ridge);
    if (ends[1]) along_y(y[1] - 0.5, y[1]) end(x[0], x[1], eaves, ridge);
  }
  material("slate") along_y(y[0] + (ends[0] ? 0.45 : 0), y[1] - (ends[1] ? 0.45 : 0)) gable(x[0], x[1], eaves, ridge);
}
module stack(from, to, base, top) material("stone") {
  box([from[0], from[1], base], [to[0], to[1], top]);
  box([from[0] - 0.1, from[1] - 0.1, top - 0.5], [to[0] + 0.1, to[1] + 0.1, top - 0.25]);
}

// The main range.
range_x([-14.7, 12.8], [-8, 2.9], 14.3, 19.6, -4, [false, true]);
for (x = [-12, -6.6, -1.3, 3.5, 8.6]) range_y([x - 1.1, x + 1.1], [-8.1, -4.5], 16.3, 17.4, 13, [true, false]);
for (x = [-1.8, 5.8]) range_y([x - 1, x + 1], [-0.5, 3], 15.9, 17, 13, [false, true]);
stack([-4.1, -5], [-3, -0.6], 17, 21.6);
stack([5.9, -4.6], [7, -1.8], 18, 21.5);

// The lower end of the range, whose roof comes down much further on the courtyard side.
material("stone") {
  along_x(12.7, 22) polygon([[-8, -4], [5.9, 2], [5.9, 10.2], [-2.5, 18.2], [-8, 13]]);
  along_x(21.5, 22.1) polygon([[-8, 12.9], [-8, 13.4], [-3.2, 18.8], [-1.8, 18.8], [5.9, 10.7], [5.9, 10.1]]);
}
material("slate") along_x(12.7, 21.6) polygon([[-8, 13], [-2.5, 18.2], [5.9, 10.2], [5.9, 10.35], [-2.5, 18.35], [-8, 13.15]]);
range_y([10.6, 15.8], [-2, 6], 15.3, 17.3, 1, [false, true]);

// The stair, and the block between it and the tower.
range_y([-8.6, -4.2], [-1, 5.4], 15.9, 17.9, 1, [false, true]);
material("stone") box([-14.8, 0, 1], [-8.5, 5, 15.2]);
material("lead") box([-14.7, 0, 15.1], [-8.5, 4.9, 15.5]);

// The north wing.
range_y([-20.7, -13.9], [1, 12], 15.1, 18.3, 1, [false, true]);
stack([-17.9, 11.2], [-15.9, 12.1], 16, 20.6);
range_x([-14, -6.6], [5.6, 11.9], 7.6, 9.7, 1);

// The tower at the north end, rebuilt after the fire of 1855.
material("stone") {
  box([-20.9, -8.4, -8], [-14.5, 1.8, 21]);
  box([-21.05, -8.55, 20.4], [-14.35, 1.95, 21.1]);
  difference() {
    box([-21.05, -8.55, 21], [-14.35, 1.95, 22.6]);
    box([-20.6, -8.1, 20.9], [-14.8, 1.5, 23]);
    for (y = [-7.4 : 1.7 : 1]) box([-22, y, 21.8], [-14, y + 0.7, 23]);
    for (x = [-19.9 : 1.6 : -15]) box([x, -9, 21.8], [x + 0.7, 3, 23]);
  }
}

// The range that goes on towards the palace. It bends, so it is in two pieces.
module run(from, to, half, eaves, ridge, base) {
  long = norm(to - from);
  translate([from[0], from[1], 0]) rotate(atan2(to[1] - from[1], to[0] - from[0]) - 90)
    range_y([-half, half], [0, long], eaves, ridge, base);
}
run([25.6, -12.5], [27, -4.5], 4.4, 8.4, 11.4, -3);
run([26.8, -6], [31.3, 2.6], 4.2, 8.8, 12.4, -2);

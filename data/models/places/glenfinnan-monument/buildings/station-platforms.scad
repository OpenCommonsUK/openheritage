// The platforms of Glenfinnan station, with the tracks between them and the waiting room on the far side. Zero and the turn are those of
// the station building: x goes from the road to the tracks, and y along the platform, away from Fort William. Zero is the top of
// the platform.

use <openheritage-1.scad>

RAILS = -0.78;

module trim() material("station-green") children();
// A window of small panes on a flat face looking to minus y: `across` and `up` panes
module panes(wide, high, across, up) {
  material("shadow") box([-wide / 2, 0.05, 0], [wide / 2, 0.07, high]);
  material("white-paint") {
    for (i = [0 : across]) let (x = -wide / 2 + i * wide / across, half = i % across == 0 ? 0.04 : 0.014) box([x - half, 0, 0], [x + half, 0.06, high]);
    for (i = [0 : up]) let (z = i * high / up, half = i % up == 0 ? 0.04 : 0.014) box([-wide / 2, 0.001, z - half], [wide / 2, 0.06, z + half]);
  }
}

// Letters of strokes, each from one point to another on a grid 2 wide and 4 high
LETTERS = [
  ["G", [[2, 4, 0, 4], [0, 4, 0, 0], [0, 0, 2, 0], [2, 0, 2, 2], [2, 2, 1, 2]]], ["L", [[0, 4, 0, 0], [0, 0, 2, 0]]],
  ["E", [[0, 4, 0, 0], [0, 4, 2, 4], [0, 2, 1.6, 2], [0, 0, 2, 0]]], ["F", [[0, 4, 0, 0], [0, 4, 2, 4], [0, 2, 1.6, 2]]],
  ["N", [[0, 0, 0, 4], [0, 4, 2, 0], [2, 0, 2, 4]]], ["I", [[1, 0, 1, 4]]], ["A", [[0, 0, 1, 4], [1, 4, 2, 0], [0.4, 1.4, 1.6, 1.4]]]
];
module write(name, size) for (i = [0 : len(name) - 1], l = LETTERS) if (l[0] == name[i]) for (s = l[1])
  translate([i * size * 2.15, 0, 0]) hull() for (e = [[s[0], s[1]], [s[2], s[3]]]) translate([e[0] * size * 0.7, 0, e[1] * size * 0.65]) box([-0.013, -0.012, -0.013], [0.013, 0, 0.013]);

// The platforms, as they are on OpenStreetMap, with each edge moved to 1.35 m from the middle of its track
ONE = [[8.3, 52.6], [9.9, 52.4], [8.9, 37.6], [8.2, 24], [8, 11.5], [8.2, 1], [8.8, -8.4], [9.8, -23.5], [8.4, -23.5], [8.4, -28], [6.8, -28.2], [6.4, -23],
  [6, -17.8], [5.9, -7.6], [4.9, -7.7], [4.8, -3.3], [4.4, 0], [0.6, 0.4], [0.6, 17], [2.4, 18.6], [3.8, 25.3], [7, 52.9]];
TWO = [[16.5, 51.8], [18.9, 51.7], [18.4, 43.7], [18, 26.7], [20.8, 26.7], [20.7, 19], [17.5, 19], [17.8, -15], [18.3, -22], [15.6, -22.6], [14.6, -6.4], [14.3, 4],
  [14.2, 16.6], [14.5, 33.9], [15.3, 44]];
module edge(line, side) for (i = [0 : len(line) - 2]) let (a = line[i], b = line[i + 1], way = atan2(b[1] - a[1], b[0] - a[0])) translate([a[0], a[1], 0]) rotate(way) {
  material("concrete") box([-0.05, side > 0 ? 0 : -0.6, -0.14], [norm(b - a) + 0.05, side > 0 ? 0.6 : 0, 0.03]);
  material("weathered-stone") box([0, side > 0 ? 0.6 : -1, -0.05], [norm(b - a), side > 0 ? 1 : -0.6, 0.032]);
}
// The end of a platform, which slopes down to the crossing: its two edges, from and to
module ramp(a, b, c, d) {
  module slope(low, high) hull() { translate([0, 0, low]) linear_extrude(high - low) polygon([a, b, b + [0, -0.01], a + [0, -0.01]]); translate([0, 0, low + RAILS]) linear_extrude(high - low) polygon([c, d, d + [0, -0.01], c + [0, -0.01]]); }
  material("weathered-concrete") slope(-1.6, -0.03);
  material("tarmac") slope(-0.05, 0.01);
}
LEVEL_ONE = [for (p = ONE) if (p[1] > -24) p];
part("platforms") {
  material("weathered-concrete") for (plan = [LEVEL_ONE, TWO]) translate([0, 0, -1.6]) linear_extrude(1.55) polygon(plan);
  material("tarmac") for (plan = [LEVEL_ONE, TWO]) translate([0, 0, -0.06]) linear_extrude(0.07) polygon(plan);
  ramp([6.4, -23], [9.8, -23.5], [6.8, -29.5], [9.2, -29.5]);
  ramp([15.6, -22.6], [18.3, -22], [16.6, -29.6], [18.6, -29.6]);
  material("concrete") hull() { box([15.5, -22.7, -0.14], [16.1, -22.6, 0.03]); box([16.5, -29.6, RAILS - 0.14], [17.1, -29.5, RAILS + 0.03]); }
  edge([for (i = [1 : 7]) ONE[i]], -1);
  edge([for (i = [9 : 14]) TWO[i]], -1);
  edge([TWO[14], TWO[0]], -1);
  // a white fence beyond the building, and lamps
  material("white-paint") for (line = [[[2.6, 18.6], [3.8, 25.3]], [[3.8, 25.3], [7, 52.9]]]) let (a = line[0], b = line[1], long = norm(b - a)) translate([a[0], a[1], 0]) rotate(atan2(b[1] - a[1], b[0] - a[0])) {
    for (z = [0.35, 0.85]) box([0, 0.02, z], [long, 0.06, z + 0.08]);
    for (x = [0.1 : 0.2 : long]) box([x, 0, 0.05], [x + 0.08, 0.02, 1.1]);
  }
  for (at = [[7.6, 36], [7.4, 24], [17.4, 43.7], [16.8, 29], [17, 8], [17.2, -10], [7.4, -14]]) translate([at[0], at[1], 0]) {
    material("iron") cylinder(r = 0.05, h = 4.6, $fn = 8);
    material("iron") box([-0.55, -0.1, 4.55], [0.1, 0.1, 4.68]);
  }
  // the station's name, on a board on each platform
  for (at = [[17.6, 12, 90], [6.6, 30, -90]]) translate([at[0], at[1], 0]) rotate(-at[2]) {
    material("iron") for (x = [-0.7, 0.7]) translate([x, 0.05, 0]) cylinder(r = 0.04, h = 2.4, $fn = 8);
    material("white-paint") box([-0.95, -0.03, 1.7], [0.95, 0.03, 2.35]);
    material("blue-paint") box([-0.95, -0.035, 1.7], [0.95, 0.035, 1.78]);
    material("shadow") for (side = [0, 180]) rotate(side) translate([-0.74, -0.03, 1.94]) write("GLENFINNAN", 0.07);
  }
  for (at = [[16.1, 23.2], [17.1, 37], [5.2, 21.5]]) translate([at[0], at[1], 0]) material("dark-timber") {
    box([-0.05, -0.9, 0.4], [0.4, 0.9, 0.46]);
    box([0.36, -0.9, 0.5], [0.42, 0.9, 0.9]);
    for (y = [-0.8, 0.74]) box([0, y, 0], [0.4, y + 0.06, 0.42]);
  }
}

// The waiting room on the far platform: boards and small panes under a roof of one slope that rises to the tracks
part("waiting-room") {
  material("white-paint") hull() {
    box([17.4, 19.1, -0.4], [17.5, 26.7, 2.75]);
    box([20.6, 19.1, -0.4], [20.7, 26.7, 2.15]);
  }
  trim() hull() {
    box([16.9, 18.8, 2.78], [16.95, 27, 2.92]);
    box([20.95, 18.8, 2.1], [21, 27, 2.24]);
  }
  trim() box([17.36, 19.05, -0.2], [17.42, 26.75, 0.15]);
  trim() for (y = [19.07, 26.68]) box([17.36, y, 0], [17.44, y + 0.09, 2.78]);
  trim() for (x = [17.36, 20.62]) box([x, 19.06, 0], [x + 0.1, 19.1, x > 18 ? 2.16 : 2.76]);
  trim() box([17.35, 19.05, 0.92], [17.41, 25.4, 1.04]);
  // the lap of each board
  material("weathered-concrete") for (i = [1 : 11]) { box([17.388, 19.1, i * 0.22 - 0.012], [17.41, 26.7, i * 0.22]); if (i < 10) box([17.45, 19.09, i * 0.22 - 0.012], [20.65, 19.11, i * 0.22]); }
  stand([17.38, 26.5], [17.38, 19.3]) {
    translate([4.4, -0.03, 1.05]) panes(4.4, 1.15, 14, 3);
    trim() box([0.5, -0.04, 0], [1.5, 0, 2.1]);
  }
}

// Boards across the rails for people on foot
part("crossing") material("tarmac") for (y = [-30.2], x = [[10.7, 12.1], [12.35, 13.9], [14.1, 16.4]]) box([x[0], y, RAILS - 0.12], [x[1], y + 1.6, RAILS + 0.02]);

// Two tracks. x at each y, as mapped
A = [[12.2, -36.3], [11.4, -30], [9.9, -8.4], [9.35, 5], [9.3, 11.5], [9.6, 23.1], [11, 46.7], [12.3, 59.5]];
B = [[15.5, -36.3], [14.6, -29.4], [14, -21.7], [13.1, -2], [12.8, 16.6], [13.2, 33.9], [14.4, 52.4], [15.5, 59.2]];
// Ballast from one platform to the other, and a little beyond their ends
part("ballast") material("ballast") translate([0, 0, RAILS - 1]) linear_extrude(0.9) polygon([
  [9.3, -36.3], [8.9, -29.5], [9.7, -23.4], [8.7, -8.4], [8.1, 1], [7.9, 11.5], [8.1, 24], [8.8, 37.6], [9.8, 52.4], [10.6, 59.5],
  [17.4, 59.2], [16.6, 51.8], [15.4, 44], [14.6, 33.9], [14.3, 16.6], [14.4, 4], [14.7, -6.4], [15.7, -22.6], [17, -29.4], [17.6, -36.3]]);
part("tracks") for (line = [A, B], i = [0 : len(line) - 2]) let (a = line[i], b = line[i + 1], long = norm(b - a))
  translate([a[0], a[1], RAILS]) rotate(atan2(b[1] - a[1], b[0] - a[0])) {
    material("ballast") box([-0.1, -1.75, -0.7], [long + 0.1, 1.75, -0.12]);
    material("dark-timber") for (x = [0.35 : 0.72 : long]) box([x - 0.13, -1.25, -0.2], [x + 0.13, 1.25, -0.085]);
    material("rail") for (side = [-1, 1]) box([-0.02, side * 0.7525 - 0.035, -0.15], [long + 0.02, side * 0.7525 + 0.035, 0]);
  }

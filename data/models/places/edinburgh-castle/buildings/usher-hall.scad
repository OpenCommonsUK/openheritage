// Usher Hall. Lengths are in metres, and zero is 67 m above sea level at the point in the building file.
// Sizes are read off the laser survey unless a comment says otherwise.

use <openheritage-1.scad>

WALL = "dark-stone";
PALE = "fine-ashlar";     // the columns, arches and ledges are drawn a little paler than the walls, so that they show in the shade
// Zero for x and y is the middle of the round hall. The outline of the building is from the map.
OUTLINE = [[-22.5, -16.6], [-25.7, -10.4], [-26.6, -6.2], [-28, -0.1], [-26.2, 1.8], [-26.7, 4.6], [-24.7, 6.5], [-26.5, 8.7], [-23.1, 13.9], [-19.8, 19], [-16.5, 18.7], [-15.3, 21.1], [-12.7, 21.6], [-12.4, 24.4], [-6.2, 25.6], [-0.1, 26.8], [1.5, 24.3], [4.7, 25.6], [24, 9], [24, 6.6], [40.6, -7.2], [34.9, -14], [29.4, -9.6], [29.6, -18], [28.6, -21.8], [18.8, -25.2], [15.6, -31.2], [7.5, -27.8], [1.9, -25.6], [-2.7, -25.7], [-8.3, -24.3], [-16, -20.1]];
TOP = 13.6;
HALL = [-1.4, 0.4];           // the middle of the dome
FACES = [[[-28, -0.1], [-25.7, -10.4]], [[-19.8, 19], [-26.5, 8.7]], [[-0.1, 26.8], [-12.4, 24.4]]];
function out(k) = OUTLINE[k] * (1 + 0.45 / norm(OUTLINE[k]));

module column(x, y, low, high, r) translate([x, y, 0]) {
  translate([0, 0, low]) cylinder(r1 = r, r2 = r * 0.85, h = high - low, $fn = 12);
  box([-r * 1.25, -r * 1.25, high - r * 0.6], [r * 1.25, r * 1.25, high]);
  box([-r * 1.3, -r * 1.3, low - 1.8], [r * 1.3, r * 1.3, low]);
}
// The letters of the name, as strokes across a square.
NAME = "THE USHER HALL";
LETTERS = [["T", [[0, 1, 1, 1], [0.5, 0, 0.5, 1]]], ["H", [[0, 0, 0, 1], [1, 0, 1, 1], [0, 0.5, 1, 0.5]]], ["E", [[0, 0, 0, 1], [0, 0, 1, 0], [0, 0.5, 0.8, 0.5], [0, 1, 1, 1]]], ["U", [[0, 0.2, 0, 1], [1, 0.2, 1, 1], [0, 0.2, 0.3, 0], [0.3, 0, 0.7, 0], [0.7, 0, 1, 0.2]]], ["S", [[1, 0.9, 0.7, 1], [0.7, 1, 0, 0.9], [0, 0.9, 0, 0.6], [0, 0.6, 1, 0.4], [1, 0.4, 1, 0.1], [1, 0.1, 0, 0]]], ["R", [[0, 0, 0, 1], [0, 1, 0.9, 1], [0.9, 1, 0.9, 0.5], [0.9, 0.5, 0, 0.5], [0.4, 0.5, 1, 0]]], ["A", [[0, 0, 0.5, 1], [0.5, 1, 1, 0], [0.2, 0.4, 0.8, 0.4]]], ["L", [[0, 0, 0, 1], [0, 0, 1, 0]]]];
// A hood that rises over the arch in a shallow curve, from -half to half.
module hood(half, z, rise, high, out) rotate([90, 0, 0]) linear_extrude(out) polygon(concat([for (t = [-1 : 0.125 : 1]) [t * half, z + rise * (1 - t * t)]], [for (t = [1 : -0.125 : -1]) [t * half, z + high + rise * (1 - t * t)]]));
// One of the three entrances: a wide round-headed arch between pairs of columns, drawn from commons-27383833.
module entrance(from, to, named) stand(from, to) translate([norm(to - from) / 2, 0, 0]) {
  // Behind each pair of columns the wall is in shade.
  material("dark-sandstone") for (s = [-1, 1]) box([s * 4.4 - 0.98, -0.06, 1.95], [s * 4.4 + 0.98, 0.1, 7.75]);
  material(PALE) {
    for (s = [-1, 1]) for (x = [3.95, 4.85]) column(s * x, -0.75, 1.9, 7.8, 0.36);
    for (s = [-1, 1]) { box([s * 4.4 - 1.1, -1.3, 7.8], [s * 4.4 + 1.1, 0.2, 8.9]); box([s * 4.4 - 1, -0.7, 8.8], [s * 4.4 + 1, 0.2, 13.9]); box([s * 4.4 - 1.15, -0.95, 13], [s * 4.4 + 1.15, 0.2, 13.35]); }
    hood(3.4, 8, 1.3, 0.5, 1);
    hood(3.4, 7.75, 1.3, 0.3, 0.7);
    // The stones round the arch, each cut apart from the next.
    for (i = [0 : 14]) let (a = -84 + i * 12) translate([0, 0, 4.7]) rotate([0, a, 0]) hull() { box([-0.2, -0.22, 2.5], [0.2, 0.1, 2.52]); box([-0.3, -0.22, 3.5], [0.3, 0.1, 3.52]); }
    // A scroll and leaves over the top of the arch.
    translate([0, -0.5, 9.6]) { scale([1.3, 0.4, 0.6]) sphere(r = 0.6, $fn = 10); for (t = [-1, 1]) translate([t * 0.8, 0, -0.25]) scale([0.9, 0.4, 0.45]) sphere(r = 0.6, $fn = 8); }
    // The name over the way in, in a frame.
    difference() { box([-3.3, -0.3, 10.5], [3.3, 0.1, 12.5]); box([-3, -1, 10.8], [3, -0.15, 12.2]); }
    box([-3.6, -0.45, 13], [3.6, 0.3, 13.35]);
  }
  material(PALE) {
    hull() { translate([0, -0.35, 7.5]) cube([0.7, 0.8, 0.2], center = true); translate([0, -0.6, 9.2]) cube([1.5, 0.8, 0.2], center = true); }
    // A coat of arms on each side of the name.
    for (s = [-1, 1]) translate([s * 4.4, -0.75, 11.3]) { scale([1, 0.35, 1.25]) sphere(r = 0.62, $fn = 10); for (t = [-1, 1]) translate([t * 0.55, 0, -0.1]) scale([0.5, 0.4, 1.5]) sphere(r = 0.5, $fn = 8); translate([0, 0, 0.95]) scale([1.2, 0.5, 0.6]) sphere(r = 0.45, $fn = 8); }
  }
  if (named) translate([0, 0.02, 0]) material("bright-gold-paint") for (k = [0 : len(NAME) - 1]) translate([(k - (len(NAME) - 1) / 2) * 0.42, -0.16, 11.25]) for (l = LETTERS) if (l[0] == NAME[k]) for (c = l[1]) bar([c[0] * 0.28, 0, c[1] * 0.5], [c[2] * 0.28, 0, c[3] * 0.5], 0.06);
  // White bars in the half-round window, with an oval in the middle light.
  material("white-paint") { for (x = [-2.1 : 0.3 : 2.1]) if (abs(x) > 0.95) box([x - 0.03, 0.2, 4.75], [x + 0.03, 0.26, 4.7 + sqrt(max(0.01, 5.3 - x * x))]); for (x = [-0.6 : 0.3 : 0.6]) box([x - 0.03, 0.2, 4.75], [x + 0.03, 0.26, 6.9]); translate([0, 0.2, 5.9]) rotate([90, 0, 0]) difference() { scale([0.6, 1]) cylinder(r = 0.7, h = 0.08, $fn = 20); scale([0.6, 1]) translate([0, 0, -1]) cylinder(r = 0.58, h = 3, $fn = 20); } }
  material(PALE) for (s = [-1, 1]) box([s * 0.8 - 0.13, -0.05, 4.7], [s * 0.8 + 0.13, 0.4, 6.95]);
  // The glass canopy, on chains, over three pairs of doors.
  material("black-iron") { box([-3.1, -2.1, 3.75], [3.1, 0, 3.95]); box([-3.15, -2.15, 3.55], [3.15, -2.05, 4.1]); for (s = [-1, 1]) { bar([s * 1.6, -2, 4], [s * 0.9, 0, 5.6], 0.07); box([s * 2.95 - 0.05, -2, 0], [s * 2.95 + 0.05, -1.9, 3.8]); } }
}
// Bands of stone all round the lower walls, with grooves between.
module bands() difference() { translate([4.6, -30, -1]) mirror([1, 0, 0]) intersection() { translate([4.6, 30, 1]) mirror([1, 0, 0]) for (i = [0 : 13]) translate([0, 0, 1 + i * 0.5]) linear_extrude(0.4) polygon(OUTLINE * 1.004); translate([0, 0, 0]) cube([40, 80, 40]); } linear_extrude(12) polygon(OUTLINE * 0.97); for (f = FACES) stand(f[0], f[1]) translate([norm(f[1] - f[0]) / 2 - 3.2, -2, -1]) cube([6.4, 6, 9]); }
part("hall") {
  openings() {
    material(WALL) translate([0, 0, -3]) linear_extrude(TOP + 3) polygon(OUTLINE);
    for (f = FACES) stand(f[0], f[1]) translate([norm(f[1] - f[0]) / 2, 0, 0]) {
      for (x = [-1.85, 0, 1.85]) translate([x, 0, 0]) opening("flat", 1.6, 3.5, 0.9, fill = "dark-timber", sides = WALL);
      translate([0, 0, 4.7]) opening("round", 4.7, 2.38, 0.35, fill = "sash-window", sides = WALL);
    }
    // Grindlay Street, and the plainer walls round the back.
    for (f = [[[1.9, -25.6], [15.6, -31.2], 5], [[24, 9], [4.7, 25.6], 8], [[40.6, -7.2], [24, 6.6], 6]]) stand(f[0], f[1]) let (long = norm(f[1] - f[0])) for (i = [0 : f[2] - 1], z = [1.2, 5.6, 9.4]) translate([(i + 0.5) * long / f[2], 0, z]) opening("flat", 1.2, z == 1.2 ? 2.6 : 2.3, 0.3, fill = "sash-window", ring = WALL, ring_width = 0.2);
  }
  material(WALL) {
    bands();
  }
  material(PALE) {
    for (z = [8.2, TOP - 0.7]) difference() { translate([0, 0, z]) linear_extrude(0.5) polygon([for (k = [0 : len(OUTLINE) - 1]) out(k)]); translate([0, 0, z - 1]) linear_extrude(3) polygon(OUTLINE * 0.985); }
    difference() { translate([0, 0, TOP - 0.02]) linear_extrude(0.9) polygon(OUTLINE * 0.995); translate([0, 0, TOP + 0.05]) linear_extrude(3) polygon(OUTLINE * 0.965); }
  }
  for (i = [0 : 2]) entrance(FACES[i][0], FACES[i][1], true);
}
// A drum of stone with a row of little blocks under its edge, a pale skirt, a broad band of green copper and a wide cap of lead.
part("dome") translate([HALL[0], HALL[1], 0]) {
  material(WALL) { translate([0, 0, TOP - 0.1]) cylinder(r = 18.9, h = 4.6, $fn = 48); translate([0, 0, 17.7]) cylinder(r = 19.6, h = 0.55, $fn = 48); for (a = [0 : 5 : 355]) rotate(a) box([18.8, -0.3, 17], [19.45, 0.3, 17.75]); }
  material("weathered-stone") translate([0, 0, 18.2]) turned([[19.2, 0], [18.9, 0.4], [16.7, 2.9], [15.4, 4], [15.2, 4]], 48);
  material("lead") {
    translate([0, 0, 24.9]) turned([[8.6, 0], [8.4, 0.5], [7.6, 0.6], [7.4, 1.4], [7.9, 1.6], [7.9, 1.9], [7.2, 2.2], [7.2, 2.6], [7.7, 2.7], [7.7, 3], [6.4, 3.1], [6.2, 1.5], [3.2, 2], [3, 2.3], [0.1, 2.6]], 36);
  }
  material("verdigris") {
    translate([0, 0, 18.2]) turned([[15.6, 3.8], [14, 5.1], [10, 7], [8.2, 7.6]], 48);
    for (a = [0 : 15 : 345]) rotate(a) for (s = [[15.5, 4, 14, 5.1], [14, 5.1, 10, 7], [10, 7, 8.2, 7.6]]) bar([s[0], 0, 18.25 + s[1]], [s[2], 0, 18.25 + s[3]], 0.35);
  }
}
// The modern wing on Grindlay Street. Its curve and height are measured, and its glass is a guess until there is a photograph.
WING = [[1.4, -27.2], [0.6, -29.2], [6.3, -31.8], [8.6, -32.8], [3.7, -34.3], [-2, -34.8], [-7.4, -34.5], [-12.6, -33], [-17.5, -30.9], [-22, -27.8], [-26.1, -24.1], [-29, -19.7], [-22, -17.4]];
part("wing") {
  material("glass") translate([0, 0, -1]) linear_extrude(13.9) offset(delta = -0.9) polygon(concat(WING, [[-16, -20], [-8, -23.8]]));
  material("lead") translate([0, 0, 12.9]) linear_extrude(0.4) offset(delta = -0.6) polygon(concat(WING, [[-16, -20], [-8, -23.8]]));
  material("black-iron") for (i = [4 : 10]) let (a = WING[i] * 0.972, b = WING[i + 1] * 0.972, n = 3) { for (k = [0 : n - 1]) let (q = a + (b - a) * k / n) box([q[0] - 0.09, q[1] - 0.09, -1], [q[0] + 0.09, q[1] + 0.09, 13]); for (z = [4.2, 8.4]) bar([a[0], a[1], z], [b[0], b[1], z], 0.25); }
}
part("stage") {
  material(WALL) translate([20.5, -8.5, 0]) rotate(51) box([-9, -4.6, TOP - 1], [8, 5, 16.6]);
  // A band of rooms that follows the round of the hall on the side of the stage.
  material(WALL) translate([HALL[0], HALL[1], TOP - 1]) linear_extrude(5.8) intersection() { circle(r = 24, $fn = 48); polygon([[12, -14], [24, -14], [24, 10], [16, 10]]); }
  // The rooms on the south-east side, which step up to the stage, and the rooms behind it.
  material(WALL) { translate([0, 0, TOP - 1]) linear_extrude(3.6) polygon([[4, -17.6], [14.5, -13.4], [18.6, -18], [17.6, -21.5], [10, -20.6]]); translate([0, 0, TOP - 1]) linear_extrude(2.9) polygon([[18, -18.6], [26.6, -8.2], [28.8, -11], [28.8, -19], [27.8, -21.4], [19, -24.6]]); translate([0, 0, TOP - 1]) linear_extrude(3.4) polygon([[22.6, 4], [22.6, -0.5], [30.6, -8.4], [32.6, -5.6]]); }
  material("lead") translate([20.5, -8.5, 0]) rotate(51) box([-8.6, -4.2, 16.5], [7.6, 4.6, 16.7]);
}

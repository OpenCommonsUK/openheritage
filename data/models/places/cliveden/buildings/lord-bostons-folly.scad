use <openheritage-1.scad>

// The towers of a sham castle, with a low round house built about the tallest. Places, sizes and heights are from the laser
// survey. The two front towers are from two photographs taken from the path by the church, to the south. The backs, and the
// tower with a round side at the north end, are plain because no photograph shows them.
WALL = "ragstone";
BRICK = "garden-brick";
ROUND = [0, -0.7];       // the tallest tower, 14 m
SQUARE = [-3.6, -14];    // nearest the church
SIX = [-10.9, -1.3];     // the one with six sides

module merlons(sides, r, up, high, wide, thick) for (k = [0 : sides - 1]) rotate(k * 360 / sides) {
  material(WALL) translate([0, 0, up]) box([r - thick, -wide / 2, -0.05], [r, wide / 2, high]);
  material(BRICK) translate([0, 0, up]) box([r - thick - 0.03, -wide / 2 - 0.02, high - 0.12], [r + 0.03, wide / 2 + 0.02, high]);
}
// The round tower, with tall blind arches and a little pointed roof just above its battlements.
translate(ROUND) {
  openings() {
    difference() {
      material(WALL) translate([0, 0, -0.5]) cylinder(r = 3.05, h = 13.9, $fn = 28);
      material(WALL) translate([0, 0, 12.9]) cylinder(r = 2.6, h = 2, $fn = 28);
    }
    for (k = [0 : 7]) rotate(k * 45 + 20) translate([0, -3, 9.2]) opening("pointed", 1.05, 2.7, depth = 0.25, fill = WALL, sides = BRICK, ring = BRICK, ring_width = 0.12, proud = 0.09);
    for (k = [0 : 5]) rotate(k * 60 + 20) translate([0, -2.95, 6.5]) opening("flat", 1.2, 1.5, depth = 0.2, fill = "glass", sides = "white-paint");
  }
  merlons(14, 3.05, 13.35, 0.6, 0.85, 0.42);
  material("slate") translate([0, 0, 13]) cylinder(r1 = 2.55, r2 = 0.05, h = 1.15, $fn = 20);
}
// The square tower: a doorway and a window in each face, one above the other, and tall merlons at its corners.
translate(SQUARE) rotate(-33) {
  openings() {
    difference() {
      material(WALL) box([-2.5, -2.5, -0.8], [2.5, 2.5, 9.6]);
      material(WALL) box([-2, -2, 8.2], [2, 2, 12]);
    }
    for (k = [0 : 3]) rotate(k * 90) translate([0, -2.5, 0]) {
      translate([0, 0, 0.3]) opening("pointed", 1.55, 2.9, depth = 0.5, fill = "shadow", sides = WALL, ring = BRICK, ring_width = 0.16);
      translate([0, 0, 5]) opening("pointed", 0.95, 2.1, depth = 0.4, fill = "shadow", sides = WALL, ring = BRICK, ring_width = 0.14);
    }
  }
  for (k = [0 : 3]) rotate(k * 90) {
    material(WALL) { box([-2.5, -2.5, 9.55], [-1.35, -2, 10.95]); box([1.35, -2.5, 9.55], [2.5, -2, 10.95]); box([-0.45, -2.5, 9.55], [0.45, -2, 10.1]); }
    material(BRICK) { box([-2.53, -2.53, 10.8], [-1.33, -1.97, 10.97]); box([1.33, -2.53, 10.8], [2.53, -1.97, 10.97]); box([-1.36, -2.52, 9.5], [1.36, -1.98, 9.62]); }
    material(WALL) box([-2.6, -2.6, 4.2], [2.6, -2.45, 4.4]);
  }
}
// The tower with six sides, whose top is broken.
translate(SIX) {
  openings() {
    difference() {
      material(WALL) translate([0, 0, -0.5]) cylinder(r = 3.7, h = 9.6, $fn = 6);
      material(WALL) translate([0, 0, 8.2]) cylinder(r = 3.1, h = 2, $fn = 6);
    }
    for (k = [0 : 5]) rotate(k * 60) translate([0, -3.7 * cos(30), 1.2]) opening("pointed", 0.9, 2.3, depth = 0.35, fill = "shadow", sides = BRICK, ring = BRICK, ring_width = 0.14);
  }
  for (k = [0 : 11]) let (a = k * 30 + 15, w = 0.5 + 0.35 * ((k * 5) % 3)) rotate(a) material(k % 3 == 0 ? BRICK : WALL) box([3.0, -w / 2, 9], [3.42, w / 2, 9.4 + 0.25 * ((k * 7) % 4)]);
}
// The round house about the tall tower, its white edge, and the wings to the west.
material(BRICK) translate([0.7, -1, -0.5]) cylinder(r = 9.2, h = 4.9, $fn = 48);
material("white-paint") translate([0.7, -1, 4.35]) cylinder(r = 9.45, h = 0.3, $fn = 48);
material("lead") translate([0.7, -1, 4.62]) cylinder(r1 = 9.35, r2 = 2.6, h = 0.8, $fn = 48);
material(BRICK) box([-12.5, 1, -0.5], [-6.6, 11.6, 4.3]);
material("white-paint") box([-12.6, 0.9, 4.25], [-6.5, 11.7, 4.5]);
material("lead") box([-12.5, 1, 4.45], [-6.6, 11.6, 4.6]);
material(WALL) difference() { translate([-12.3, 8, -0.5]) cylinder(r = 2.5, h = 8.2, $fn = 24); box([-12.29, 0, -1], [-6, 16, 9]); }
// The house of one storey to the north-east, drawn plainly on its outline from OpenStreetMap.
module wing(points, high) { material("render") translate([0, 0, -1.4]) linear_extrude(high + 1.4) polygon(points); material("lead") translate([0, 0, high]) linear_extrude(0.14) offset(delta = 0.25) polygon(points); }
wing([[0.5, 5.9], [8.8, 5.2], [17.6, 12.7], [21, 9.2], [24.6, 17.1], [21, 21.5], [9.2, 19.8], [4.1, 9.1], [0.5, 9.8]], 4.45);
wing([[14.5, 29.9], [17.8, 36.1], [-3.1, 48.2], [-5.8, 43]], 3.3);
wing([[9.2, 19.6], [21, 21.3], [24.6, 17.1], [31.2, 22.2], [34.2, 18.7], [48.3, 30.2], [42.7, 37.2], [39.6, 34.7], [35.2, 41.7], [28.3, 36.5], [21.6, 34.1], [14.5, 29.9]], 1.6);
// Its long roof is low and has a ridge along the middle.
material("lead") hull() {
  translate([0, 0, 1.7]) linear_extrude(0.05) polygon([[13, 22], [24.4, 17.4], [31.2, 22.4], [42.5, 36.9], [35.2, 41.5], [15, 30]]);
  translate([0, 0, 3.1]) linear_extrude(0.1) polygon([[17, 22.4], [22, 21.8], [38, 34.2], [36.5, 35]]);
}

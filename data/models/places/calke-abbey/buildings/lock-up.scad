use <openheritage-1.scad>

// The village lock-up: eight brick sides under a tall brick spire. The width is from its outline on OpenStreetMap, and the
// heights are worked out from a photograph, with a door of the usual height. A tree hides it from the laser survey. The
// door faces minus y.
ACROSS = 3.1;              // from one flat side to the one opposite
WALLS = 2.35;
BAND = 0.22;
TOP = 6.4;
DOOR = [0.85, 1.95];

module eight(across) circle(r = across / 2 / cos(22.5), $fn = 8);
module turned_eight(across) rotate(22.5) eight(across);

openings() {
  material("brown-brick") translate([0, 0, -0.5]) linear_extrude(WALLS + 0.5) turned_eight(ACROSS);
  translate([0, -ACROSS / 2, 0]) opening("flat", DOOR[0], DOOR[1], depth = 0.2, fill = "dark-timber", sides = "darkened-stone", ring = "darkened-stone", ring_width = 0.2, proud = 0.03);
}
material("darkened-stone") {
  translate([0, 0, WALLS - 0.02]) linear_extrude(BAND - 0.08) turned_eight(ACROSS + 0.12);
  hull() {
    translate([0, 0, WALLS + BAND - 0.1]) linear_extrude(0.03) turned_eight(ACROSS + 0.2);
    translate([0, 0, WALLS + BAND]) linear_extrude(0.02) turned_eight(ACROSS + 0.02);
  }
}
material("brown-brick") hull() {
  translate([0, 0, WALLS + BAND]) linear_extrude(0.02) turned_eight(ACROSS - 0.02);
  translate([0, 0, TOP - 0.02]) linear_extrude(0.02) turned_eight(0.12);
}
// The stone walls beside the road, which leave a gap for the door, with ivy over them. Their lines are from OpenStreetMap.
module wall(from, to) material("pink-rubble") hull() for (p = [from, to]) translate([p[0], p[1], -1.3]) cylinder(d = 0.4, h = 2.65, $fn = 6);
wall([-5.1, -1.3], [-0.55, -1.4]);
wall([0.6, -1.4], [6.75, -1.9]);
material("hedge") for (i = [0 : 11]) let (r = rands(0, 1, 3, i + 60)) translate([1.5 + 0.48 * i, -1.35 - 0.045 * i, 1.35 + 0.15 * r[0]]) scale([0.5, 0.42, 0.3 + 0.12 * r[1]]) sphere(r = 1, $fn = 8);
// A stone step at the door, and the grass bank that comes up to it from the road
material("dark-stone") box([-0.55, -1.8, -1.4], [0.6, -1.4, -0.02]);
material("rough-turf") hull() { box([-5, -1.7, -1.5], [6.7, -1.3, -0.35]); box([-0.8, -1.8, -1.5], [0.9, -1.5, -0.4]); box([-5, -3.4, -2.2], [6.7, -3.3, -1.5]); }
// The bus stop: a post with its flag, a timetable and a yellow bin
translate([-4.4, -3.3, -1.6]) {
  material("lead") cylinder(d = 0.09, h = 3, $fn = 10);
  material("white-paint") { box([-0.04, -0.03, 2.5], [0.42, 0.03, 3]); box([-0.17, -0.08, 1.3], [0.17, -0.04, 1.85]); }
  material("gold-paint") box([-0.2, -0.2, 0.75], [0.2, 0.05, 1.2]);
}
// The bushes and ivy that lean on it at both sides
module bush(at, size, seed) let (r = rands(0, 1, 280, seed)) for (i = [0 : 69]) let (a = 360 * r[i], up = r[i + 70], out = sqrt(1 - pow(up, 3)) * (0.75 + 0.25 * r[i + 140]))
  translate([at[0] + size[0] * out * cos(a), at[1] + size[1] * out * sin(a), at[2] + size[2] * up]) rotate(90 * r[i + 210]) scale([0.5, 0.38, 0.34 + 0.2 * r[i + 210]]) sphere(r = 1, $fn = 6);
material("hedge") { bush([-3.2, 0.3, 0.3], [1.5, 1.1, 3], 5); bush([3.6, 1.1, 0.3], [1.7, 1.2, 2.3], 9); bush([6.2, 1.2, 0.3], [2, 1.3, 2.8], 14); }
// The tall evergreen behind it on the left, thick with ivy down to the ground, twice as high as the spire
material("hedge") let (r = rands(0, 1, 780, 31)) for (i = [0 : 259]) let (a = 360 * r[i], up = r[i + 260], out = (up < 0.15 ? 0.75 : pow(1 - pow(up, 2.6), 0.6)) * (0.8 + 0.25 * r[i + 520]))
  translate([-3.1 + 2.1 * out * cos(a), 1.3 + 1.7 * out * sin(a), 0.4 + 9.4 * up]) rotate([30 * r[i], 0, 360 * r[i + 520]]) scale([0.62, 0.45, 0.4 + 0.25 * r[i + 520]]) sphere(r = 1, $fn = 6);
// Just under the sloping ground, to keep trees from hiding the door
material("grass") hull() { box([-2.2, -1.7, -1.5], [4, -1.5, -1.3]); box([-2.2, -5.5, -2.5], [4, -5.3, -2.3]); }
// Ivy up the left of the spire
material("hedge") for (i = [0 : 60]) let (r = rands(0, 1, 4, i + 200), z = 1.5 + 3.4 * r[0], a = 175 + 85 * r[1], out = z < WALLS + BAND ? 1.65 : 1.62 * (TOP - z) / (TOP - WALLS - BAND) + 0.05)
  translate([out * cos(a), out * sin(a), z]) scale([0.28, 0.28, 0.26]) sphere(r = 1, $fn = 6);

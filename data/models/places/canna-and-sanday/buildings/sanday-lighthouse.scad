use <openheritage-1.scad>

// Sanday Lighthouse: a small white tower on a concrete foot, with a platform on two sides and a stair up its west side. Zero is
// the ground under the middle of the tower. x is nearly east. Sizes are from the laser survey, and the rest from photographs.

WHITE = "fresh-white-paint";
GALLERY = 5.2;
FLOOR = 2.25;    // the top of the platform
module ring_rail(r, z, posts) material(WHITE) {
  for (a = [0 : 360 / posts : 359]) rotate(a) box([r - 0.02, -0.02, z], [r + 0.02, 0.02, z + 1.0]);
  for (h = [0.5, 0.98]) translate([0, 0, z + h]) rotate_extrude($fn = 32) translate([r - 0.02, 0]) square(0.04);
}
module rail(from, to, posts) material(WHITE) {
  for (h = [0.5, 1.0]) bar([from[0], from[1], from[2] + h], [to[0], to[1], to[2] + h], 0.045);
  for (i = [0 : posts]) let (p = from + (to - from) * i / posts) box([p[0] - 0.02, p[1] - 0.02, p[2]], [p[0] + 0.02, p[1] + 0.02, p[2] + 1.02]);
}
translate([0.1, -0.2, 0]) {
  material("stained-concrete") hull() { box([-1.9, -1.9, -0.6], [1.9, 1.9, 0]); box([-1.45, -1.45, FLOOR - 0.05], [1.45, 1.45, FLOOR]); }
  material(WHITE) {
    turned([[1.22, FLOOR - 0.1], [1.12, 4.9], [1.12, 6.78], [1.2, 6.8], [1.2, 6.88], [0.9, 6.88]], 32);
    translate([0, 0, GALLERY - 0.1]) cylinder(r = 2.0, h = 0.1, $fn = 32);
    translate([0, 0, 7.68]) turned([[1.42, 0], [1.42, 0.1], [0.3, 0.7], [0.17, 0.74], [0.17, 0.95], [0.05, 1.0], [0.05, 1.2]], 28);
    for (a = [22.5 : 45 : 359]) rotate(a) bar([1.13, 0, 4.2], [1.85, 0, GALLERY - 0.1], 0.07);
  }
  material("window-glass") translate([0, 0, 6.86]) cylinder(r = 1.06, h = 0.88, $fn = 24);
  material(WHITE) for (a = [0 : 30 : 330]) { p = [1.09 * cos(a), 1.09 * sin(a)]; q = [1.09 * cos(a + 30), 1.09 * sin(a + 30)];
    bar([p[0], p[1], 6.86], [q[0], q[1], 7.7], 0.035); bar([q[0], q[1], 6.86], [p[0], p[1], 7.7], 0.035); }
  ring_rail(1.95, GALLERY, 16);
  // Its two doors, on the platform and on the gallery, face west
  material("white-paint") { box([-1.24, -0.32, FLOOR], [-1.1, 0.32, FLOOR + 1.6]); box([-1.15, -0.3, GALLERY], [-1.0, 0.3, GALLERY + 0.95]); }
  // The ladder from the platform to the gallery
  material(WHITE) { for (y = [-1.75, -1.4]) bar([-1.65, y, FLOOR], [-1.65, y, GALLERY + 1], 0.045); for (z = [FLOOR + 0.3 : 0.3 : GALLERY]) bar([-1.65, -1.75, z], [-1.65, -1.4, z], 0.03); }
}
// The platform, its railings and the daymark on it
material("stained-concrete") {
  box([-4.1, -3.7, FLOOR - 0.2], [1.25, -1.6, FLOOR]);
  box([-4.1, -1.65, FLOOR - 0.2], [-1.3, 0.1, FLOOR]);
  for (x = [-4.0, -2.4, -0.8, 0.95]) { box([x, -3.6, -0.6], [x + 0.25, -3.35, FLOOR - 0.15]); box([x - 0.12, -3.72, -0.6], [x + 0.37, -3.23, 0.15]); }
  box([-4.0, -0.2, -0.6], [-3.75, 0.05, FLOOR - 0.15]);
  // The stair climbs to the south, along the foot of the tower
  for (i = [0 : 10]) box([-3.6, 0.1 + i * 0.22, FLOOR - 0.45 - i * 0.2], [-2.5, 0.34 + i * 0.22, FLOOR - 0.2 - i * 0.2]);
}
rail([-4.05, -3.65, FLOOR], [1.2, -3.65, FLOOR], 5);
rail([-4.05, -3.65, FLOOR], [-4.05, 0.05, FLOOR], 3);
rail([1.2, -3.65, FLOOR], [1.2, -1.7, FLOOR], 2);
for (x = [-3.55, -2.55]) rail([x, 0.1, FLOOR], [x, 2.5, 0], 3);
material("black-boards") translate([-2.45, -2.3, FLOOR]) rotate([0, 0, 90]) for (s = [-1, 1]) {
  bar([s * 0.55, 0, 0], [s * 0.1, 0, 2.2], 0.1);
  for (z = [0.3 : 0.25 : 2.1]) let (w = 0.55 - z * 0.205) box([-w, -0.03, z], [w, 0.03, z + 0.16]);
}

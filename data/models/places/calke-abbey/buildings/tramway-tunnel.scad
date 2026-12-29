use <openheritage-1.scad>

// The east mouth of the tunnel that takes the tramway under the drive. The heights and the walls beside the
// cutting are from the laser survey, and the arch is drawn from a photograph. Zero is the path in the middle of the
// arch, and minus y is the way out.
ARCH = [4.8, 2.8, 1.5];     // width, height and rise
TOP = 3.35;
THICK = 0.6;
STONE = "dark-rubble";
MIDDLE = 1.1;                 // the path in the cutting is to the right of zero

difference() {
  material(STONE) box([-3, 0, -0.8], [4.2, THICK, TOP]);
  material(STONE) translate([MIDDLE, -1, -1]) slab(3) arch("segmental", ARCH[0], ARCH[1] + 1, rise = ARCH[2]);
}
material(STONE) {
  translate([MIDDLE, 0, 0]) slab(0.02, 0.05) difference() {
    arch("segmental", ARCH[0] + 0.7, ARCH[1] + 0.35, rise = ARCH[2] + 0.15);
    translate([0, -0.5]) arch("segmental", ARCH[0], ARCH[1] + 0.5, rise = ARCH[2]);
    translate([-4, -1]) square([8, 1.6]);
  }
  // The walls beside the cutting, lower as they go
  hull() { box([3.6, 0, -0.8], [4, 0.4, TOP - 0.1]); box([5, -2.2, -0.8], [5.4, -1.8, 1.9]); }
  hull() { box([5, -2.2, -0.8], [5.4, -1.8, 1.9]); box([8, -3.8, -0.8], [8.4, -3.4, 0.9]); }
  hull() { box([-3, 0, -0.8], [-2.6, 0.4, TOP - 0.1]); box([-3, -6, -0.8], [-2.6, -5.6, 1.5]); }
  hull() { box([-3, -6, -0.8], [-2.6, -5.6, 1.5]); box([-2.9, -10.4, -0.8], [-2.5, -10, 0.6]); }
}
// The vault behind, with the first of the pale ribs that hold it up, and the dark beyond
module lining(grow) translate([0, 0, 0]) arch("segmental", ARCH[0] + grow, ARCH[1] + 0.8 + grow / 2, rise = ARCH[2]);
translate([MIDDLE, 0, -0.8]) {
  material(STONE) translate([0, THICK - 0.05, 0]) slab(6) difference() { lining(0.4); translate([0, -0.5]) arch("segmental", ARCH[0] - 0.02, ARCH[1] + 1.29, rise = ARCH[2]); }
  material("concrete") translate([0, 4, 0]) slab(0.25) difference() { lining(0.1); translate([0, -0.5]) arch("segmental", ARCH[0] - 0.4, ARCH[1] + 1.1, rise = ARCH[2] - 0.15); }
  material("shadow") translate([0, 6.3, 0]) slab(0.1) lining(0.4);
  material("concrete") translate([0, 5.4, 0]) slab(0.25) difference() { lining(0.1); translate([0, -0.5]) arch("segmental", ARCH[0] - 0.4, ARCH[1] + 1.1, rise = ARCH[2] - 0.15); }
}
// The fence above it
material("timber") {
  for (x = [-3 : 2 : 3]) box([x - 0.07, THICK + 0.1, TOP - 0.3], [x + 0.07, THICK + 0.24, TOP + 1.15]);
  for (z = [0.35, 0.68, 1.02]) box([-4, THICK + 0.05, TOP + z - 0.05], [4, THICK + 0.1, TOP + z + 0.05]);
}
// The ground over it
material("rough-turf") {
  hull() { box([-3.2, THICK - 0.1, TOP - 0.12], [4, THICK + 0.1, TOP - 0.05]); box([-4.5, 7.2, TOP - 0.12], [5.5, 7.3, TOP - 0.05]); }
  hull() { box([-4.5, 7.1, 0.5], [5.5, 7.3, TOP - 0.05]); box([-4.5, 9.8, 1.6], [5.5, 9.9, 2.6]); }
}
// The path through it. Inside, it rises to cover the ground, which the map keeps a little high there
material("carved-stone") { box([MIDDLE - 2.4, -0.1, -1], [MIDDLE + 2.4, 6.4, 0.12]); hull() { box([MIDDLE - 2.4, 1.8, -1], [MIDDLE + 2.4, 1.9, 0.12]); box([MIDDLE - 2.4, 6.2, -1], [MIDDLE + 2.4, 6.3, 1.2]); } hull() { box([MIDDLE - 2.05, -0.2, -1], [MIDDLE + 2.05, -0.1, 0.06]); box([-1.4, -10, -1], [1.2, -9.9, 0.06]); } }
material("rough-turf") hull() { box([-2.7, -10, -1], [2, -9.9, 0.03]); box([-2.7, -0.2, -1], [4, -0.1, 0.03]); box([4, -2, -1], [5, -1.9, 0.03]); }
// Ivy over the wall on the left and along the top
material("hedge") {
  for (i = [0 : 60]) let (r = rands(0, 1, 4, i + 11), y = -6 * r[0]) translate([-2.62 + 0.1 * r[3], y, 2.4 + y * 0.17 - 1.3 * r[1] * r[1]]) scale([0.16, 0.42, 0.3]) sphere(r = 1, $fn = 6);
  for (i = [0 : 45]) let (r = rands(0, 1, 4, i + 91), x = -3 + 6.8 * r[0] * r[3]) translate([x, 0.02, TOP - 0.55 * r[1] * r[1] * (x < -0.5 ? 2.4 : 0.8)]) scale([0.4, 0.13, 0.22]) sphere(r = 1, $fn = 6);
}
// The post beside the path that tells its story
translate([MIDDLE - 2.2, -1.3, 0]) rotate(20) {
  material("timber") box([-0.07, -0.05, -0.5], [0.07, 0.05, 1]);
  material("cream-paint") box([-0.2, -0.08, 0.75], [0.2, -0.05, 1.35]);
}

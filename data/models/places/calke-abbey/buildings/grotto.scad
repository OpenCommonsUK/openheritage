use <openheritage-1.scad>

// The grotto, in a hollow at the edge of the gardens. The hollow and the bank over it are from the laser survey. A
// photograph shows what is left of the grotto itself: a rough vault behind one wide arch edged with brick, with stones
// hanging from it, dry walls on each side and fallen rocks in front. Its size is worked out from that. Zero is its floor,
// and minus y is the way out.
ARCH = [4.4, 2.75];           // width and height
RISE = 1.75;
SIDE_WALLS = 2.1;
BANK = 4;
ROCK = "dark-rubble";
FORWARD = 1;                  // the mouth stands clear of the bank, where the ground on the map is still low

module mouth(grow = 0) translate([0, -0.6]) arch("segmental", ARCH[0] + 2 * grow, ARCH[1] + 0.6 + grow, rise = RISE + grow / 2);
translate([0, -FORWARD, 0]) {
difference() {
  union() {
    material(ROCK) hull() {
      box([-3.1, -0.2, -0.4], [3.1, 0.3, 1.6]);
    }
    // Turf over the back of it, down to the ground
    material("rough-turf") intersection() {
      translate([0, 0.6, -0.4]) scale([5.6, 4.6, BANK + 0.4]) sphere(r = 1, $fn = 28);
      box([-6, -0.1, -0.4], [6, 6, 4]);
    }
  }
  material("bare-rock") hull() {
    translate([0, -1, 0]) slab(1.2) mouth();
    translate([0, 2.4, 0]) slab(0.4) scale([0.8, 0.85]) mouth();
  }
}
// The rough inside, near the front so that the bank behind doesn't show through it
material("dark-rock") translate([0, 0.62, 0]) slab(1.7) difference() { mouth(0.05); scale([0.97, 0.97]) mouth(-0.03); }
material("dark-rubble") translate([0, 2.2, 0]) slab(0.2) mouth(0.02);
// The back of the hollow: broken stone, thickly set, with no gaps between
material("dark-rock") for (row = [0 : 7], i = [0 : 13]) let (r = rands(0, 1, 5, row * 20 + i + 700), x = -2.2 + 0.33 * i + 0.16 * (row % 2), z = 0.1 + 0.33 * row)
  if (pow(x / 2.2, 2) + pow(max(z - 0.9, 0) / 1.85, 2) < 1.02) translate([x, 2.05 - 0.1 * r[0], z]) rotate([90, 90 * r[1], 0]) rough_stone([0.55 + 0.2 * r[2], 0.5 + 0.15 * r[3], 0.12 + 0.28 * r[4]], row * 20 + i, sunk = 0.12);
material("rough-turf") box([-3, -3.2, -0.9], [3, 2.4, 0.04]);
// The edge of the vault, two bricks thick
material("old-brick") translate([0, -0.22, 0]) slab(0.4) difference() { mouth(0.12); mouth(0); translate([-4, -1]) square([8, 1.9]); }
// Rough stones that hang from the vault
material("bare-rock") for (i = [0 : 26]) let (a = 22 + i * 5.2, r = rands(0, 1, 4, i + 3)) translate([(2.12 - 0.1 * r[3]) * cos(a), 0.05 + 0.75 * r[0], 0.9 + 1.72 * sin(a)]) rotate([170 + 20 * r[3], 0, 90 * r[1]]) rough_stone([0.35 + 0.35 * r[3], 0.35, 0.18 + 0.5 * r[2]], i + 20, sunk = 0.1);
// Dry walls on each side, lower as they go
for (side = [-1, 1]) material(ROCK) {
  hull() { box([side * 3 - 0.2, -0.3, -0.4], [side * 3 + 0.2, 0.3, SIDE_WALLS]); box([side * 5.6 - 0.2, -0.9, -0.4], [side * 5.6 + 0.2, -0.4, 1.5]); }
  for (i = [0 : 4]) translate([side * (3.1 + 0.55 * i), -0.25 - 0.12 * i, SIDE_WALLS - 0.13 * i]) rough_stone([0.55, 0.5, 0.35], i * 7 + side + 40, sunk = 0.2);
}
// Ivy and weeds that hang down at both sides
material("hedge") for (i = [0 : 11]) let (r = rands(0, 1, 3, i + 77), side = i % 2 == 0 ? -1 : 1) translate([side * (2.55 + 0.9 * r[0]), -0.3 - 0.2 * r[1], 1.2 + 0.09 * i]) scale([0.45, 0.25, 0.3 + 0.3 * r[2]]) sphere(r = 1, $fn = 8);
// Long grass among them
material("rough-turf") for (i = [0 : 179]) let (r = rands(0, 1, 5, i + 900), y = -3.1 + 3.4 * r[1]) translate([-2.5 + 5 * r[0], y, 0]) rotate([24 * r[2] - 12, 24 * r[3] - 12, 0]) cylinder(d1 = 0.16, d2 = 0.01, h = 0.2 + 0.35 * r[4], $fn = 4);
// Fallen rocks in front, paler where they have broken
material("pale-granite") for (p = [[-2.6, -2.3, 2, 1.1, 0.8], [1.2, -2.2, 1.3, 1, 0.95], [-1, -2.1, 1.3, 0.8, 0.45], [-2.5, -3.6, 1.5, 1, 0.6]])
  // each is a jagged lump: the hull of points thrown about a box
  let (r = rands(-1, 1, 36, p[2] * 100 + p[0])) translate([p[0], p[1], 0.15]) rotate(p[0] * 30) hull() for (i = [0 : 11])
    translate([p[2] * 0.55 * r[3 * i], p[3] * 0.55 * r[3 * i + 1], p[4] * (0.35 + 0.65 * r[3 * i + 2])]) cube(0.02);
}

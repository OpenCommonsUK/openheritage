// The White Spring's well house on Wellhouse Lane. Lengths are in metres. The front faces minus y, on to the lane, and zero is at
// the foot of its middle, 45.4 m above the sea. The laser survey gives its size and its flat roof, and the front is from
// photographs. How the front is laid out away from the door is a guess.

use <openheritage-1.scad>

STONE = "worn-grey-stone";
TRIM = "weathered-stone";
TOP = 5.4;

openings() {
  material(STONE) {
    box([-6.5, 0, -1.2], [6, 8.2, TOP]);
    box([1.8, 8, -1.2], [6, 11, TOP]);
    for (x = [-2.7, 1.9]) box([x - 1.1, -1, -1.2], [x + 1.1, 0.1, TOP]);
  }
  translate([-0.4, 0, 0]) opening("flat", 1.55, 2.65, depth = 0.5, fill = "shadow", sides = STONE);
}
material("larch-boards") for (s = [-1, 1]) translate([-0.4 + s * 0.78, 0, 0.05]) rotate(s * 62) box([min(0, -s * 0.76), -0.06, 0], [max(0, -s * 0.76), 0, 2.5]);
material(TRIM) {
  for (r = [[-6.5, -3.8, 0], [-3.8, -1.6, -1], [-1.6, 0.8, 0], [0.8, 3, -1], [3, 6, 0]]) box([r[0], r[2] - 0.08, TOP - 0.02], [r[1], r[2] + 0.5, TOP + 0.14]);
  // The tablet of 1872 over the door, with the town's arms.
  translate([-0.4, 0, 3.25]) {
    slab(0.05, 0.14) difference() { translate([-0.75, 0]) square([1.5, 1.6]); translate([0, 0.14]) arch("round", 1.2, 1.3); }
    slab(0.05, 0.05) translate([-0.7, 0]) square([1.4, 1.5]);
    translate([0, -0.05, 0.85]) scale([1, 0.3, 1]) sphere(r = 0.26, $fn = 12);
    for (z = [0.2 : 0.13 : 0.5]) box([-0.45, -0.08, z], [0.45, 0, z + 0.06]);
    box([-0.85, -0.2, 1.55], [0.85, 0, 1.68]);
    box([-0.85, -0.2, -0.1], [0.85, 0, 0.02]);
  }
  box([-1.55, -0.85, -0.6], [-1.2, 0, 0.35]);
}
material("rough-turf") { box([-6.3, 0.5, TOP - 0.1], [5.8, 8, TOP + 0.03]); box([2, 7.9, TOP - 0.1], [5.8, 10.8, TOP + 0.03]); }
// The spring that runs into a half-round basin against the wall.
translate([4.4, 0, -0.3]) {
  material(STONE) difference() { translate([0, 0, -1]) cylinder(r = 1.25, h = 1.6, $fn = 24); translate([0, 0, 0]) cylinder(r = 0.98, h = 3, $fn = 24); box([-2, 0, -2], [2, 2, 3]); }
  material("still-water") intersection() { translate([0, 0, -0.2]) cylinder(r = 1, h = 0.55, $fn = 24); box([-2, -2, -2], [2, 0, 3]); }
  material("hedge") for (p = [[0.3, -0.35, 0.5, 0.28], [0.6, -0.25, 0.8, 0.22], [-0.2, -0.4, 0.45, 0.2]]) translate([p[0], p[1], p[2]]) sphere(r = p[3], $fn = 8);
  material("black-iron") translate([-0.55, 0, 1.3]) { box([-0.12, -0.03, -0.12], [0.12, 0, 0.12]); bar([0, 0, 0], [0, -0.3, 0], 0.09); bar([0, -0.27, 0.03], [0, -0.27, -0.2], 0.07); }
}

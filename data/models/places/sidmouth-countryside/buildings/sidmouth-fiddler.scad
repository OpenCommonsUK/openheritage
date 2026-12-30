use <openheritage-1.scad>

// The Sidmouth Fiddler, a bronze a little larger than life, on two octagonal steps of pale stone. Beside it stand two
// carved stone planters. Metres. Zero is the gravel under the statue. Drawn from photographs, with a man's height as the scale.
BRONZE = "dark-bronze";
STONE = "portland-stone";

module limb(points, sizes) for (i = [0 : len(points) - 2]) hull() for (k = [0, 1]) translate(points[i + k]) sphere(r = sizes[i + k], $fn = 9);
module octagon(r, from, to) translate([0, 0, from]) rotate(22.5) cylinder(r = r, h = to - from, $fn = 8);

material(STONE) { octagon(1.25, -0.3, 0.12); octagon(0.85, 0.1, 0.3); }
translate([0, 0, 0.3]) rotate(75) material(BRONZE) {   // he looks out over the lawn
  // His legs, the left one forward
  limb([[-0.2, 0.1, 0.06], [-0.17, 0.06, 0.5], [-0.1, 0.02, 0.95]], [0.075, 0.085, 0.13]);
  limb([[0.2, -0.16, 0.06], [0.17, -0.12, 0.5], [0.09, 0, 0.95]], [0.075, 0.085, 0.13]);
  for (p = [[-0.2, 0.1], [0.2, -0.16]]) hull() { translate([p[0], p[1] + 0.03, 0.05]) sphere(r = 0.07, $fn = 8); translate([p[0] * 1.15, p[1] - 0.2, 0.04]) sphere(r = 0.05, $fn = 8); }
  // His coat, open at the front, with its tails
  hull() { translate([0, 0, 0.95]) scale([1, 0.72, 0.6]) sphere(r = 0.21, $fn = 12); translate([0, 0.02, 1.42]) scale([1.15, 0.7, 0.7]) sphere(r = 0.21, $fn = 12); }
  hull() { translate([-0.12, 0.13, 0.75]) sphere(r = 0.06, $fn = 7); translate([0.12, 0.13, 0.75]) sphere(r = 0.06, $fn = 7); translate([0, 0.08, 1.1]) scale([1.4, 0.7, 1]) sphere(r = 0.14, $fn = 8); }
  // His head, turned to the fiddle, and a tall hat
  limb([[0, 0, 1.5], [0.03, -0.03, 1.62]], [0.08, 0.07]);
  translate([0.04, -0.05, 1.72]) scale([0.85, 1, 1.2]) sphere(r = 0.11, $fn = 12);
  translate([0.05, -0.15, 1.7]) sphere(r = 0.028, $fn = 6);
  translate([0.04, -0.04, 1.8]) rotate([-8, 4, 0]) { cylinder(r = 0.2, h = 0.025, $fn = 16); cylinder(r1 = 0.12, r2 = 0.135, h = 0.24, $fn = 14); }
  // The left arm holds the fiddle out, and the right one draws the bow
  limb([[0.22, 0, 1.45], [0.36, -0.12, 1.2], [0.4, -0.4, 1.28]], [0.085, 0.065, 0.045]);
  limb([[-0.22, 0, 1.45], [-0.4, -0.08, 1.2], [-0.2, -0.33, 1.12]], [0.085, 0.065, 0.045]);
  translate([0.12, -0.2, 1.42]) rotate([0, 12, -55]) {
    for (x = [0, 0.17]) translate([x, 0, 0]) scale([1, 0.9, 0.3]) sphere(r = 0.105, $fn = 12);
    box([0.2, -0.015, 0], [0.47, 0.015, 0.03]);
  }
  bar([-0.22, -0.35, 1.12], [0.42, -0.42, 1.52], 0.018);
}
// The two planters, each a carved bowl on a stem
for (p = [[5.6, -5.2], [5.6, 5.4]]) translate(p) {
  material(STONE) {
    octagon(1.1, -0.3, 0.14); octagon(0.72, 0.13, 0.26);
    octagon(0.46, 0.25, 0.34); octagon(0.36, 0.33, 0.62); octagon(0.42, 0.6, 0.68);
    translate([0, 0, 0.67]) rotate(22.5) cylinder(r1 = 0.4, r2 = 0.62, h = 0.12, $fn = 8);
    octagon(0.6, 0.78, 1.0); octagon(0.66, 1.0, 1.06);
  }
  for (i = [0 : 7]) rotate(45 * i) material("carved-stone") box([-0.18, -0.575, 0.8], [0.18, -0.5, 0.98]);
  material("loose-leaves") translate([0, 0, 1.03]) cylinder(r = 0.52, h = 0.1, $fn = 10);
  material("loose-leaves") translate([0, 0, 1.1]) cylinder(r1 = 0.17, r2 = 0.02, h = 0.6, $fn = 7);
  for (i = [0 : 25]) let (a = i * 137.5, d = 0.16 + 0.36 * ((i * 7) % 26) / 26) material(["red-paint", "yellow-paint", "red-paint", "white-paint"][i % 4]) translate([d * cos(a), d * sin(a), 1.17]) sphere(r = 0.045, $fn = 6);
  material("loose-leaves") for (i = [0 : 17]) let (a = i * 137.5 + 40, d = 0.2 + 0.32 * ((i * 5) % 18) / 18) translate([d * cos(a), d * sin(a), 1.14]) scale([1, 1, 0.8]) sphere(r = 0.09, $fn = 5);
}

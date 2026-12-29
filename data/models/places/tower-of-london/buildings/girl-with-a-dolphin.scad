use <openheritage-1.scad>
// The pool and the bronze statue. The size of the pool is from OpenStreetMap, and the figures from a photograph.

module limb(points, sizes) for (i = [0 : len(points) - 2]) hull() { translate(points[i]) sphere(sizes[i], $fn = 10); translate(points[i + 1]) sphere(sizes[i + 1], $fn = 10); }
// The pool: a low sloping rim of dark brick round a pale basin
material("brown-brick") difference() { translate([0, 0, -0.6]) cylinder(r1 = 4.3, r2 = 3.95, h = 1.1, $fn = 40); cylinder(r = 3.55, h = 2, $fn = 40); }
material("weathered-lead") translate([0, 0, -0.5]) difference() { cylinder(r = 3.6, h = 0.95, $fn = 40); translate([0, 0, 0.6]) cylinder(r1 = 3.1, r2 = 3.5, h = 0.4, $fn = 40); }
material("pale-water") cylinder(r = 3.3, h = 0.28, $fn = 40);
// Seen from the path to the west, x runs to the right
material("grey-green-bronze") rotate(-90) {
  // the dolphin, standing nearly upright on its tail with its beak held up to the girl
  limb([[0.12, 0, 0.2], [-0.05, 0, 0.6], [-0.08, 0, 0.95], [0.05, 0, 1.4], [0.28, 0, 1.85], [0.46, 0, 2.3], [0.5, 0, 2.75], [0.38, 0, 3.12], [0.18, 0, 3.36], [-0.02, 0, 3.52], [-0.12, 0, 3.6]], [0.1, 0.09, 0.12, 0.2, 0.28, 0.33, 0.33, 0.28, 0.2, 0.09, 0.05]);
  // its tail, the fin on its back and the one below
  hull() { translate([-0.05, 0, 0.62]) sphere(0.09, $fn = 6); translate([-0.75, 0.3, 0.78]) sphere(0.04, $fn = 6); translate([-0.7, -0.3, 0.72]) sphere(0.04, $fn = 6); translate([0.1, 0, 0.8]) sphere(0.06, $fn = 6); }
  hull() { translate([0.76, 0, 2.6]) sphere(0.06, $fn = 6); translate([0.7, 0, 2.15]) sphere(0.06, $fn = 6); translate([1.15, 0, 1.95]) sphere(0.03, $fn = 6); }
  hull() { translate([0.25, 0, 2.4]) sphere(0.06, $fn = 6); translate([0.35, 0, 2.1]) sphere(0.06, $fn = 6); translate([-0.15, 0, 1.75]) sphere(0.03, $fn = 6); }
  // the girl, diving: her head beside the dolphin's, her back arched and her feet in the air
  limb([[-0.62, 0, 3.35], [-0.78, 0, 3.65], [-0.8, 0, 4], [-0.62, 0, 4.4], [-0.5, 0, 4.65]], [0.12, 0.19, 0.17, 0.14, 0.2]);
  translate([-0.5, 0, 3.08]) sphere(0.17, $fn = 12);
  limb([[-0.5, 0.09, 4.65], [-0.45, 0.12, 5.2], [-0.62, 0.12, 5.75], [-0.6, 0.12, 6.05]], [0.18, 0.12, 0.08, 0.04]);
  limb([[-0.5, -0.09, 4.65], [-0.12, -0.12, 5.15], [0.02, -0.12, 5.75], [0.22, -0.12, 5.95]], [0.18, 0.12, 0.08, 0.04]);
  limb([[-0.72, 0.16, 3.6], [-0.25, 0.2, 3.75], [0.32, 0.2, 3.5]], [0.08, 0.06, 0.05]);
  // her hair, swept back
  limb([[-0.55, 0, 3.1], [-0.85, 0, 3.0], [-1.05, 0, 3.15]], [0.14, 0.1, 0.03]);
  limb([[-0.7, -0.16, 3.55], [-0.95, -0.25, 3.1], [-0.6, -0.2, 2.7]], [0.08, 0.06, 0.05]);
}

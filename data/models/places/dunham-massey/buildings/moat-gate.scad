// The gate in the moat wall north of the house, where steps or a boat could once have reached the water.
// Lengths are in metres. x runs along the wall, and minus y is the garden. Places and heights of the piers are from the laser survey.

use <openheritage-1.scad>

HALF = 3.65;
for (x = [-HALF, HALF]) translate([x, 0, 0]) {
  material("grinshill-stone") { box([-0.48, -0.48, -1.2], [0.48, 0.48, 2.1]); }
  material("dark-stone") { box([-0.52, -0.52, -1.2], [0.52, 0.52, 0.3]); box([-0.56, -0.56, 2.08], [0.56, 0.56, 2.2]); box([-0.62, -0.62, 2.18], [0.62, 0.62, 2.3]); box([-0.45, -0.45, 2.28], [0.45, 0.45, 2.38]); }
}
material("black-iron") {
  for (z = [0.15, 1.05]) box([-HALF + 0.45, -0.02, z], [HALF - 0.45, 0.02, z + 0.05]);
  for (x = [-HALF + 0.5 : 0.16 : HALF - 0.5]) translate([x, 0, 0.1]) cylinder(r = 0.014, h = 1.15 + 0.2 * pow(abs(x) / HALF, 2), $fn = 5);
  for (x = [-0.05, 0.05]) box([x - 0.03, -0.03, 0.05], [x + 0.03, 0.03, 1.35]);
}
material("dark-stone") box([-HALF, -0.3, -1.2], [HALF, 0.3, 0.05]);

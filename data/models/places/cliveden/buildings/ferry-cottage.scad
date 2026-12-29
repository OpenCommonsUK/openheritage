use <openheritage-1.scad>

// A small cottage by the old ferry, white with dark red timbers. The river is towards minus x. The plan, eaves, ridges and
// chimney are from the laser survey. The sides towards the river and downstream are from a photograph taken across the water.
PAINT = "maroon-paint";
WHITE = "cream-paint";
TILE = "clay-tile";

module timber(a, b, wide = 0.16) bar([a[0], -0.02, a[1]], [b[0], -0.02, b[1]], wide);
module curve(from, to, bend) for (i = [0 : 4]) let (p = function(t) from + (to - from) * t + [0, 1] * bend * 4 * t * (1 - t)) timber(p(i / 5), p((i + 1) / 5), 0.15);
// A gable's timbers, on stand(): `wide` across, from its left corner.
module gable(wide, eaves, rise) translate([wide / 2, 0, 0]) material(PAINT) {
  timber([-wide / 2, eaves], [wide / 2, eaves]);
  for (s = [-1, 1]) {
    bar([s * (wide / 2 + 0.3), -0.33, eaves - 0.3 * rise / (wide / 2)], [0, -0.33, eaves + rise + 0.05], 0.17);
    curve([s * wide * 0.3, eaves], [s * 0.05, eaves + rise * 0.72], s * 0.0 + 0.18);
  }
}
module casement(wide, sill, high, lights) translate([0, 0, sill]) {
  material("glass") box([-wide / 2, -0.03, 0], [wide / 2, 0.04, high]);
  material(PAINT) { for (i = [0 : lights]) box([-wide / 2 + i * wide / lights - 0.05, -0.08, 0], [-wide / 2 + i * wide / lights + 0.05, 0.02, high]); for (z = [0, high * 0.66, high]) box([-wide / 2 - 0.05, -0.08, z - 0.05], [wide / 2 + 0.05, 0.02, z + 0.05]); }
}
module posts(xs, eaves) material(PAINT) for (x = xs) box([x - 0.08, -0.05, -0.2], [x + 0.08, 0.02, eaves]);

house([-6.4, -0.9], [1.2, 2.5], 2.9, 4.95, WHITE, TILE, overhang = 0.35);                   // the north range, with a gable to the river
difference() {
  house([-5.6, -7.1], [-1.5, 0.5], 2.75, 5.15, WHITE, TILE, along = "y", overhang = 0.35);  // the main ridge, with a gable downstream
  material(WHITE) box([-5.1, -7.6, 0], [-2.6, -5.6, 2.45]);                                 // and the porch cut into it
}
house([-6.6, -4.2], [-3.6, -1.8], 2.8, 4.05, WHITE, TILE, overhang = 0.3);                  // the bay with a smaller gable
house([-2.2, -6.5], [2.2, -3.4], 2.75, 4.45, WHITE, TILE, hip = 1.4, overhang = 0.35);
material(WHITE) box([-2.2, -3.6, -0.5], [2.1, -0.5, 2.8]);
material("lead") box([-2.2, -3.6, 2.78], [2.2, -0.5, 2.92]);
stand([-6.4, 2.5], [-6.4, -0.9]) { gable(3.4, 2.9, 2.05); posts([0.08, 1, 2.4, 3.32], 2.9); translate([1.7, 0, 0]) casement(1.2, 1.1, 1.35, 3); }
stand([-6.6, -1.8], [-6.6, -4.2]) { gable(2.4, 2.8, 1.25); posts([0.08, 2.32], 2.8); translate([1.2, 0, 0]) casement(1.9, 1.05, 1.5, 5); }
stand([-5.6, -4.2], [-5.6, -7.1]) posts([0.4, 1.5, 2.82], 2.75);
stand([-5.6, -7.1], [-1.5, -7.1]) { gable(4.1, 2.75, 2.4); posts([0.08, 0.5, 3, 4.02], 2.75); }
material(PAINT) { box([-4.35, -5.62, 0], [-4.25, -5.55, 2.1]); box([-3.45, -5.62, 0], [-3.35, -5.55, 2.1]); box([-4.35, -5.62, 2.05], [-3.35, -5.55, 2.15]); }
material("shadow") box([-4.25, -5.63, 0], [-3.45, -5.55, 2.06]);
stand([-1.5, -6.5], [2.2, -6.5]) { posts([0.3, 1.9, 3.62], 2.75); translate([1.1, 0, 0]) casement(1.3, 1, 1.4, 3); translate([2.8, 0, 0]) casement(1.4, 1, 1.4, 3); }
stand([2.2, -6.5], [2.2, -3.4]) { posts([0.08, 3.02], 2.75); translate([1.55, 0, 0]) casement(1.6, 1, 1.4, 3); }
// The terrace at the downstream end, with its red rail.
material("paving") box([-5.4, -9.2, -0.5], [3.4, -6.4, 0.08]);
material(PAINT) { for (x = [-2.4 : 1.4 : 3.3]) box([x - 0.05, -9.15, 0], [x + 0.05, -9.05, 1]); for (z = [0.5, 0.95]) box([-2.4, -9.13, z], [3.3, -9.07, z + 0.08]); for (z = [0.5, 0.95]) box([3.23, -9.1, z], [3.3, -6.4, z + 0.08]); }
translate([-3.75, -0.9, 4.5]) chimney([0.95, 0.75], 2.4, stone = "brick", pots = 2);

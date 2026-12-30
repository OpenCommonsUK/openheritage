use <openheritage-1.scad>

TALL = 2.67;       // the whole height, as given in the helpers' note
STEPS = [2.3, 1.7, 1.15];   // widths of the three square steps, by eye
RISE = 0.19;

material("weathered-stone") {
  for (i = [0 : 2]) let(w = STEPS[i] / 2) box([-w, -w, i == 0 ? -0.3 : i * RISE - 0.03], [w, w, (i + 1) * RISE]);
  translate([0, 0, 3 * RISE - 0.02]) rotate(45) turned([[0.34, 0], [0.34, 0.14], [0.22, 0.24], [0.19, 0.66], [0.26, 0.7], [0.18, 0.76], [0.13, 1.2], [0.18, 1.24]], 4);
  translate([0, 0, 2.27]) turned([[0.14, 0], [0.19, 0.04], [0.09, 0.1], [0.07, 0.22], [0.11, 0.25], [0.05, 0.28]], 8);
}
difference() {
  material("weathered-stone") translate([0, 0, 1.78]) rotate(22.5) turned([[0.14, 0], [0.33, 0.16], [0.33, 0.36], [0.14, 0.52]], 8);
  // the hollow dials
  for (a = [0 : 45 : 315]) rotate(a) translate([0.31, 0, 2.04]) rotate([0, 90, 0]) material("dark-stone") cylinder(r = 0.09, h = 0.2, center = true, $fn = 10);
}
material("weathered-stone") translate([0, 0, TALL - 0.2]) turned([[0.05, 0], [0.1, 0.05], [0.1, 0.15], [0.04, 0.2]], 12);

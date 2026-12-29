use <openheritage-1.scad>

// A small house for the Astor children, now a cafe: pebbled panels in a frame of dark timber with rows of crossed arches.
// North is plus y. The plan, eaves, ridges and chimneys are from the laser survey. The north side is from a photograph, and
// the south side is drawn to match it, as a guess.
WOOD = "maroon-paint";
PANEL = "flint";
TILE = "brown-clay-tile";
EAVES = 2.35;

module timber(a, b, wide = 0.13) bar([a[0], -0.02, a[1]], [b[0], -0.02, b[1]], wide);
// A row of arches that cross each other, `long` from x, from height z, each `span` wide.
// Each half circle stands on the lower rail, and another hangs from the upper one, so that they cross.
module arches(x, z, long, span, high = 0.78, hang = true) let (n = max(1, round(long / span)), r = long / n / 2) for (i = [0 : n - 1], up = hang ? [1, -1] : [1], k = [0 : 8]) let (a = function(t) [x + (2 * i + 1) * r - r * 0.97 * cos(t), z + (up > 0 ? 0 : high) + up * high * 0.52 * sin(t)]) timber(a(k * 20), a(k * 20 + 20), 0.08);
module rails(from, to, zs) for (z = zs) timber([from, z], [to, z]);
module gable_front(wide, eaves, rise) {
  function top(x) = eaves + rise * (1 - abs(x) / (wide / 2));
  material(WOOD) {
    for (s = [-1, 1]) { bar([s * (wide / 2 + 0.35), -0.42, eaves - 0.35 * rise / (wide / 2)], [0, -0.42, eaves + rise + 0.08], 0.2); for (k = [1 : 8]) let (x = s * wide / 2 * (k / 8.5)) translate([x, -0.42, top(x) - 0.2]) rotate([90, 0, 0]) cylinder(r = 0.13, h = 0.06, $fn = 8); }
  }
}
module windows(x, low, high, wide, lights) translate([x, 0, 0]) {
  material("blackened-stone") box([-wide / 2, -0.012, low], [wide / 2, 0.04, high]);
  material("glass") box([-wide / 2, -0.06, low], [wide / 2, -0.03, high]);
  material("white-paint") for (i = [0 : lights - 1], z = [[0, 0.38], [0.38, 1]]) let (a = -wide / 2 + i * wide / lights + 0.05, b = a + wide / lights - 0.1, l = low + (high - low) * z[0] + 0.05, h = low + (high - low) * z[1] - 0.05) { for (x = [a, b - 0.035]) box([x, -0.09, l], [x + 0.035, -0.04, h]); for (y = [l, h - 0.035]) box([a, -0.09, y], [b, -0.04, y + 0.035]); }
  material(WOOD) { for (i = [0 : lights]) box([-wide / 2 + i * wide / lights - 0.05, -0.11, low], [-wide / 2 + i * wide / lights + 0.05, 0, high]); for (z = [low, low + (high - low) * 0.38, high]) box([-wide / 2 - 0.05, -0.12, z - 0.05], [wide / 2 + 0.05, 0, z + 0.05]); }
  material("white-paint") for (i = [0 : lights - 1], z = [0.6, 0.8]) box([-wide / 2 + i * wide / lights + 0.05, -0.07, low + (high - low) * z], [-wide / 2 + (i + 1) * wide / lights - 0.05, -0.04, low + (high - low) * z + 0.03]);
}

// The larger block, with a wide gable at each end and brick sides.
house([-0.4, -3.3], [5.6, 5.4], EAVES, 4.95, PANEL, TILE, along = "y", overhang = 0.45);
material("brick") { box([5.5, -3.2, -0.4], [5.64, 5.3, EAVES]); }
for (end = [[[5.6, 5.4], [-0.4, 5.4]], [[-0.4, -3.3], [5.6, -3.3]]]) stand(end[0], end[1]) {
  translate([3, 0, 0]) gable_front(6, EAVES, 2.6);
  material(WOOD) {
    rails(0, 6, [0.5, 1.3, 2.3]); rails(0.65, 5.35, [2.95]); rails(1.6, 4.4, [3.65]);
    for (x = [0.06, 0.95, 1.7, 4.3, 5.05, 5.94]) timber([x, 0.45], [x, min(2.95, EAVES + 2.6 * (1 - abs(x - 3) / 3))]);
    for (x = [2.1, 3, 3.9]) timber([x, 2.95], [x, EAVES + 2.6 * (1 - abs(x - 3) / 3)]);
    arches(0.1, 0.52, 1.85, 0.92); arches(4.05, 0.52, 1.85, 0.92);
    arches(0.75, 2.32, 4.5, 0.9, 0.62);
    arches(2, 3.67, 2, 1.0, 0.7, hang = false);
  }
  windows(3, 0.72, 2.25, 1.75, 4);
}
// The lower wing, with a small gabled bay on each side.
house([-8.4, -1.4], [-0.2, 3.4], EAVES, 5.05, PANEL, TILE, overhang = 0.35);
for (s = [0, 1]) translate([-5.5, 1, 0]) rotate(s * 180) translate([0, 0, 0]) {
  house([-1.5, 2.2], [1.5, 4.4], EAVES, 3.95, PANEL, TILE, along = "y", overhang = 0.35);
  stand([1.5, 4.4], [-1.5, 4.4]) {
    translate([1.5, 0, 0]) gable_front(3, EAVES, 1.6);
    material(WOOD) { rails(0, 3, [0.5, 1.2, 2.3]); for (i = [0 : 4]) timber([0.06 + i * 0.72, 0.45], [0.06 + i * 0.72, 2.35]); arches(0.1, 0.52, 2.8, 0.93); }
    for (i = [0 : 3]) translate([0.42 + i * 0.72, 0, 1.3]) { material("red-paint") box([-0.2, -0.04, 0], [0.2, 0.02, 0.6]); material("red-paint") translate([0, 0, 0.72]) rotate([90, 0, 0]) translate([0, 0, -0.02]) cylinder(r = 0.17, h = 0.06, $fn = 12); }
  }
  for (side = [[[1.5, 2.4], [1.5, 4.4]], [[-1.5, 4.4], [-1.5, 2.4]]]) stand(side[0], side[1]) { material(WOOD) { rails(0, 2, [0.5, 1.2, 2.3]); for (i = [0 : 3]) timber([0.06 + i * 0.63, 0.45], [0.06 + i * 0.63, 2.35]); arches(0.05, 0.52, 1.9, 0.63); }
    for (i = [0 : 2]) translate([0.37 + i * 0.63, 0, 1.3]) material("red-paint") { box([-0.18, -0.04, 0], [0.18, 0.02, 0.6]); translate([0, 0.02, 0.72]) rotate([90, 0, 0]) cylinder(r = 0.15, h = 0.06, $fn = 12); } }
  stand(s == 0 ? [5.3, 2.4] : [-1.5, 2.4], s == 0 ? [1.5, 2.4] : [-5.3, 2.4]) material(WOOD) { rails(0, 3.7, [0.5, 1.2, 2.3]); for (i = [0 : 4]) timber([0.1 + i * 0.88, 0.45], [0.1 + i * 0.88, 2.35]); arches(0.1, 0.52, 3.5, 0.88); }
}
stand([-8.4, 3.4], [-8.4, -1.4]) { translate([2.4, 0, 0]) gable_front(4.8, EAVES, 2.7); material(WOOD) { rails(0, 4.8, [0.5, 1.3, 2.3]); for (x = [0.06, 1.2, 3.6, 4.74]) timber([x, 0.45], [x, 2.35]); arches(0.1, 0.52, 4.6, 0.92); } }
// The plinth, the pair of tall chimneys, and the stack against the east side.
material("weathered-concrete") { box([-0.5, -3.4, -0.5], [5.7, 5.5, 0.42]); box([-8.5, -1.5, -0.5], [-0.3, 3.5, 0.42]); for (y = [[-3.5, -1.3], [3.3, 5.5]]) box([-7.1, y[0], -0.5], [-3.9, y[1], 0.42]); }
material("concrete") { box([-3.55, 0.6, 4], [-2.45, 1.8, 5.55]); hull() { box([-3.65, 0.5, 5.5], [-2.35, 1.9, 5.6]); box([-3.35, 0.65, 5.95], [-2.65, 1.75, 6]); } for (y = [0.66, 1.36]) { box([-3.25, y, 5.9], [-2.75, y + 0.38, 7.2]); box([-3.32, y - 0.05, 7.2], [-2.68, y + 0.43, 7.36]); } }
material("concrete") { box([5.5, 0.4, -0.5], [6.4, 1.6, 3.2]); box([5.4, 0.3, 3.2], [6.5, 1.7, 3.35]); }

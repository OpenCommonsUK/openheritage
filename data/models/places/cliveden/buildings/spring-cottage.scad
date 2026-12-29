use <openheritage-1.scad>

// A cottage of white walls, red brick and half timber beside the Thames. The river is towards minus x and north is plus y.
// Plan, eaves, ridges and chimneys are from the laser survey. The river front is from two photographs taken across the water,
// and the side towards the path is from one taken from the path. The north end is drawn to match, as a guess.
PAINT = "maroon-paint";
WHITE = "cream-paint";
GREY = "slate";
BROWN = "brown-clay-tile";

// A bar on a wall, drawn on stand(): from [along, height] to [along, height].
module timber(a, b, wide = 0.15, proud = 0.05) material(PAINT) let (d = b - a, long = norm(d)) translate([a[0], 0, a[1]]) rotate([0, -atan2(d[1], d[0]), 0]) box([-wide / 2, -proud, -wide / 2], [long + wide / 2, 0.06, wide / 2]);
module uprights(from, to, low, high, count) for (i = [0 : count]) timber([from + (to - from) * i / count, low], [from + (to - from) * i / count, high]);
module bargeboards(wide, eaves, rise, out = 0.35, deep = 0.22) material(PAINT) {
  for (s = [-1, 1]) hull() { translate([s * (wide / 2 + 0.3), 0, eaves - 0.3 * rise / (wide / 2)]) box([-0.02, -out - 0.03, -deep], [0.02, -out + 0.03, 0.06]); translate([0, 0, eaves + rise]) box([-0.02, -out - 0.03, -deep - 0.04], [0.02, -out + 0.03, 0.06]); }
  translate([0, 0, eaves + rise]) box([-0.05, -out - 0.06, -0.75], [0.05, -out + 0.04, 0.2]);
}
module window(wide, high, sill, lights, rows = 1, frame = PAINT) translate([0, 0, sill]) {
  material("shadow") box([-wide / 2, -0.03, 0], [wide / 2, 0.05, high]);
  material("lead") let (n = round(high / 0.26), m = lights * 2) { for (i = [1 : n - 1]) box([-wide / 2, -0.04, i * high / n - 0.012], [wide / 2, 0, i * high / n + 0.012]); for (i = [0 : m - 1]) translate([-wide / 2 + (i + 0.5) * wide / m, 0, 0]) box([-0.012, -0.04, 0], [0.012, 0, high]); }
  material(frame) { for (i = [0 : lights]) translate([-wide / 2 + i * wide / lights, 0, 0]) box([-0.05, -0.08, -0.05], [0.05, 0.05, high + 0.05]); for (i = [0 : rows]) translate([0, 0, i * high / rows]) box([-wide / 2 - 0.05, -0.09, -0.06], [wide / 2 + 0.05, 0.05, 0.06]); }
}
// The jagged edge of brick round a window in a white wall.
module brick_edge(wide, low, high) material("brick") { box([-wide / 2 - 0.12, -0.02, low], [wide / 2 + 0.12, 0.03, high]); for (s = [-1, 1], z = [low : 0.2 : high - 0.1]) translate([s * (wide / 2 + 0.12), 0, z]) box([-0.09, -0.02, 0], [0.09, 0.03, 0.1]); }
module stack(at, low, top, wide = 0.42) translate(at) { material("brick") { box([-0.62, -0.62, low], [0.62, 0.62, 7.2]); hull() { box([-0.62, -0.62, 7.19], [0.62, 0.62, 7.2]); box([-0.45, -0.45, 7.5], [0.45, 0.45, 7.55]); } rotate(45) { box([-wide, -wide, 7.4], [wide, wide, top - 0.05]); box([-wide - 0.07, -wide - 0.07, 7.7], [wide + 0.07, wide + 0.07, 7.85]); for (i = [0 : 2]) box([-wide - 0.05 - i * 0.05, -wide - 0.05 - i * 0.05, top - 0.75 + i * 0.13], [wide + 0.05 + i * 0.05, wide + 0.05 + i * 0.05, top - 0.6 + i * 0.13]); box([-wide - 0.12, -wide - 0.12, top - 0.36], [wide + 0.12, wide + 0.12, top - 0.12]); } } material("shadow") rotate(45) box([-0.25, -0.25, top - 0.1], [0.25, 0.25, top - 0.03]); }

// The north range, whose gable leans out over the lawn.
house([-8.7, 4.15], [2.5, 9.65], 4, 7.75, WHITE, BROWN, along = "x", overhang = 0.35, base = 2.65);
material(WHITE) box([-8.35, 4.45, -1.3], [2.5, 9.4, 2.7]);
stand([-8.35, 9.4], [-8.35, 4.45]) translate([2.48, 0, 0]) {
  material("brick") box([-1.55, -0.06, 0.05], [1.45, 0.1, 2.66]);
  translate([0, -0.05, 0]) window(2.4, 1.65, 0.8, 4, 2);
  for (x = [-1.05, 1.05]) material(PAINT) translate([x * 2.2, -0.3, 0]) hull() { box([-0.08, 0, 2.6], [0.08, 0.4, 2.7]); box([-0.08, 0.3, 1.9], [0.08, 0.4, 2]); }
}
stand([-8.7, 9.65], [-8.7, 4.15]) {
  timber([0, 2.72], [5.5, 2.72], 0.24, 0.12);
  timber([0, 3.62], [5.5, 3.62], 0.18, 0.08);
  timber([0.75, 4.95], [4.75, 4.95], 0.2, 0.1);
  uprights(0.1, 1.5, 2.8, 3.6, 3); uprights(4, 5.4, 2.8, 3.6, 3);
  uprights(0.55, 1.45, 3.65, 4.9, 2); uprights(4.05, 4.95, 3.65, 4.9, 2);
  // Braces, and a diamond in the middle.
  for (s = [-1, 1]) { timber([2.75 + s * 2.1, 3.55], [2.75 + s * 1.55, 2.85], 0.17); timber([2.75 + s * 1.2, 3.55], [2.75 + s * 0.6, 2.85], 0.17); timber([2.75 + s * 2.15, 3.75], [2.75 + s * 1.6, 4.7], 0.16); }
  for (s = [-1, 1], t = [-1, 1]) timber([2.75 + s * 0.3, 3.18], [2.75, 3.18 + t * 0.3], 0.13);
  translate([2.75, -0.12, 0]) window(2.45, 1.08, 3.75, 5);
  translate([2.75, 0, 0]) bargeboards(5.5, 4, 3.75);
}
// The middle, with a dormer, over a porch that is cut back into the front.
house([-6.1, 0.2], [1.1, 4.3], 3.5, 6, WHITE, GREY, along = "y", overhang = 0.2, base = 2.5);
material("brick") box([-4.6, 0.2, 0], [1.1, 4.3, 2.55]);
material("brick") box([-6.1, 1.35, 0], [-5.9, 4.3, 0.75]);
stand([-6.1, 4.3], [-6.1, 0.2]) {
  timber([0, 2.55], [4.1, 2.55], 0.24, 0.1);
  for (x = [0.35, 2.95]) timber([x, 0], [x, 2.5], 0.16);
  timber([0.35, 0.8], [2.95, 0.8], 0.14);
  material("white-paint") for (i = [0 : 13]) translate([0.55 + i * 0.18, -0.02, 0.85]) box([-0.03, 0, 0], [0.03, 0.05, 0.35]);
  timber([0.35, 1.25], [2.95, 1.25], 0.08);
}
stand([-4.6, 4.3], [-4.6, 0.2]) { translate([1.6, 0, 0]) window(1.7, 1.1, 1, 3, 1); translate([3.4, 0, 0]) material("door") box([-0.4, -0.04, 0], [0.4, 0.05, 2]); }
house([-6.35, 1.15], [-3.4, 2.95], 3.75, 5.2, WHITE, GREY, along = "x", overhang = 0.25, base = 2.7);
stand([-6.35, 2.95], [-6.35, 1.15]) translate([0.9, 0, 0]) { window(0.75, 0.62, 3.5, 2); bargeboards(1.8, 3.75, 1.45, 0.25, 0.14); }
// The gable with red tiles, timber and a big window.
house([-8.5, -4.45], [-4, 0.35], 3.5, 6.6, WHITE, GREY, along = "x", overhang = 0.35, base = -1.3);
stand([-8.5, 0.35], [-8.5, -4.45]) translate([2.4, 0, 0]) {
  brick_edge(2.4, 1.15, 3.1);
  window(2.36, 1.9, 1.2, 4, 2);
  timber([-2.4, 3.2], [2.4, 3.2], 0.18, 0.08);
  timber([-1.35, 4.65], [1.35, 4.65], 0.18, 0.08);
  for (i = [-5 : 5]) let (x = i * 0.4, top = min(4.65, 6.5 - abs(x) * 1.28)) if (top > 3.35) timber([x, 3.25], [x, top], 0.17);
  material("clay-tile") rotate([90, 0, 0]) translate([0, 0, 0.01]) linear_extrude(0.04) polygon([[-1.3, 4.7], [1.3, 4.7], [0, 6.35]]);
  bargeboards(4.8, 3.5, 3.1);
}
// The long hall to the south, with an open porch of timber at its end.
house([-7.9, -13], [-0.7, 0], 3.7, 7.1, WHITE, GREY, along = "y", overhang = 0.35, base = 3.2);
material(WHITE) { box([-7.7, -7.9, -1.3], [-0.9, 0, 3.3]); box([-5, -13, -1.3], [-0.9, -7.8, 3.3]); }
stand([-7.7, 0], [-7.7, -7.9]) translate([5.3, 0, 0]) {
  // A pointed door with leaded glass.
  material("ashlar") rotate([90, 0, 0]) linear_extrude(0.05) polygon(concat([[-0.68, -0.3], [0.68, -0.3], [0.68, 1.9]], [for (a = [10 : 10 : 50]) [-0.68 + 1.36 * cos(a * 1.2), 1.9 + 1.36 * sin(a * 1.2)]], [[0, 3.05]], [for (a = [50 : -10 : 10]) [0.68 - 1.36 * cos(a * 1.2), 1.9 + 1.36 * sin(a * 1.2)]], [[-0.68, 1.9]]));
  material("shadow") rotate([90, 0, 0]) translate([0, 0, 0.04]) linear_extrude(0.03) polygon(concat([[-0.52, 0.9], [0.52, 0.9], [0.52, 1.85]], [for (a = [10 : 10 : 50]) [-0.52 + 1.04 * cos(a * 1.2), 1.85 + 1.04 * sin(a * 1.2)]], [[0, 2.75]], [for (a = [50 : -10 : 10]) [0.52 - 1.04 * cos(a * 1.2), 1.85 + 1.04 * sin(a * 1.2)]], [[-0.52, 1.85]]));
  material(PAINT) box([-0.52, -0.08, -0.1], [0.52, 0, 0.95]);
  material("lead") for (s = [-1, 1], k = [0 : 4]) hull() { translate([-s * 0.45, -0.08, 1.05 + k * 0.3]) box([-0.012, 0, -0.012], [0.012, 0.02, 0.012]); translate([s * 0.45, -0.08, min(1.55 + k * 0.3, 2.3)]) box([-0.012, 0, -0.012], [0.012, 0.02, 0.012]); }
}
material(PAINT) {
  for (y = [-8, -10.4, -12.85]) { box([-7.8, y - 0.1, -0.6], [-7.6, y + 0.1, 3.3]); for (s = [-1, 1]) if ((y < -8.5 || s < 0) && (y > -12 || s > 0)) hull() { translate([-7.7, y, 2.3]) box([-0.07, -0.05, 0], [0.07, 0.05, 0.1]); translate([-7.7, y + s * 0.8, 3.15]) box([-0.07, -0.05, 0], [0.07, 0.05, 0.1]); } }
  box([-7.85, -13, 3.15], [-7.55, -7.9, 3.4]);
  for (i = [0 : 24]) translate([-7.75, -12.9 + i * 0.2, 3.4]) box([-0.03, -0.03, 0], [0.03, 0.03, 0.28]);
  for (x = [-5.1]) box([x - 0.1, -12.95, -0.6], [x + 0.1, -12.75, 3.3]);
}
material("paving") box([-7.8, -13, -1.3], [-4.9, -7.8, 0]);
stand([-5, -7.9], [-5, -13]) { translate([1.6, 0, 0]) window(1.4, 1.5, 0.9, 3, 2); translate([3.8, 0, 0]) material("door") box([-0.5, -0.04, 0], [0.5, 0.05, 2.1]); }
stand([-7.9, -13], [-0.7, -13]) translate([3.6, 0, 0]) { for (i = [-3 : 3]) timber([i * 0.8, 3.75], [i * 0.8, 6.9 - abs(i) * 0.76], 0.15); timber([-3.6, 3.7], [3.6, 3.7], 0.2, 0.08); bargeboards(7.2, 3.7, 3.4); }
// The ranges at the back, towards the hill.
house([-2, -4.9], [4.4, -0.1], 3.2, 6.6, WHITE, GREY, along = "x", overhang = 0.35, base = -0.5);
// A covered stair climbs outside the hall to a landing under a pointed roof of eight sides.
LANDING = [-0.15, -8.6];
translate([LANDING[0], LANDING[1], 0]) {
  translate([0, 0, 4.45]) { material(GREY) turned([[1.72, 0], [1.72, 0.06], [1.12, 0.95], [0.05, 3.1], [0, 3.1]], 8); material("lead") for (i = [0 : 7]) rotate(i * 45) hull() { translate([1.12, 0, 0.97]) sphere(r = 0.04, $fn = 5); translate([0.05, 0, 3.1]) sphere(r = 0.04, $fn = 5); } }
  // The weathercock.
  material("black-iron") { translate([0, 0, 7.4]) cylinder(r = 0.025, h = 1.05, $fn = 5); for (a = [0, 90]) rotate(a) box([-0.28, -0.012, 7.85], [0.28, 0.012, 7.88]); translate([0, 0, 8.45]) rotate([90, 0, 30]) linear_extrude(0.03, center = true) polygon([[-0.24, 0.06], [-0.3, 0.28], [-0.16, 0.2], [-0.05, 0.12], [0.08, 0.2], [0.1, 0.36], [0.18, 0.38], [0.24, 0.3], [0.18, 0.26], [0.16, 0.08], [0.05, -0.04], [-0.12, -0.04]]); }
  material(PAINT) {
    for (a = [-67.5 : 45 : 67.5]) rotate(a) { box([1.3, -0.08, -1], [1.46, 0.08, 4.5]); }
    for (a = [-45 : 45 : 45]) rotate(a) { box([1.22, -0.56, 4.3], [1.34, 0.56, 4.5]); box([1.24, -0.56, 3.0], [1.32, 0.56, 3.1]); box([1.2, -0.56, 2.15], [1.34, 0.56, 2.35]); for (k = [-2 : 2]) translate([1.28, k * 0.2, 2.3]) turned([[0.03, 0], [0.05, 0.25], [0.025, 0.5], [0.04, 0.75]], 6); }
  }
  material(WHITE) translate([0, 0, 2.05]) rotate(22.5) cylinder(r = 1.3, h = 0.15, $fn = 8);
  material(WHITE) box([-1.6, -1.45, -0.5], [-0.5, 1.45, 4.5]);
}
// The stair, its sloping roof and its rail.
module slope(x, wide, from, to, deep) hull() { translate([x, from[0], from[1]]) box([0, -0.05, -deep], [wide, 0.05, 0]); translate([x, to[0], to[1]]) box([0, -0.05, -deep], [wide, 0.05, 0]); }
material(GREY) slope(-0.9, 2.15, [-7.4, 4.75], [-4.7, 2.75], 0.09);
material(PAINT) { slope(1, 0.16, [-7.4, 4.62], [-4.75, 2.65], 0.22); slope(1, 0.1, [-7.4, 3.05], [-4.9, 1.05], 0.1); slope(1, 0.14, [-7.4, 2.35], [-4.9, 0.2], 0.24); for (y = [-6.35, -5.1]) box([0.98, y - 0.09, -0.5], [1.16, y + 0.09, 4.62 - (y + 7.4) * 0.745]); for (k = [0 : 10]) let (y = -7.25 + k * 0.215) box([1.03, y - 0.025, 2.2 - (y + 7.4) * 0.86], [1.08, y + 0.025, 3.0 - (y + 7.4) * 0.8]); }
material("timber") for (k = [0 : 11]) box([-0.8, -7.3 + k * 0.2, 2.05 - k * 0.18], [1.02, -7.08 + k * 0.2, 2.12 - k * 0.18]);
lean_to([2.5, 4.4], [4.3, 10.3], 3.2, 4.2, "brick", GREY, up = "-x", base = -0.5);
module stroke(p, w = 0.035) for (i = [0 : len(p) - 2]) hull() for (q = [p[i], p[i + 1]]) translate(q) circle(w, $fn = 5);
// The gable towards the path, with the date 1859 round a monogram in iron, dark timber, and tall windows between piers of brick and flint.
stand([4.4, -4.9], [4.4, -0.1]) translate([2.4, 0, 0]) {
  brick_edge(0.8, -0.3, 2.95); translate([-1.1, 0, 0]) brick_edge(0.72, -0.3, 2.95);
  translate([-1.1, -0.02, 0]) window(0.7, 2.7, 0.1, 2, 1);
  translate([0.05, -0.02, 0]) window(0.9, 2.1, 0.1, 3, 1);
  material("dark-timber") { box([-0.45, -0.06, 2.3], [0.55, 0, 2.9]); }
  material("dark-timber") {
    for (z = [3.05, 4.65]) box([z < 4 ? -2.5 : -1.3, -0.12, z - 0.12], [z < 4 ? 2.5 : 1.3, 0.05, z + 0.12]);
    for (x = [-1.75, -1.3, -0.85, 0.85, 1.2, 1.5, 1.8]) box([x - 0.08, -0.1, 3.1], [x + 0.08, 0.05, min(4.65, 6.5 - abs(x) * 1.36)]);
  }
  // Four curved pieces that meet round a diamond.
  material("dark-timber") translate([0, 0, 3.86]) for (a = [0, 1], b = [-1, 1], c = [-1, 1]) scale([b, 1, c]) { hull() { translate([0.42, 0, 0]) sphere(r = 0.09, $fn = 6); translate([0.22, 0, 0.24]) sphere(r = 0.09, $fn = 6); } hull() { translate([0.22, 0, 0.24]) sphere(r = 0.09, $fn = 6); translate([0, 0, 0.42]) sphere(r = 0.09, $fn = 6); } hull() { translate([0.42, 0, 0]) sphere(r = 0.09, $fn = 6); translate([0.82, 0, 0]) sphere(r = 0.09, $fn = 6); } hull() { translate([0, 0, 0.42]) sphere(r = 0.09, $fn = 6); translate([0, 0, 0.72]) sphere(r = 0.09, $fn = 6); } }
  material("black-iron") translate([0, -0.05, 5]) rotate([90, 0, 0]) linear_extrude(0.03) {
    stroke([[-0.62, 0], [-0.62, 0.24]]);
    for (z = [0.05, 0.18]) translate([-0.42, z]) difference() { circle(0.085, $fn = 8); circle(0.035, $fn = 6); }
    stroke([[0.2, 0.38], [0.08, 0.46], [-0.08, 0.36], [-0.04, 0.16], [0.12, 0.02], [0.14, -0.14], [0, -0.24], [-0.16, -0.16]], 0.04);
    stroke([[-0.72, 0.1], [0.78, 0.1]], 0.025);
    stroke([[0.52, 0.24], [0.4, 0.24], [0.4, 0.13], [0.5, 0.12], [0.51, 0.03], [0.4, 0]]);
    translate([0.65, 0.17]) difference() { circle(0.09, $fn = 8); circle(0.035, $fn = 6); }
    stroke([[0.72, 0.17], [0.66, 0]]);
  }
  bargeboards(4.8, 3.2, 3.4, 0.35);
}
// The long leaded window beside it.
stand([-0.4, -4.9], [4.4, -4.9]) translate([2.75, 0, 0]) { brick_edge(2.7, 0.55, 2.35); window(2.6, 1.6, 0.65, 6, 1); }
// The fence along the path.
material("timber") { for (i = [-90 : 112]) let (y = -8.4 + i * 0.16) box([5.55, y - 0.045, -0.3], [5.6, y + 0.045, 1.12]); for (z = [0.25, 0.85]) box([5.6, -22.85, z], [5.66, 9.6, z + 0.08]); for (i = [-5 : 7]) box([5.6, -8.4 + i * 2.55, -0.4], [5.7, -8.28 + i * 2.55, 1.05]); }
stand([2.5, 9.4], [-8.35, 9.4]) for (x = [2, 5.4, 8.6]) translate([x, 0, 0]) window(1.2, 1.2, 1, 3);
stand([-0.9, -13], [-0.9, -10.1]) translate([1.5, 0, 0]) window(1.2, 1.2, 1, 3);
// Three tall brick chimneys, the first with two stacks.
stack([-4.7, 4.75, 0], 3, 11.1); stack([-4.1, 4.2, 0], 3, 11.05, 0.36);
stack([-3.4, 0.3, 0], 4, 10.65, 0.36);
stack([3, 4.1, 0], 0, 10.1, 0.33);
// The brick outhouse, and the wall that joins it to the cottage.
house([-6.9, 12.6], [-3.8, 17.4], 2, 3.5, "brick", BROWN, along = "y", overhang = 0.1, base = -1.3);
material("brick") { box([-6.6, 9.3, -1.3], [-6.3, 12.7, 2.2]); box([-6.95, 17.2, -1.3], [-3.75, 17.5, 2.1]); hull() { box([-6.95, 17.2, 2.1], [-3.75, 17.5, 2.15]); box([-5.45, 17.2, 3.75], [-5.25, 17.5, 3.8]); } }
material("brick") box([-6.65, 9.3, 2.2], [-6.25, 12.7, 2.28]);
// The low edge of the level ground in front, brick steps down the bank, and the edge of the lawn at the river.
material("weathered-concrete") box([-9.55, -9.5, -1.2], [-9.4, 9.8, -0.36]);
material("dark-rubble") for (i = [0 : 8]) box([-9.6 - (i + 1) * 0.42, 0.1, -3], [-9.5 - i * 0.42, 1.9, -0.5 - i * 0.185]);
EDGE = [[-17.9, -7.5], [-18.4, -4], [-18.5, 5], [-18.4, 20], [-17.8, 30]];
material("dark-rubble") for (i = [0 : 3]) hull() for (p = [EDGE[i], EDGE[i + 1]]) translate([p[0], p[1], -4]) cylinder(r = 0.22, h = 1.28, $fn = 8);

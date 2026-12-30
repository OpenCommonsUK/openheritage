use <openheritage-1.scad>

// Stone steps for getting out of a boat. The river is towards minus x, and zero is a hand's breadth above the ordinary level of the water. The
// place and the heights are from the laser survey and the official list. The shape is from a photograph taken from a boat.
STONE = "weathered-stone";
WORN = "ragstone";       // where the river and the weather have greyed it
TOP = 1.95;
RISERS = 11;
FLOOR = 0.36;            // the landing at the foot of the steps
START = 0.2;             // where the steps begin
TREAD = 0.34;
HEAD = START + RISERS * TREAD;
NARROW = 1.5;            // half the width of the steps

// Three broad, shallow steps rise from the water to the landing. The lowest is green at its edge.
material("wet-rock") box([-2.75, -4.6, -1.2], [START, 4.6, -0.24]);
material(WORN) { box([-2.7, -4.55, -1], [START, 4.55, -0.13]); box([-2.25, -4.2, -1], [START, 4.2, 0.03]); box([-1.85, -3.9, -1], [START, 3.9, 0.2]); }
material(STONE) {
  box([-1.45, -3.2, -1], [START + 0.2, 3.2, FLOOR]);
  for (i = [0 : RISERS - 1]) let (half = NARROW - 0.02 * i) box([START + i * TREAD, -half, -0.5], [HEAD + 0.4, half, FLOOR + (i + 1) * (TOP - FLOOR) / RISERS]);
}
material("pale-gravel") box([HEAD, -2.4, 0], [HEAD + 3.6, 3.4, TOP]);
// Balustrades: posts between a plinth and a rail that follow points [x, y, height of the foot].
module baluster(high) turned([[0.09, 0], [0.09, 0.06], [0.05, 0.1], [0.12, high * 0.32], [0.05, high * 0.75], [0.09, high * 0.92], [0.09, high]], 8);
module balustrade(points, tall = 0.85, down = 0.55) {
  for (i = [0 : len(points) - 2]) let (a = points[i], b = points[i + 1]) for (r = [[-down, 0.16, 0.19, WORN], [tall - 0.15, tall, 0.2, STONE]]) material(r[3]) hull() for (p = [a, b]) translate([p[0], p[1], p[2] + r[0]]) cylinder(r = r[2], h = r[1] - r[0], $fn = 8);
  material(STONE) for (i = [1 : 2 : len(points) - 2]) let (p = points[i]) translate([p[0], p[1], p[2] + 0.12]) baluster(tall - 0.24);
}
module block(x, y, low, top, long, wide = 0.24, over = 0.06) translate([x, y, 0]) material(STONE) { box([-long / 2, -wide, low], [long / 2, wide, top]); box([-long / 2 - over, -wide - over, top - 0.02], [long / 2 + over, wide + over, top + 0.1]); }
// A figure carved in low relief on a panel, simplified.
module relief(high) material("carved-stone") { translate([0, 0, high * 0.8]) sphere(r = 0.07, $fn = 8); hull() { translate([0, 0, high * 0.68]) scale([1, 0.6, 1]) sphere(r = 0.1, $fn = 8); translate([0.02, 0, high * 0.42]) scale([1, 0.6, 1]) sphere(r = 0.09, $fn = 8); } for (s = [-1, 1]) { hull() { translate([s * 0.05, 0, high * 0.42]) sphere(r = 0.05, $fn = 6); translate([s * 0.09, 0, high * 0.12]) sphere(r = 0.035, $fn = 6); } hull() { translate([s * 0.08, 0, high * 0.7]) sphere(r = 0.035, $fn = 6); translate([s * 0.17, 0, high * 0.55]) sphere(r = 0.03, $fn = 6); } } }
// A scroll of stone, seen from the river: a back that sweeps down from the pier and curls up at its foot.
module great_scroll() rotate([90, 0, 90]) {
  back = [for (k = [0 : 10]) let (t = k / 10) [0.05 + 0.75 * t * t + 0.1 * t, 0.98 - 0.62 * sin(90 * t)]];
  linear_extrude(0.34, center = true) polygon(concat([[-0.05, 0], [-0.05, 1]], back, [[1.05, 0.1], [0.9, 0]]));
  translate([0.95, 0.36]) linear_extrude(0.44, center = true) circle(r = 0.36, $fn = 24);
  translate([0.1, 0.98]) linear_extrude(0.42, center = true) circle(r = 0.17, $fn = 16);
}
module curl_line(side) translate([side * 0.24, 0.95, 0.36]) rotate([90, 0, 90]) linear_extrude(0.03, center = true) for (i = [0 : 21]) hull() for (j = [i, i + 1]) let (a = 150 - j * 28, r = 0.33 * (1 - 0.8 * j / 22)) translate([r * cos(a), r * sin(a)]) circle(r = 0.028, $fn = 6);
for (s = [-1, 1]) scale([1, s, 1]) {
  // From the steps the balustrade sweeps out in a quarter circle to a carved pier and a scroll beside the water.
  curve = [for (k = [0 : 14]) let (a = 180 + 90 + (-k) * 90 / 14, t = k / 14) [1.05 + 2 * cos(a), 3.72 + 2 * sin(a), FLOOR + 0.42 * (1 - t) * (1 - t)]];
  balustrade(curve);
  translate([-0.95, 3.98, 0]) { block(0, 0, -0.4, FLOOR + 0.9, 0.52, 0.26); translate([-0.27, 0, FLOOR - 0.02]) rotate(-90) relief(0.9); material(WORN) translate([0, 0.3, FLOOR - 0.42]) great_scroll(); for (side = [-1, 1]) material("carved-stone") translate([0, 0.3, FLOOR - 0.42]) curl_line(side); }
  // Beside the steps the wall climbs in three great blocks, each with its own coping, to the piers at the top.
  for (b = [[1.5, 1.35, 1.02], [2.4, 1.92, 0.9], [3.25, 2.5, 0.9]]) block(b[0], NARROW + 0.22, -0.4, b[1], b[2]);
  block(HEAD + 0.2, NARROW + 0.22, 0, TOP + 1.05, 0.62, 0.3);
}
// North of the steps the terrace has a level balustrade with carved piers, and another curves behind the landing to a pier with a squat urn.
level = [for (k = [0 : 12]) [HEAD + 0.35 + 0.02 * k, 2.1 + k * 0.29, TOP + 0.25]];
balustrade(level, down = 1.6);
for (y = [3.4, 5.75]) { block(HEAD + 0.45, y, 0, TOP + 1.15, 0.6, 0.36); translate([HEAD + 0.13, y, TOP + 0.2]) rotate(-90) relief(0.9); }
rear = [for (k = [0 : 12]) let (t = k / 12) [HEAD + 0.5 + 1.75 * sin(90 * t), 1.75 - 2.1 * t, TOP + 0.22 * (1 - t) * (1 - t)]];
balustrade(rear);
translate([HEAD + 2.35, -0.72, 0]) {
  block(0, 0, 0, TOP + 1, 0.62, 0.34);
  translate([-0.32, 0, TOP]) rotate(-90) relief(0.95);
  translate([0, 0, TOP + 1.1]) material(STONE) turned([[0.34, 0], [0.36, 0.06], [0.22, 0.1], [0.42, 0.2], [0.53, 0.36], [0.5, 0.52], [0.34, 0.62], [0.32, 0.68], [0.44, 0.74], [0.44, 0.82], [0.36, 0.83], [0, 0.78]], 24);
}
for (s = [-1, 1]) scale([1, s, 1]) {
  // The pale blue pole for boats, and a short post.
  translate([-3.6, s < 0 ? 5 : 4.8, 0]) {
    material("sky-blue-paint") translate([0, 0, -1.5]) cylinder(r = 0.1, h = 5.2, $fn = 20);
    material("white-paint") translate([0, 0, 3.4]) cylinder(r = 0.105, h = 0.3, $fn = 20);
    material("sky-blue-paint") translate([0, 0, 3.68]) turned([[0.15, 0], [0.15, 0.06], [0.03, 0.27], [0, 0.31]], 16);
  }
  material("silvered-timber") translate([-3.2, 2.6, -1]) cylinder(r = 0.08, h = 1.65, $fn = 12);
  material("white-paint") translate([-3.2, 2.6, 0.65]) cylinder(r = 0.085, h = 0.12, $fn = 12);
}

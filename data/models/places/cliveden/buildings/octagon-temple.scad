use <openheritage-1.scad>

// The eight-sided temple, first a garden room and now the Astors' chapel and tomb. It stands on the edge of the slope,
// with its lower floor showing on the side towards the river, which is minus x. Sizes are from the laser survey.
// The rest is from photographs of the side towards the lawn, which is plus x, and of the slope below on the other side.
RADIUS = 3.45;           // to the corners
EAVES = 4.75;
DOME = 2.55;             // the dome alone, without the ball
DEEP = -4.6;
WALL = "render";
FLAT = RADIUS * cos(22.5);  // to the middle of a side

module eight(radius, low, high) translate([0, 0, low]) rotate(22.5) cylinder(r = radius, h = high - low, $fn = 8);
module on_side(i) rotate(i * 45) translate([0, -FLAT, 0]) children();

RED = "brick";
FLOOR = -0.75;           // where the red brick of the lower floor ends

// The upper floor is pale stone, with a tall window in each of the three sides towards the river.
openings() {
  material(WALL) eight(RADIUS, FLOOR, EAVES - 0.3);
  for (i = [5, 6, 7]) on_side(i) translate([0, 0, 0.35]) opening("flat", 1.05, 3, fill = "shadow", ring = WALL);
}
for (i = [5, 6, 7]) on_side(i) {
  material("lead") { for (k = [1 : 9]) box([-0.52, 0.04, 0.35 + k * 0.3 - 0.012], [0.52, 0.09, 0.35 + k * 0.3 + 0.012]); for (x = [-0.26, 0, 0.26]) box([x - 0.012, 0.04, 0.35], [x + 0.012, 0.09, 3.35]); }
  material("black-iron") { box([-0.03, 0, 0.35], [0.03, 0.09, 3.35]); for (z = [1.4, 2.4]) box([-0.52, 0, z - 0.03], [0.52, 0.09, z + 0.03]); }
  material(WALL) {
    // A plain frame, and a shelf on top that keeps the rain off.
    for (x = [-0.72, 0.72]) box([x - 0.12, -0.08, 0.25], [x + 0.12, 0.05, 3.5]);
    box([-0.84, -0.08, 3.36], [0.84, 0.05, 3.6]);
    box([-0.9, -0.14, 3.72], [0.9, 0.05, 3.8]);
    box([-0.98, -0.27, 3.8], [0.98, 0.05, 3.9]);
  }
  // A little curved balcony of iron.
  material("black-iron") {
    N = 12;
    for (z = [0.22, 0.32, 1.15, 1.24], k = [0 : N - 1]) let (a = 180 + k * 180 / N, c = 180 + (k + 1) * 180 / N) bar([0.8 * cos(a), 0.55 * sin(a), z], [0.8 * cos(c), 0.55 * sin(c), z], 0.03);
    for (k = [0 : 20]) let (a = 180 + k * 9) translate([0.8 * cos(a), 0.55 * sin(a), 0]) box([-0.009, -0.009, 0.22], [0.009, 0.009, 1.24]);
  }
  material("lead") hull() for (k = [0 : 6]) let (a = 180 + k * 30) translate([0.76 * cos(a), 0.52 * sin(a), 0.2]) box([-0.02, -0.02, 0], [0.02, 0.02, 0.04]);
}
// The lower floor is red brick, cut to look like great blocks, with a round arch in the middle.
module courses(from, to, low, high) for (i = [0 : round((high - low) / 0.52) - 1]) material(RED) box([from, -0.05, low + i * 0.52], [to, 0.05, low + i * 0.52 + 0.44]);
openings() {
  material(RED) eight(RADIUS + 0.12, DEEP, FLOOR + 0.01);
  on_side(6) translate([0, -0.12, -4.1]) opening("round", 1.15, 2.6, fill = "shadow", ring = "garden-brick", depth = 0.4, sides = RED);
}
for (i = [5, 7]) on_side(i) translate([0, -0.11, 0]) courses(-1.33, 1.33, -4.1, FLOOR);
on_side(6) translate([0, -0.11, 0]) { courses(-1.33, -0.85, -4.1, FLOOR); courses(0.85, 1.33, -4.1, FLOOR); for (a = [-60 : 24 : 60]) if (abs(a) > 1) material(RED) translate([0, 0, -2.1]) rotate([0, a, 0]) box([-0.09, -0.07, 0.6], [0.09, 0.05, 1.05]); material(WALL) hull() { box([-0.09, -0.12, -1.55], [0.09, 0.05, -1.5]); box([-0.17, -0.12, -0.76], [0.17, 0.05, -0.74]); } }
material(WALL) eight(RADIUS + 0.17, FLOOR - 0.03, FLOOR + 0.12);
material(WALL) {
  eight(RADIUS + 0.16, -0.5, 0.35);           // the foot
  for (i = [1 : 3]) on_side(i) box([-1.36, -0.1, 0.95], [1.36, 0.05, 1.1]);  // a thin moulding
  eight(RADIUS + 0.12, EAVES - 0.62, EAVES - 0.45);
  eight(RADIUS + 0.22, EAVES - 0.46, EAVES - 0.28);
  eight(RADIUS + 0.48, EAVES - 0.2, EAVES);
  eight(RADIUS + 0.4, EAVES - 0.29, EAVES - 0.19);
  for (i = [0 : 7], x = [-5 : 5]) on_side(i) translate([x * 0.27, 0, 0]) box([-0.07, -0.33, EAVES - 0.4], [0.07, 0.05, EAVES - 0.27]);
}
// The black tablet on the side that people walk up to.
on_side(2) { material("black-iron") box([-0.62, -0.06, 1.9], [0.62, 0.02, 2.62]); material("bronze") box([-0.55, -0.07, 1.97], [0.55, 0, 2.55]); }
// A dark metal dome of eight curved sides, with a rib up each corner.
STEPS = 7;
function across(k) = (RADIUS - 0.05) * cos(k * 84 / STEPS);
function up(k) = EAVES + 0.42 + DOME * sin(k * 84 / STEPS) / sin(84);
material("lead") eight(RADIUS + 0.18, EAVES - 0.02, EAVES + 0.2);
material("carved-dark-stone") {
  eight(RADIUS + 0.02, EAVES + 0.19, EAVES + 0.43);
  for (k = [0 : STEPS - 1]) translate([0, 0, up(k)]) rotate(22.5) cylinder(r1 = across(k), r2 = across(k + 1), h = up(k + 1) - up(k) + 0.001, $fn = 8);
  for (i = [0 : 15], k = [0 : STEPS - 1]) let (half = i % 2 == 0 ? 1 : cos(22.5), w = i % 2 == 0 ? 0.13 : 0.05) rotate(22.5 + i * 22.5) hull() for (j = [k, k + 1]) translate([across(j) * half, 0, up(j)]) box([-0.08, -w / 2, -0.03], [0.05, w / 2, 0.03]);
  translate([0, 0, up(STEPS) - 0.05]) { turned([[0.3, 0], [0.16, 0.15], [0.2, 0.42], [0.1, 0.5], [0.1, 0.62]], sides = 8); translate([0, 0, 0.95]) sphere(r = 0.36, $fn = 18); }
}
// A chimney rises behind the dome.
material(WALL) { box([-3.1, 1.25, EAVES - 0.3], [-2.5, 2.05, 7.1]); box([-3.2, 1.15, 7.05], [-2.4, 2.15, 7.3]); }
// The terrace on the side of the lawn stands on brick walls with a stone edge, and has three steps down.
difference() {
  union() { material(RED) box([-2.45, -4.95, DEEP], [6.2, 3.95, -0.75]); material("stone") box([-2.6, -5.1, -0.76], [6.2, 4.1, -0.5]); }
  eight(RADIUS - 0.3, DEEP - 1, 1);
}
stand([-2.45, 3.95], [-2.45, 2.7]) courses(0, 1.25, -4.1, -0.8);
stand([6.2, 3.95], [-2.45, 3.95]) courses(4.2, 8.65, -4.1, -0.8);
stand([-2.45, -2.7], [-2.45, -4.95]) courses(0, 2.25, -4.1, -0.8);
stand([-2.45, -4.95], [6.2, -4.95]) courses(0, 4.4, -4.1, -0.8);
// A round window in the brick, with long wedges of brick round it.
stand([6.2, 3.95], [-2.45, 3.95]) translate([7.3, -0.07, -2.5]) { material("shadow") rotate([90, 0, 0]) scale([0.8, 1, 1]) cylinder(r = 0.52, h = 0.03, $fn = 20); for (a = [0 : 22.5 : 340]) material("garden-brick") rotate([0, a, 0]) box([-0.08, -0.03, 0.5], [0.08, 0.04, 1]); }
material("paving") { box([2.6, -2, -0.6], [5, 2, 0]); for (i = [1 : 3]) box([2.6, -1.5, -0.7], [5 + i * 0.35, 1.5, -i * 0.15]); }
// Clipped box beside the steps and round the paving.
material("hedge") for (s = [-1, 1]) { box([5.05, min(s * 1.75, s * 2.5), -0.7], [7.6, max(s * 1.75, s * 2.5), 0.35]); box([2.9, min(s * 2.1, s * 2.7), -0.7], [5.1, max(s * 2.1, s * 2.7), 0.45]); }
// A stone bench on scrolled legs.
material(WALL) translate([4.05, 0, 0]) { box([-0.25, -0.95, 0.42], [0.25, 0.95, 0.52]); for (y = [-0.7, 0.7]) hull() { box([-0.2, y - 0.08, 0], [0.2, y + 0.08, 0.05]); box([-0.12, y - 0.06, 0.4], [0.18, y + 0.06, 0.43]); } }
// A vase on a pedestal at each side.
for (y = [-4.6, 3.6]) translate([4.6, y, -0.55]) material(WALL) {
  box([-0.45, -0.45, 0], [0.45, 0.45, 0.85]); box([-0.55, -0.55, 0.84], [0.55, 0.55, 1]);
  translate([0, 0, 1]) turned([[0.26, 0], [0.11, 0.12], [0.12, 0.24], [0.36, 0.42], [0.46, 0.68], [0.44, 0.92], [0.3, 1.08], [0.22, 1.14], [0.28, 1.22], [0.1, 1.36], [0, 1.5]], sides = 20);
}
// The iron railing at the edge of the drop.
module railing(from, to) translate([from[0], from[1], 0]) rotate(atan2(to[1] - from[1], to[0] - from[0])) material("black-iron") let (long = norm(to - from)) {
  box([0, -0.025, 0.95], [long, 0.025, 1]); box([0, -0.02, 0.08], [long, 0.02, 0.12]);
  for (i = [0 : round(long / 0.16)]) translate([i * long / round(long / 0.16), 0, 0]) box([-0.01, -0.01, -0.5], [0.01, 0.01, 1.05]);
}
translate([0, 0, -0.5]) { railing([-2.5, -5], [3.9, -5]); railing([-2.5, 4], [2.6, 4]); railing([-2.5, -5], [-2.5, -3.2]); railing([-2.5, 4], [-2.5, 3.2]); }
// The curved stair from the terrace down to the path below.
STAIR = [[4.4, 4.1], [4.3, 5.2], [3.7, 6.2], [2.7, 6.8], [1.4, 7]];
STEPS_DOWN = 20;
function along(t) = let (k = min(floor(t * 4), 3), f = t * 4 - k) STAIR[k] + (STAIR[k + 1] - STAIR[k]) * f;
for (i = [0 : STEPS_DOWN - 1]) let (a = along(i / STEPS_DOWN), b = along((i + 1) / STEPS_DOWN), d = (b - a) / norm(b - a), n = [-d[1], d[0]], z = -0.5 - (i + 1) * 0.17) {
  material("stone") hull() for (p = [a, b], s = [-0.75, 0.75]) translate([p[0] + n[0] * s, p[1] + n[1] * s, -4.8]) box([-0.02, -0.02, 0], [0.02, 0.02, z + 4.8]);
  for (s = [-0.7, 0.7]) translate([(a[0] + b[0]) / 2 + n[0] * s, (a[1] + b[1]) / 2 + n[1] * s, z]) material("black-iron") for (k = [-0.5, 0.5]) translate([d[0] * k * 0.16, d[1] * k * 0.16, 0]) box([-0.01, -0.01, 0], [0.01, 0.01, 0.95]);
  material("black-iron") for (s = [-0.7, 0.7]) bar([a[0] + n[0] * s, a[1] + n[1] * s, z + 1.03], [b[0] + n[0] * s, b[1] + n[1] * s, z + 0.86], 0.045);
}

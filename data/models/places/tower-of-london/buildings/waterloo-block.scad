use <openheritage-1.scad>
// The model is turned so that x runs along the south front, from its middle. Zero is the ground at the front. Sizes are from
// the laser survey, and windows, strings and corbels from photographs of the south front. The back is a guess.

// A window with stone round it and between its lights: so many beside each other, and so many above each other
module window(wide, high, many = 2, rows = 2, kind = "flat", hood = false, cusp = false) {
  w = (wide - 0.14 * (many - 1)) / many;
  h = (high - 0.16 * (rows - 1)) / rows;
  material("pale-golden-stone") {
    slab(0.05, 0.08) if (kind == "flat") translate([-wide / 2 - 0.26, -0.26]) square([wide + 0.52, high + 0.52]); else arch(kind, wide + 0.52, high + 0.3);
    box([-wide / 2 - 0.32, -0.18, -0.3], [wide / 2 + 0.32, 0, -0.12]);
    if (hood) for (i = [0 : 4]) box([-wide / 2 - 0.2 + i * (wide + 0.2) / 4, -0.26, high + 0.2], [-wide / 2 + i * (wide + 0.2) / 4, 0, high + 0.42]);
    if (hood) box([-wide / 2 - 0.3, -0.3, high + 0.42], [wide / 2 + 0.3, 0, high + 0.58]);
  }
  material("leaded-panes") slab(0.02, 0.1) intersection() {
    if (kind == "flat") translate([-wide / 2, 0]) square([wide, high]); else arch(kind, wide, high);
    for (i = [0 : many - 1], j = [0 : rows - 1]) translate([-wide / 2 + i * (w + 0.14), j * (h + 0.16)]) if (cusp && j == rows - 1) translate([w / 2, 0]) arch("pointed", w, h, w * 0.6); else square([w, h]);
  }
}
module face(x, y, z, turn = 0) translate([x, y, z]) rotate(turn) children();

W = -41.6; E = 41.6; S = -8.6; N = 9.6;
WALLS = "golden-rubble";
PARAPET = 15.8;
ROWS = [[1.1, 2.5], [5.7, 2.4], [10.2, 2.2]];   // the sill and height of the windows on each floor
SOUTH = [[-34.4, -8.6], [9, 34.8]];             // the two stretches of the south front between its towers
function corners(a, b) = [a, [b[0], a[1]], b, [a[0], b[1]]];
module string(z, high = 0.25, proud = 0.14) material("pale-golden-stone") box([W - proud, S - proud, z], [E + proud, N + proud, z + high]);

material(WALLS) {
  box([W, S, -0.6], [E, N, 14.3]);
  battlements([[W, S], [E, S], [E, N], [W, N]], 0.5, 14.2, PARAPET - 0.7, PARAPET, 3, 0.7, closed = true);
}
string(13.7); string(0.4, 0.2);
for (side = SOUTH, i = [0 : 7]) translate([side[0] + (i + 0.5) * (side[1] - side[0]) / 8, S, 0]) {
  for (r = ROWS) face(0, 0, r[0]) window(1.35, r[1], hood = r[0] > 9, cusp = true);
  material("pale-golden-stone") for (x = [-1.1, 1.1]) box([x - 0.14, -0.05, 0.6], [x + 0.14, 0, 13.7]);  // the upright bands beside them
}
for (i = [0 : 20], r = ROWS) if (i < 8 || i > 11) face(E - (i + 0.5) * (E - W) / 21, N, r[0], 180) window(1.6, r[1]);

// The slate roof behind the battlements, with its chimneys
material("slate") translate([W + 0.6, 0, 14]) rotate([90, 0, 90]) linear_extrude(E - W - 1.2) polygon([[S + 1.2, 0], [N - 1.2, 0], [0.8, 4.2]]);
for (x = [-32, -10.6, 11, 32.2]) translate([x, 0.9, 13]) material("stone") { translate([-0.8, -2.3, 0]) cube([1.6, 4.6, 5.9]); translate([-0.95, -2.45, 5.6]) cube([1.9, 4.9, 0.3]); }
material("clay-pot") for (x = [-32, -10.6, 11, 32.2], y = [-1.6 : 0.8 : 1.6]) translate([x, 0.9 + y, 18.8]) cylinder(r = 0.16, h = 0.9, $fn = 8);

// The towers at the two ends of the front, with a parapet that stands out on corbels, and a stone bay two floors high
for (t = [[[-44.7, -11.4], [-35.0, -1.6]], [[35.2, -11.4], [44.9, -1.4]]]) let (a = t[0], b = t[1], m = (a[0] + b[0]) / 2) {
  material(WALLS) translate([0, 0, -0.6]) linear_extrude(18) polygon(corners(a, b));
  tower(corners(a - [0.5, 0.5], b + [0.5, 0.5]), 17.2, 18.8, 19.4, 20.25, WALLS, merlon = 2.2, gap = 0.8);
  material("pale-golden-stone") {
    for (i = [0 : 12], y = [a[1] - 0.45, b[1]]) translate([a[0] + 0.2 + i * (b[0] - a[0] - 0.8) / 12, y, 16.4]) cube([0.4, 0.45, 0.9]);
    for (i = [0 : 12], x = [a[0] - 0.45, b[0]]) translate([x, a[1] + 0.2 + i * (b[1] - a[1] - 0.8) / 12, 16.4]) cube([0.45, 0.4, 0.9]);
    for (x = [a[0], b[0]]) box([x - 0.35, a[1] - 0.06, 0], [x + 0.35, a[1] + 0.35, 16.4]);
    box([a[0] - 0.1, a[1] - 0.1, 4.5], [b[0] + 0.1, b[1] + 0.1, 4.75]);
    hull() { box([m - 2.2, a[1] - 1, 5.2], [m + 2.2, a[1], 5.5]); box([m - 1.4, a[1] - 0.1, 4], [m + 1.4, a[1], 4.1]); }
    box([m - 2.2, a[1] - 1, 5.2], [m + 2.2, a[1], 12.9]);
    hull() { box([m - 2.4, a[1] - 1.2, 12.9], [m + 2.4, a[1], 13.1]); box([m - 2, a[1] - 0.1, 14], [m + 2, a[1], 14.1]); }
  }
  for (r = [[6, 2.6], [9.9, 2.4]]) face(m, a[1] - 1, r[0]) window(3.4, r[1], 4, cusp = true);
  face(m, a[1], 1.1) window(2.4, 2.5, 3);
  for (z = [1.1, 5.9, 10], q = [[a[0], -90], [b[0], 90]]) face(q[0], (a[1] + b[1]) / 2, z, q[1]) window(1, 2.4, 1);
  for (x = [m - 3, m + 3]) face(x, a[1], 14.3) window(0.6, 1.5, 1, 1);
}

// The gatehouse in the middle: two eight-sided turrets with the entrance to the Crown Jewels between them
for (x = [-5.4, 5.8]) translate([x, -8, 0]) {
  tower([for (a = [22.5 : 45 : 360]) 3.1 * [cos(a), sin(a)]], -0.6, 19.6, 19.7, 19.8, WALLS, merlon = 3, gap = 0.01, thick = 0.4);
  tower([for (a = [22.5 : 45 : 360]) 3.35 * [cos(a), sin(a)]], 19.7, 20.8, 21.7, 22.7, WALLS, merlon = 1.6, gap = 0.95, thick = 0.4);
  material("pale-golden-stone") for (z = [0.5, 5.6, 13.4, 18.6]) translate([0, 0, z]) rotate(22.5) cylinder(r = 3.3, h = 0.22, $fn = 8);
  // the top stands out a little on corbels, over a ledge with carved heads
  material("golden-rubble") translate([0, 0, 19.7]) rotate(22.5) cylinder(r = 3.35, h = 1.2, $fn = 8);
  material("pale-golden-stone") { translate([0, 0, 19.45]) rotate(22.5) cylinder(r1 = 3.15, r2 = 3.5, h = 0.3, $fn = 8); for (a = [22.5 : 45 : 360]) rotate(a) translate([3.45, 0, 19.6]) cube(0.4, center = true);
    for (a = [22.5 : 45 : 360]) rotate(a) translate([3.03, -0.2, -0.6]) cube([0.12, 0.4, 20]); }
  for (a = [-45, 0, 45]) rotate(a) translate([0, -2.87, 0]) {
    face(0, 0, 1.6) window(0.75, 2.2, 1, 1, "pointed");
    if (a != 0) face(0, 0, 10.2) window(0.7, 1.8, 1, 1, "pointed"); else face(0, 0, 6.8) window(0.75, 2.2, 1, 1, "pointed");
    face(0, 0, 14.6) window(0.7, 1.7, 1, 1);
    face(0, 0, 17.7) window(0.16, 1.1, 1, 1);
  }
}
FRONT = -9.7;
openings() {
  material(WALLS) { box([-4.2, FRONT, -0.6], [4.4, -2, 17.1]); battlements([[-3.2, FRONT], [3.6, FRONT]], 0.45, 17, 17.7, 18.4, 1, 0.6); }
  translate([0.2, FRONT, 0]) opening("pointed", 3, 4.1, depth = 2.5, fill = "shadow", ring = "pale-golden-stone", ring_width = 0.5, rise = 1.1);
}
face(0.2, FRONT, -0.1) material("shadow") slab(0.02, 0.03) arch("pointed", 3, 4.2, 1.1);
// The blue lantern and two shields over the door
material("deep-blue-paint") translate([0.2, FRONT - 0.9, 5]) { cylinder(r1 = 0.16, r2 = 0.3, h = 0.5, $fn = 6); translate([0, 0, 0.5]) cylinder(r1 = 0.36, r2 = 0.03, h = 0.35, $fn = 6); box([-0.03, 0, 0.75], [0.03, 0.7, 0.81]); }
material("brick") for (x = [-1.3, 1.7]) face(x, FRONT, 4.9) slab(0.02, 0.06) polygon([[-0.22, 0.5], [-0.22, 0.2], [0, -0.05], [0.22, 0.2], [0.22, 0.5]]);
// One tall carved window over the door: two rows of leaded lights with a panel between them that bears the royal cipher
face(0.2, FRONT, 5.8) {
  material("pale-golden-stone") { slab(0.02, 0.1) translate([-1.95, -0.3]) square([3.9, 8.2]); for (x = [-1.95, 1.7]) box([x, -0.35, -0.3], [x + 0.25, 0, 7.9]); box([-2.1, -0.45, 7.8], [2.1, 0, 8.05]); box([-1.95, -0.4, -0.4], [1.95, 0, -0.15]);
    for (x = [-1.03, -0.09, 0.85]) box([x, -0.24, -0.1], [x + 0.17, -0.02, 7.7]); for (z = [3.1, 4.5]) box([-1.7, -0.26, z], [1.7, -0.02, z + 0.16]); }
  material("leaded-panes") slab(0.02, 0.14) for (x = [-1.33, -0.47, 0.47, 1.33], z = [0.1, 1.65, 4.85, 6.3]) translate([x, z]) arch("pointed", 0.72, 1.35, 0.4);
  material("deep-blue-paint") slab(0.02, 0.27) translate([-0.42, 3.35]) square([0.84, 1.05]);
  material("gilding") slab(0.02, 0.3) { translate([-0.2, 3.5]) square([0.4, 0.45]); translate([0, 4.12]) circle(r = 0.17, $fn = 10); }
}
// The mouldings of the entrance, one inside another
face(0.2, FRONT, 0) material("pale-golden-stone") { for (r = [[5.2, 5.1, 0.3], [4.5, 4.75, 0.18]]) slab(0.02, r[2]) difference() { arch("pointed", r[0], r[1], 1.5); translate([0, -0.1]) arch("pointed", r[0] - 0.5, r[1] - 0.25, 1.35); } }
for (x = [-1.8, 2.2]) face(x, FRONT, 15) window(0.6, 1.5, 1, 1, "pointed");
// The clock, in a box that stands out on brackets
translate([0.2, FRONT, 0]) {
  material("black-iron") {
    for (x = [-0.85, 0.65]) translate([x, 0, 0]) rotate([90, 0, 90]) linear_extrude(0.2) polygon([[0, 13.4], [0, 14.6], [-2, 14.6], [-2, 14.3], [-0.3, 13.4]]);
    box([-1.05, -2.6, 14.5], [1.05, -0.4, 14.75]);
  }
  material("weathered-lead") { box([-0.95, -2.45, 14.7], [0.95, -0.55, 16.7]); box([-1.08, -2.58, 16.65], [1.08, -0.42, 16.85]); }
  material("black-iron") for (x = [-0.4, 0.36], y = [-1.9, -1.1]) { box([x, y, 16.8], [x + 0.05, y + 0.05, 18]); box([-0.4, y, 17.95], [0.41, y + 0.05, 18]); }
  for (q = [[0, -2.45, 0], [-0.95, -1.5, -90], [0.95, -1.5, 90]]) face(q[0], q[1], 15.7, q[2]) scale([0.88, 1, 0.88]) { material("black-iron") slab(0.02, 0.04) circle(r = 0.92, $fn = 24); material("gilding") slab(0.02, 0.07) circle(r = 0.8, $fn = 24); clock_hands() { material("black-iron") clock_hand(0.42, 0.06, 0.05, out = 0.08); material("black-iron") clock_hand(0.6, 0.06, 0.05, out = 0.105); } }
}
material("lead") box([-1.4, -9, 13], [2.2, 10, 16.7]);

// The block at the back, with its two turrets
tower(corners([-6.2, 9], [6.2, 15.3]), -0.6, 16.6, 17.7, 18.5, WALLS, merlon = 1.1, gap = 0.7);
for (x = [-4.8, 4.8]) tower(corners([x - 1.7, 11.6], [x + 1.7, 15.4]), -0.6, 20.6, 21.3, 22, WALLS, merlon = 0.8, gap = 0.6, thick = 0.4);

// Sentry boxes
for (x = [-10.5, 15.5]) translate([x, -12.5, 0]) material("black-iron") { box([-0.5, 0.35, 0], [0.5, 0.5, 2.1]); for (s = [-0.5, 0.4]) box([s, -0.5, 0], [s + 0.1, 0.5, 2.1]); translate([0, 0, 2.1]) rotate(45) cylinder(r1 = 0.8, r2 = 0.05, h = 0.6, $fn = 4); }

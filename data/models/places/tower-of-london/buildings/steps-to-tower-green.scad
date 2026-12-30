use <openheritage-1.scad>
// The lane from the Bloody Tower, the wall that holds up Tower Green beside it, and the steps at its top. x is east and y is north.
// Heights are from the laser survey, and the look from photographs.
WALL = [[-5.3, -24.4], [-4.2, -15.3], [-2.7, -4], [-1.1, 6], [1.6, 23.6]];
TOP = [5.75, 5.85, 6.05, 6.35, 6.95]; // the top of the wall at each of those points
WALK = [4.45, 4.75, 5.05, 5.45, 5.8]; // and of the path behind it
SLOPE = [[-31, -0.1], [-24, 0.2], [-18, 0.7], [-12, 1.2], [-6, 1.7], [0, 2.2], [6, 2.65], [14, 3]]; // how far north, and how high the lane is there

material("pale-setts") intersection() {
  translate([0, 0, -4]) linear_extrude(12) polygon([[0.8, -26.4], [1.4, -29], [8.8, -30], [9.1, -28], [10.4, -18], [12.4, -5], [11.6, 4], [10.7, 15], [0.1, 15], [-1.1, 6], [-2.7, -4], [-4.2, -15.3], [-5.3, -24.4], [-4.2, -24.7]]);
  rotate([90, 0, 90]) translate([0, 0, -20]) linear_extrude(40) polygon(concat([[-40, -3]], SLOPE, [[25, -3]]));
}
// A grey stone path beside the wall
material("paving") for (i = [0 : 3]) intersection() {
  translate([0, 0, -4]) linear_extrude(12) polygon([WALL[i], WALL[i] + [2.6, -0.35], WALL[i + 1] + [2.6, -0.35], WALL[i + 1]]);
  rotate([90, 0, 90]) translate([0, 0, -20]) linear_extrude(40) polygon(concat([[-40, -3]], [for (p = SLOPE) p + [0, 0.3]], [[25, -3]]));
}

module slope(from, to, thick, low, high, base) let (long = norm(to - from)) translate([from[0], from[1], 0]) rotate(atan2(to[1] - from[1], to[0] - from[0])) rotate([90, 0, 0]) mirror([0, 0, 1]) linear_extrude(thick) polygon([[0, base], [long, base], [long, high], [0, low]]);
openings() {
  material("buff-ragstone") for (i = [0 : 3]) slope(WALL[i], WALL[i + 1], 0.55, TOP[i], TOP[i + 1], -2);
  // the little arched door to the steps inside the wall, and a square hole
  on([-3.95, -13.4], -8, 0.9) opening("round", 1.1, 2.3, depth = 0.5, fill = "dark-timber", sides = "stone", ring = "pale-golden-stone", ring_width = 0.3);
  on([-3, -6.2], -8, 2.6) opening("flat", 0.6, 0.7, depth = 0.4, sides = "stone");
}
material("caen-stone") for (i = [0 : 3]) let (side = [0.98, -0.15]) slope(WALL[i] + side * 0.12, WALL[i + 1] + side * 0.12, 0.8, TOP[i] + 0.22, TOP[i + 1] + 0.22, min(TOP[i], TOP[i + 1]) - 0.02);
material("paving") for (i = [0 : 3]) slope(WALL[i] - [0.4, 0], WALL[i + 1] - [0.4, 0], 2.6, WALK[i], WALK[i + 1], -2);
// A flat pier in the wall where it steps up
material("pale-golden-stone") translate([WALL[3][0], WALL[3][1], 0]) box([-0.5, -0.4, 0], [0.2, 0.4, 7]);

// Two flights of steps, with a landing between them
FROM = 0.7; TO = 10.7;
module flight(south, north, low, high) let (many = round((high - low) / 0.155)) for (i = [0 : many - 1]) box([FROM, south + (north - south) * i / many, -2], [TO, north + 0.3, low + (high - low) * (i + 1) / many]);
material("paving") { flight(14, 17, 2.85, 4.3); box([FROM, 17, -2], [TO, 19.5, 4.3]); flight(19.5, 22.6, 4.3, 5.85); }
material("pale-setts") box([FROM - 2, 22.6, 2], [TO + 1, 26, 5.86]);
// The low walls beside the steps, with square piers and sloping stone caps
module pier(x, y, base, top) { material("pale-golden-stone") { box([x - 0.5, y - 0.5, base], [x + 0.5, y + 0.5, top]); translate([x, y, top]) { box([-0.62, -0.62, 0], [0.62, 0.62, 0.15]); translate([0, 0, 0.15]) rotate(45) cylinder(r1 = 0.85, r2 = 0.12, h = 0.35, $fn = 4); } } }
module side(x) {
  slopes = [[13.6, 4], [17, 5.4], [19.6, 5.5], [22.6, 7]];
  for (i = [0 : 2]) { material("buff-ragstone") slope([x, slopes[i][0]], [x, slopes[i + 1][0]], 0.5, slopes[i][1], slopes[i + 1][1], -1);
    material("pale-golden-stone") slope([x + 0.08, slopes[i][0]], [x + 0.08, slopes[i + 1][0]], 0.66, slopes[i][1] + 0.16, slopes[i + 1][1] + 0.16, min(slopes[i][1], slopes[i + 1][1]) - 0.02); }
  pier(x - 0.25, 13.4, 2, 4.1); pier(x - 0.25, 23, 4, 7.1);
  lamp(x - 0.25, 23, 7.6); lamp(x - 0.25, 13.4, 4.6);
}
side(TO + 0.25);
pier(1.4, 23.6, 4, 7.1); lamp(1.4, 23.6, 7.6);
// Blue lamp posts
module lamp(x, y, z) translate([x, y, z]) {
  material("deep-blue-paint") { cylinder(r = 0.12, h = 0.5, $fn = 8); cylinder(r = 0.06, h = 2.6, $fn = 8); translate([0, 0, 2.55]) cylinder(r1 = 0.08, r2 = 0.24, h = 0.12, $fn = 6); translate([0, 0, 3.2]) cylinder(r1 = 0.36, r2 = 0.08, h = 0.25, $fn = 6); translate([0, 0, 3.4]) cylinder(r = 0.05, h = 0.25, $fn = 6); }
  material("glass") translate([0, 0, 2.67]) cylinder(r1 = 0.24, r2 = 0.34, h = 0.53, $fn = 6);
}
// Handrails down the steps
module rail(points) material("black-iron") { for (i = [0 : len(points) - 2]) hull() for (p = [points[i], points[i + 1]]) translate(p) sphere(0.035, $fn = 6); for (p = points) translate(p - [0, 0, 0.95]) cylinder(r = 0.03, h = 0.95, $fn = 6); }
for (x = [FROM + 0.9, TO - 0.3]) rail([[x, 13.8, 3.85], [x, 17, 5.25], [x, 19.5, 5.25], [x, 22.8, 6.8]]);
// The low railing beside the grass on the east
G = [[11.1, -3.5], [10.4, 4], [9.6, 13]];
material("black-iron") for (i = [0, 1]) let (a = G[i], b = G[i + 1], h = [1.9, 2.4, 2.85]) { for (z = [0.2, 1]) hull() for (q = [[a, h[i]], [b, h[i + 1]]]) translate([q[0][0], q[0][1], q[1] + z]) cube(0.05, center = true);
  for (k = [0 : 0.04 : 1]) let (p = a + (b - a) * k) translate([p[0], p[1], h[i] + (h[i + 1] - h[i]) * k - 0.1]) cylinder(r = 0.02, h = 1.15, $fn = 4); }
// Benches by the wall
for (y = [-20.5, -16.6]) translate([-3.6, y, 0.75 + (y + 21) * 0.08]) rotate(8) material("dark-timber") { box([0, -0.9, 0.38], [0.5, 0.9, 0.45]); box([0, -0.9, 0.45], [0.06, 0.9, 0.9]); for (s = [-0.85, 0.79]) box([0, s, -0.3], [0.5, s + 0.06, 0.6]); }

module on(point, facing, z) translate([point[0], point[1], z]) rotate(facing + 90) children();

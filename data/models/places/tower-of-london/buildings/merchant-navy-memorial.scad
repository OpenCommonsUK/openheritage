use <openheritage-1.scad>
// x runs along the memorial and y back to the garden. Heights are from the laser survey, and the rest from photographs.

// Windows along each long side of an outline: rows of [sill, width, height, kind], with `step` between them
module fronts(outline, rows, step, least = 7) for (i = [0 : len(outline) - 1]) let (a = outline[i], b = outline[(i + 1) % len(outline)], long = norm(b - a), many = floor((long - 1) / step))
  if (long > least) stand(a, b) for (k = [0 : many - 1], r = rows) translate([long / 2 + (k - (many - 1) / 2) * step, 0, r[0]]) pane(r[1], r[2], r[3]);
module pane(wide, high, kind = "flat") {
  material("ashlar") { slab(0.02, 0.07) if (kind == "flat") translate([-wide / 2 - 0.18, -0.18]) square([wide + 0.36, high + 0.36]); else arch(kind, wide + 0.4, high + 0.2); }
  material("sash-window") slab(0.02, 0.1) arch(kind, wide, high);
}
module column(r, high, base = 0.5) { turned([[r * 1.35, 0], [r * 1.35, base * 0.5], [r, base], [r * 0.86, high - r * 2], [r * 1.3, high - r * 0.5], [r * 1.35, high]], sides = 14); }
module face(x, y, z, turn = 0) translate([x, y, z]) rotate(turn) children();

// Capital letters drawn with strokes, on a grid one wide and two high
LETTERS = [["A", [[0,0,.5,2],[.5,2,1,0],[.2,.7,.8,.7]]], ["B", [[0,0,0,2],[0,2,.8,1.8],[.8,1.8,.8,1.1],[.8,1.1,0,1],[.8,1,1,.3],[1,.3,0,0]]], ["C", [[1,1.7,.5,2],[.5,2,0,1.4],[0,1.4,0,.6],[0,.6,.5,0],[.5,0,1,.3]]], ["D", [[0,0,0,2],[0,2,.7,1.8],[.7,1.8,1,1],[1,1,.7,.2],[.7,.2,0,0]]],
  ["E", [[0,0,0,2],[0,2,.9,2],[0,1,.7,1],[0,0,.9,0]]], ["F", [[0,0,0,2],[0,2,.9,2],[0,1,.7,1]]], ["G", [[1,1.7,.5,2],[.5,2,0,1.4],[0,1.4,0,.6],[0,.6,.5,0],[.5,0,1,.3],[1,.3,1,.9],[1,.9,.6,.9]]], ["H", [[0,0,0,2],[1,0,1,2],[0,1,1,1]]], ["I", [[.5,0,.5,2]]], ["K", [[0,0,0,2],[0,.8,1,2],[.3,1.1,1,0]]], ["L", [[0,0,0,2],[0,0,.9,0]]],
  ["M", [[0,0,0,2],[0,2,.5,.6],[.5,.6,1,2],[1,2,1,0]]], ["N", [[0,0,0,2],[0,2,1,0],[1,0,1,2]]], ["O", [[.5,2,0,1.4],[0,1.4,0,.6],[0,.6,.5,0],[.5,0,1,.6],[1,.6,1,1.4],[1,1.4,.5,2]]], ["P", [[0,0,0,2],[0,2,.9,1.8],[.9,1.8,.9,1.1],[.9,1.1,0,.9]]], ["R", [[0,0,0,2],[0,2,.9,1.8],[.9,1.8,.9,1.1],[.9,1.1,0,1],[.4,1,1,0]]], ["S", [[1,1.7,.3,2],[.3,2,.1,1.3],[.1,1.3,.9,.8],[.9,.8,.7,0],[.7,0,0,.3]]],
  ["T", [[.5,0,.5,2],[0,2,1,2]]], ["U", [[0,2,0,.4],[0,.4,.5,0],[.5,0,1,.4],[1,.4,1,2]]], ["V", [[0,2,.5,0],[.5,0,1,2]]], ["W", [[0,2,.25,0],[.25,0,.5,1.4],[.5,1.4,.75,0],[.75,0,1,2]]], ["Y", [[0,2,.5,1],[1,2,.5,1],[.5,0,.5,1]]], ["-", [[.1,1,.9,1]]],
  ["1", [[.5,0,.5,2],[.2,1.6,.5,2]]], ["3", [[0,2,.9,1.7],[.9,1.7,.3,1.1],[.3,1.1,1,.5],[1,.5,0,0]]], ["4", [[.8,0,.8,2],[.8,2,0,.6],[0,.6,1,.6]]], ["5", [[.9,2,.1,2],[.1,2,.1,1.1],[.1,1.1,.9,1],[.9,1,.9,.1],[.9,.1,0,0]]], ["8", [[.1,0,.1,2],[.9,0,.9,2],[.1,0,.9,0],[.1,1.05,.9,1.05],[.1,2,.9,2]]], ["9", [[.9,1,.1,1],[.1,1,.1,2],[.1,2,.9,2],[.9,2,.9,0]]]];
module words(line, high, colour = "dark-bronze") let (k = high / 2, step = k * 1.5) material(colour) translate([-len(line) * step / 2, 0, 0]) for (i = [0 : len(line) - 1]) let (at = search([line[i]], LETTERS)[0]) if (is_num(at))
  for (s = LETTERS[at][1]) let (long = norm([s[2] - s[0], s[3] - s[1]]) * k) translate([i * step + s[0] * k, 0, s[1] * k]) rotate([0, -atan2(s[3] - s[1], s[2] - s[0]), 0]) translate([0, -0.016, -high * 0.06]) cube([long, 0.012, high * 0.12]);

STONE = "caen-stone";
// A plain round column, a little thinner at the top, under a flat cushion and a square block
module doric() { turned([[0.31, 0], [0.31, 2.2], [0.27, 4], [0.26, 4.12], [0.3, 4.16], [0.27, 4.2], [0.4, 4.42], [0.4, 4.46]], sides = 24); translate([-0.42, -0.42, 4.44]) cube([0.84, 0.84, 0.18]); }
module lintel(z, high, out) material(STONE) box([-9.4 - out, -3.3 - out, z], [9.4 + out, 3.3 + out, z + high]);
material(STONE) { box([-10.2, -4.1, -0.8], [10.2, 4.1, 0.15]); box([-9.8, -3.7, 0.1], [9.8, 3.7, 0.4]); }
// The passage: a solid block at each end, and rows of columns between them
material(STONE) { for (s = [-1, 1]) box([s < 0 ? -9.4 : 6.8, -3.3, 0.3], [s < 0 ? -6.8 : 9.4, 3.3, 4.9]);
  for (x = [-3.4, 3.4]) box([x - 1.3, -3.3, 0.3], [x + 1.3, 3.3, 4.9]);
  for (y = [-2.95, 2.95], x = [-5.75, -1.05, 1.05, 5.75]) translate([x, y, 0.3]) doric(); }
// Bronze panels with the names
material("dark-bronze") { for (y = [-3.36, 3.3], x = [-9.1, 7]) box([x, y, 0.9], [x + 2.1, y + 0.06, 4.4]); for (y = [-3.36, 3.3], x = [-4.4, 2.4]) box([x, y, 0.9], [x + 2, y + 0.06, 4.4]); }
lintel(4.9, 0.7, 0.05); lintel(5.6, 0.75, 0); lintel(6.3, 0.35, 0.35);
material(STONE) {
  box([-7.6, -3, 6.6], [7.6, 3, 7]);
  box([-6.4, -2.7, 7], [6.4, 2.7, 7.12]);
  box([-4.8, -2.95, 7], [4.8, 2.95, 8.2]);
  box([-3, -2.98, 7], [3, 2.98, 8.75]);
  box([-2.75, -3, 7], [2.75, 3, 9]);
  // the smooth low dome on top
  translate([0, 0, 9]) rotate([90, 0, 0]) translate([0, 0, -2.6]) linear_extrude(5.2) intersection() { translate([0, -5.1]) circle(r = 5.62, $fn = 90); translate([-2.6, -0.1]) square([5.2, 2]); }
}
// On both sides: the words, a wreath at each end of them with hanging leaves, and green stains under the bronze
for (side = [0, 180]) rotate(side) {
  for (w = [[8.72, "1914 - 1918"], [8.5, "TO THE GLORY OF GOD"], [8.28, "AND TO THE HONOUR OF"], [8.06, "TWELVE THOUSAND"], [7.84, "OF THE MERCHANT NAVY"], [7.62, "AND FISHING FLEETS"], [7.4, "WHO HAVE NO GRAVE BUT THE SEA"]]) translate([0, -3, w[0]]) words(w[1], 0.15);
  for (x = [-3.8, 3.8]) translate([x, -3.03, 7.74]) scale([1.35, 1, 1.25]) material("dark-bronze") {
    rotate([90, 0, 0]) rotate_extrude($fn = 20) translate([0.36, 0]) circle(r = 0.08, $fn = 6);
    if (x < 0) { box([-0.16, -0.08, -0.12], [0.16, 0, 0.02]); for (a = [-0.13, 0, 0.13]) translate([a, -0.04, 0.08]) sphere(0.06, $fn = 6); } else { box([-0.03, -0.07, -0.3], [0.03, 0, 0.2]); box([-0.1, -0.07, 0.1], [0.1, 0, 0.15]); }
    // the hanging leaves on each side, which reach higher towards the words
    let (q = [for (i = [0 : 10]) let (u = -1 + i / 5) [u * 0.78, 0, -0.44 + pow(abs(u), 2.2) * 0.8 + (u * x < 0 ? max(0, abs(u) - 0.6) * 0.7 : 0)]]) for (i = [0 : 9]) hull() { translate(q[i]) sphere(0.07, $fn = 5); translate(q[i + 1]) sphere(0.07, $fn = 5); }
    // bunches of leaves along them, and round the wreath
    for (i = [0 : 17]) let (u = -0.95 + i * 0.112) translate([u * 0.78, -0.04, -0.44 + pow(abs(u), 2.2) * 0.8 + (u * x < 0 ? max(0, abs(u) - 0.6) * 0.7 : 0)]) rotate([0, u * 70 + (i % 2) * 80 - 40, 0]) scale([1, 0.5, 0.4]) sphere(0.13, $fn = 5);
    for (a = [0 : 30 : 330]) translate([0.36 * cos(a), -0.05, 0.36 * sin(a)]) rotate([0, -a - 50, 0]) scale([1, 0.5, 0.4]) sphere(0.12, $fn = 5);
    for (u = [-0.78, 0.78]) box([u - 0.06, -0.07, u * x < 0 ? -0.15 : -0.35], [u + 0.06, 0, u * x < 0 ? 0.65 : 0.4]);
  }
  material("green-lead") for (x = [-4.7, 2.8]) translate([x, -3.012, 6.86]) cube([1.9, 0.02, 0.14]);
  // the band of carved rings, and the row of blocks under the cornice
  material("carved-stone") for (x = [-9 : 0.82 : 9.1]) translate([x, -3.3, 5.95]) rotate([90, 0, 0]) difference() { cylinder(r = 0.27, h = 0.05, $fn = 12); translate([0, 0, -0.02]) cylinder(r = 0.2, h = 0.1, $fn = 12); }
  material(STONE) for (x = [-9.4 : 0.3 : 9.3]) translate([x, -3.55, 6.14]) cube([0.16, 0.3, 0.16]);
}

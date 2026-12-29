use <openheritage-1.scad>
// x is east and y is north. The outline is from OpenStreetMap, the heights from the laser survey, and the river front from a photograph.

// Windows along each long side of an outline: rows of [sill, width, height, kind], with `step` between them
module fronts(outline, rows, step, least = 7) for (i = [0 : len(outline) - 1]) let (a = outline[i], b = outline[(i + 1) % len(outline)], long = norm(b - a), many = floor((long - 1) / step))
  if (long > least) stand(a, b) for (k = [0 : many - 1], r = rows) translate([long / 2 + (k - (many - 1) / 2) * step, 0, r[0]]) pane(r[1], r[2], r[3]);
module pane(wide, high, kind = "flat") {
  material("ashlar") { slab(0.02, 0.07) if (kind == "flat") translate([-wide / 2 - 0.18, -0.18]) square([wide + 0.36, high + 0.36]); else arch(kind, wide + 0.4, high + 0.2); }
  material("sash-window") slab(0.02, 0.1) arch(kind, wide, high);
}
module column(r, high, base = 0.5) { turned([[r * 1.35, 0], [r * 1.35, base * 0.5], [r, base], [r * 0.86, high - r * 2], [r * 1.3, high - r * 0.5], [r * 1.35, high]], sides = 14); }
module face(x, y, z, turn = 0) translate([x, y, z]) rotate(turn) children();

module sash(wide = 1.1, high = 2, kind = "flat") {
  material("white-paint") { slab(0.02, 0.06) if (kind == "flat") translate([-wide / 2 - 0.1, -0.08]) square([wide + 0.2, high + 0.18]); else arch(kind, wide + 0.2, high + 0.1); box([-wide / 2 - 0.16, -0.14, -0.14], [wide / 2 + 0.16, 0, 0]); }
  material("sash-window") slab(0.02, 0.09) arch(kind, wide, high);
}

OUTLINE = [[26.31, -1.46], [14.65, 3.94], [15.22, 6.32], [12.31, 7.4], [11.37, 5.32], [4.01, 8.33], [-3.04, 9.48], [-5.76, 3.45], [-6.86, 3.8], [-4.93, 11.72], [-9, 12.43], [-9.36, 10.48], [-15.24, 11.45], [-17.1, 11.76], [-19.89, -5.35], [-18.2, -6], [8.94, -16.53], [18.19, -21.29]];
BASE = -4;
OLD = [[-19.9, -5.3], [-7, -10.3], [-4.6, 11.1], [-9, 12.4], [-9.4, 10.5], [-17.1, 11.8]];   // the brick end by the bridge
NEW = [[-7, -10.3], [8.9, -16.5], [18.2, -21.3], [26.3, -1.5], [14.6, 3.9], [11.4, 5.3], [-3, 9.5], [-5.8, 3.5]];   // glass and white steel on the brick walls below
RIVER = [[26.3, -1.5], [14.6, 3.9], [11.4, 5.3], [-3, 9.5]];
BRICK = 11.2;     // the top of the brick walls all round
OLD_TOP = 21;
NEW_TOP = 21.3;

material("yellow-brick") { translate([0, 0, -4]) linear_extrude(4 + BRICK) polygon(OUTLINE); translate([0, 0, BRICK]) linear_extrude(OLD_TOP - BRICK) polygon(OLD); }
// The river wall under it, dark and wet, with an opening and steps at the end by the bridge
material("damp-ragstone") translate([0, 0, BASE]) linear_extrude(3.9) offset(delta = 0.12) polygon(OUTLINE);
material("ashlar") { for (z = [4.2, 9.6]) translate([0, 0, z]) linear_extrude(0.25) offset(delta = 0.12) polygon(OUTLINE); translate([0, 0, BRICK]) linear_extrude(0.5) offset(delta = 0.3) polygon(OUTLINE); }
material("ashlar") for (z = [19.6, OLD_TOP]) translate([0, 0, z]) linear_extrude(0.3) offset(delta = 0.18) polygon(OLD);

// An arched window in white frames, and one of the round blue plates that hold the walls together
module lattice(wide, high) { material("white-paint") slab(0.02, 0.06) arch("segmental", wide + 0.3, high + 0.15, 0.7); material("sash-window") slab(0.02, 0.09) arch("segmental", wide, high, 0.65); }
module plate() material("deep-blue-paint") rotate([90, 0, 0]) cylinder(r = 0.36, h = 0.12, $fn = 10);
module low(long) let (many = max(1, floor(long / 3.6))) for (k = [0 : many - 1]) translate([(k + 0.5) * long / many, 0, 0]) {
  translate([0, 0, 0.4]) lattice(1.6, 2.6);
  translate([0, 0, 4.9]) lattice(1.7, 4.2);
  if (k > 0) for (z = [3.6, 6.6, 9.1, 10.5], x = [-0.75, 0.75]) translate([-long / many / 2 + x, 0, z]) plate();
}
module high(long) let (many = max(1, floor(long / 4))) for (k = [0 : many - 1]) translate([(k + 0.5) * long / many, 0, 0]) {
  for (x = [-0.55, 0.55], z = [[12, 1.4], [17.4, 1.7]]) translate([x, 0, z[0]]) lattice(0.65, z[1]);
  material("white-paint") translate([0, 0, 15.4]) rotate([90, 0, 0]) cylinder(r = 0.75, h = 0.06, $fn = 16);
  material("shadow") translate([0, 0, 15.4]) rotate([90, 0, 0]) cylinder(r = 0.6, h = 0.1, $fn = 16);
}
for (i = [0 : len(OUTLINE) - 1]) let (a = OUTLINE[i], b = OUTLINE[(i + 1) % len(OUTLINE)], long = norm(b - a)) if (long > 3) stand(a, b) low(long);
for (i = [0, 2, 4, 5]) let (a = OLD[i], b = OLD[(i + 1) % len(OLD)], long = norm(b - a)) if (long > 3) stand(a, b) high(long);

// The new storeys: glass behind a grid of white steel, and two more set back under a flat roof
material("glass") translate([0, 0, BRICK]) linear_extrude(NEW_TOP - BRICK) offset(delta = -0.4) polygon(NEW);
material("shadow") translate([0, 0, BRICK]) linear_extrude(NEW_TOP - BRICK - 0.1) offset(delta = -1.4) polygon(NEW);
material("white-paint") {
  for (z = [BRICK + 0.4, 13.8, 16.5, 19.1, NEW_TOP - 0.3]) translate([0, 0, z]) linear_extrude(0.28) difference() { offset(delta = 0) polygon(NEW); offset(delta = -0.6) polygon(NEW); }
  for (i = [0 : len(NEW) - 1]) let (a = NEW[i], b = NEW[(i + 1) % len(NEW)], long = norm(b - a), many = round(long / 1.5)) stand(a, b) for (k = [0 : many - 1]) translate([k * long / many, 0, BRICK]) cube([k % 3 == 0 ? 0.3 : 0.13, 0.4, NEW_TOP - BRICK]);
}
material("glass") translate([0, 0, NEW_TOP]) linear_extrude(2.6) offset(delta = -2) polygon(NEW);
material("cladding") { translate([0, 0, NEW_TOP]) linear_extrude(2.5) offset(delta = -2.4) polygon(NEW); translate([0, 0, NEW_TOP + 2.6]) linear_extrude(0.3) offset(delta = -1.6) polygon(NEW); }

// The white storeys on the brick end: a bay over the river, a tall block, and an eight-sided tower with a lead dome
module rail(from, to, z) material("deep-blue-paint") {
  box([from[0], from[1], z - 0.15], [to[0], to[1], z]);
  for (h = [0.5, 1.05]) difference() { box([from[0], from[1], z + h], [to[0], to[1], z + h + 0.07]); box([from[0] + 0.08, from[1] + 0.08, z + h - 1], [to[0] - 0.08, to[1] - 0.08, z + h + 1]); }
  for (x = [from[0] : 0.6 : to[0]], y = [from[1], to[1] - 0.07]) box([x, y, z], [x + 0.07, y + 0.07, z + 1.1]);
  for (y = [from[1] : 0.6 : to[1]], x = [from[0], to[0] - 0.07]) box([x, y, z], [x + 0.07, y + 0.07, z + 1.1]);
}
translate([-9.6, 0, 0]) {   // the bay
  material("white-paint") { box([0, 5, 16], [4.8, 13.4, 24.6]); translate([0, 13.4, 24.5]) rotate([90, 0, 0]) linear_extrude(8.4) polygon([[0, 0], [4.8, 0], [2.4, 1.6]]); }
  material("deep-blue-paint") translate([0, 13.6, 24.5]) rotate([90, 0, 0]) linear_extrude(8.6) polygon([[-0.3, -0.2], [2.4, 1.6], [5.1, -0.2], [5.1, 0.05], [2.4, 1.9], [-0.3, 0.05]]);
  for (z = [17.2, 20, 22.8]) { translate([2.4, 13.4, z]) rotate(180) sash(1, 1.4); translate([0, 11, z]) rotate(-90) sash(0.8, 1.4); }
}
material("white-paint") {
  box([-17.4, -2.4, OLD_TOP], [-11, 5, 32.1]);
  box([-13, -6.4, OLD_TOP], [-4, 5, 29.2]);
  translate([-9.4, -1, 26]) cylinder(r = 3.5, h = 10.1, $fn = 8);
  box([-9.4, -6.2, 29], [-5, -3, 33.2]);
}
for (z = [22.4, 25.6, 28.8]) { translate([-14.6, 5, z]) rotate(180) sash(1, 1.5); for (y = [-0.6, 2.8]) translate([-17.4, y, z]) rotate(-90) sash(0.9, 1.5); }
for (a = [0 : 45 : 315]) translate([-9.4, -1, 0]) rotate(a) translate([0, -3.24, 33]) sash(1, 1.9);
rail([-19, -5.4], [-12, 7.2], 22.4);
rail([-12.6, -4.6], [-4.4, 6.2], 29.3);
rail([-13.6, -5], [-5.4, 3.4], 32.2);
material("lead") translate([-9.4, -1, 36]) turned([[3.8, 0], [3.7, 0.2], [3.3, 1.5], [2.4, 2.9], [1.1, 3.8], [0.4, 4.2], [0.3, 4.9]], sides = 8);
material("deep-blue-paint") { translate([-9.4, -1, 35.8]) cylinder(r = 3.85, h = 0.25, $fn = 8); translate([-9.4, -1, 40.8]) { sphere(0.45, $fn = 10); cylinder(r = 0.08, h = 3.8, $fn = 6); box([-0.9, -0.04, 2.1], [0.9, 0.04, 2.2]); box([-0.04, -0.9, 2.1], [0.04, 0.9, 2.2]); } }
// The tower of glass on the side towards the bridge
translate([-22.6, -1, 0]) {
  material("glass") { box([0, 0, 11.2], [4.2, 7.4, 24.6]); translate([0, 7.4, 24.6]) rotate([90, 0, 0]) linear_extrude(7.4) polygon([[0, 0], [4.2, 0], [2.1, 1.9]]); }
  material("cladding") { for (z = [11.1 : 2.7 : 25]) difference() { box([-0.06, -0.06, z], [4.2, 7.46, z + 0.18]); box([0.1, 0.1, z - 1], [4.1, 7.3, z + 1]); } for (y = [0 : 1.48 : 7.4]) box([-0.06, y - 0.05, 11.2], [0.06, y + 0.05, 24.7]); for (x = [0, 1.4, 2.8]) box([x - 0.05, 7.34, 11.2], [x + 0.05, 7.46, 24.7]); }
}

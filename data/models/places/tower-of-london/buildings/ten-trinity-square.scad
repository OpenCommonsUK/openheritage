use <openheritage-1.scad>
// The old headquarters of the Port of London Authority. x is east and y is north; FRONT is turned to face the corner. Heights are
// from the laser survey, and the front from one photograph. The other sides are plainer than they are.

// Windows along each long side of an outline: rows of [sill, width, height, kind], with `step` between them
module fronts(outline, rows, step, least = 7) for (i = [0 : len(outline) - 1]) let (a = outline[i], b = outline[(i + 1) % len(outline)], long = norm(b - a), many = floor((long - 1) / step))
  if (long > least) stand(a, b) for (k = [0 : many - 1], r = rows) translate([long / 2 + (k - (many - 1) / 2) * step, 0, r[0]]) pane(r[1], r[2], r[3]);
module pane(wide, high, kind = "flat") {
  material("ashlar") { slab(0.02, 0.07) if (kind == "flat") translate([-wide / 2 - 0.18, -0.18]) square([wide + 0.36, high + 0.36]); else arch(kind, wide + 0.4, high + 0.2); }
  material("sash-window") slab(0.02, 0.1) arch(kind, wide, high);
}
module column(r, high, base = 0.5) { turned([[r * 1.35, 0], [r * 1.35, base * 0.5], [r, base], [r * 0.86, high - r * 2], [r * 1.3, high - r * 0.5], [r * 1.35, high]], sides = 14); }
module face(x, y, z, turn = 0) translate([x, y, z]) rotate(turn) children();

OUTLINE = [[-8.97, -11.23], [-9.62, -10.54], [-12.11, -12.17], [-11.89, -13.99], [-20.65, -14.94], [-20.88, -13.3], [-51.04, -16.23], [-50.89, -17.75], [-54.83, -18.14], [-58.71, -18.58], [-59.51, -11.55], [-57.65, -11.33], [-64.52, 45.56], [-66.69, 45.35], [-67.59, 53.12], [-59.42, 54.19], [-59.12, 51.68], [-3.81, 59.83], [-4.03, 61.11], [4.62, 62.02], [5.66, 53.27], [4.04, 52.93], [7.45, 23.7], [9.24, 23.68], [10.28, 14.51], [8.36, 14.1], [7.82, 11.75], [8.53, 11.03]];
YARD = [[-39, 1.5], [-17, 4], [-16.5, 42.5], [-40.5, 41]];
UPPER = [[-54.5, -7], [-20, -3], [-10, 11], [-1, 14.5], [-3.8, 51], [-59.5, 47.5]];  // the storeys set back above the cornice
module ring(from, to, inset = 0) translate([0, 0, from]) linear_extrude(to - from) difference() { offset(delta = -inset) polygon(OUTLINE); polygon(YARD); }
module upper(from, to, inset = 0) translate([0, 0, from]) linear_extrude(to - from) difference() { offset(delta = -inset) polygon(UPPER); polygon(YARD); }
material("caen-stone") {
  difference() { ring(-1.5, 25.4); rotate(51.8) box([-16.6, -9, 2], [16.6, 6.2, 26]); }
  ring(5.2, 5.6, -0.25);
  ring(23.6, 24.6, -0.9);
  ring(19.6, 20, -0.2);
  upper(25.3, 32);
  translate([0, 0, -1.5]) linear_extrude(8.2) polygon(YARD);
}
material("lead") ring(25.3, 26, 1.2);
material("slate") { upper(32, 33.4, 1); upper(33.4, 34.6, 2); }
// Glass over each end of the yard, and the dome in the middle of it
material("glass") { translate([-39, 33, 28]) cube([22, 9, 0.3]); translate([-38, 2, 28]) cube([21, 6.5, 0.3]); }
material("lead") { translate([-28.5, 20.7, 10]) cylinder(r = 11, h = 7.6, $fn = 28); }
// Extra points along the corner keep these windows off the porch
CORNER = concat(OUTLINE, [for (f = [0.25, 0.5, 0.75]) OUTLINE[len(OUTLINE) - 1] * (1 - f) + OUTLINE[0] * f]);
fronts(CORNER, [[0.8, 1.8, 3.4, "round"], [7, 1.7, 3.8, "flat"], [12.6, 1.7, 3.2, "flat"], [17, 1.6, 2, "flat"], [20.6, 1.5, 2, "flat"]], 4.6, 12);

// A figure in long clothes, standing or sitting
module figure(high, sat = false) material("portland-stone") scale(high / 1.8) {
  hull() { translate([0, 0, 0.02]) scale([1, 0.8, 1]) cylinder(r = 0.36, h = 0.05, $fn = 8); translate([0, 0, 0.8]) scale([1, 0.75, 1]) cylinder(r = 0.24, h = 0.05, $fn = 8); }
  hull() { translate([0, 0, 0.8]) scale([1, 0.7, 1]) cylinder(r = 0.24, h = 0.05, $fn = 8); translate([0, 0, 1.4]) scale([1, 0.55, 1]) cylinder(r = 0.3, h = 0.06, $fn = 8); }
  translate([0, 0, 1.63]) sphere(0.15, $fn = 8);
  if (sat) hull() { translate([0, -0.1, 0.5]) cube([0.5, 0.2, 0.3], center = true); translate([0, -0.55, 0.45]) cube([0.5, 0.1, 0.25], center = true); }
}
// A tall column with a fluted shaft and a leafy top
module fluted(r, high) material("caen-stone") {
  cylinder(r = r * 1.35, h = 0.3, $fn = 16); translate([0, 0, 0.3]) cylinder(r = r * 1.15, h = 0.25, $fn = 16);
  translate([0, 0, 0.5]) linear_extrude(high - 2.4, scale = 0.88) polygon([for (i = [0 : 35]) (i % 3 == 0 ? r * 0.87 : r) * [cos(i * 10), sin(i * 10)]]);
  translate([0, 0, high - 1.95]) cylinder(r1 = r * 0.95, r2 = r * 1.3, h = 1.6, $fn = 12);
  for (k = [0, 1], a = [0 : 45 : 315]) rotate(a + k * 22.5) translate([r * (0.95 + k * 0.12), 0, high - 1.9 + k * 0.65]) rotate([0, 18, 0]) translate([0, -0.17, 0]) cube([0.16, 0.34, 0.75]);
  translate([-r * 1.35, -r * 1.35, high - 0.35]) cube([r * 2.7, r * 2.7, 0.35]);
}
// The front on the corner: a porch of tall columns, and the tower with its statue
rotate(51.8) translate([0, 2.6, 0]) {
  material("caen-stone") {
    for (x = [-13.4, 13.4]) box([x - 3, -2.8, -1], [x + 3, 3.4, 24]);
    box([-16.6, -3, 18.6], [16.6, 1, 20]);
    box([-17.6, -4.3, 23], [17.6, 1, 24]); for (x = [-17 : 1.1 : 17]) box([x - 0.25, -4, 22.3], [x + 0.25, 1, 23.05]);
    box([-17, -3.3, 20], [17, 1, 20.5]);
    box([-16.4, -2.8, 20], [16.4, 1, 25.4]);
    box([-10.6, -3.2, -1], [10.6, 3.4, 2]); box([-10.6, -0.6, 18.6], [10.6, 3.4, 20.5]);
    for (i = [0 : 5]) box([-6, -3.2 - i * 0.4, -1], [6, 0, 2 - i * 0.33]);
    for (x = [-9.2, -5.6, -2, 2, 5.6, 9.2]) translate([x, -1.8, 2]) fluted(0.85, 16.6);
  }
  // the wall behind the columns: tall doorways, and two rows of windows with carved panels between them
  material("granite") { box([-10.4, 2.6, 2], [10.4, 3, 18.6]); for (z = [8.4, 13.2]) box([-10.4, 2.45, z], [10.4, 3, z + 0.35]); }
  for (x = [-7.4, -3.8, 0, 3.8, 7.4]) translate([x, 2.6, 0]) {
    if (abs(x) < 4) translate([0, 0, 2]) { material("granite") slab(0.02, 0.2) translate([-1.45, 0]) square([2.9, 6.2]); material("shadow") slab(0.02, 0.26) translate([-1, 0]) square([2, 5.7]); }
    else translate([0, 0, 3.2]) pane(1.9, 4.6, "flat");
    translate([0, 0, 9.4]) pane(1.9, 3.4, "flat"); translate([0, 0, 14.4]) pane(1.9, 3, "flat");
    material("carved-stone") slab(0.02, 0.12) translate([-0.9, 13.6]) square([1.8, 0.5]);
  }
  material("caen-stone") for (x = [-13.4, 13.4], z = [-0.4 : 0.95 : 17.6]) box([x - 3.12, -2.95, z], [x + 3.12, 1, z + 0.8]);
  // the balustrade and the low storey above the cornice
  material("caen-stone") { for (x = [-16.4 : 3.6 : 16.4]) box([x - 0.45, -2.75, 25.3], [x + 0.45, -2.1, 26.9]); box([-16.4, -2.7, 26.6], [16.4, -2.15, 26.85]); for (x = [-16 : 0.6 : 16]) translate([x, -2.42, 25.4]) cylinder(r = 0.13, h = 1.2, $fn = 5); }
  // many-headed black lamps on each side of the door
  for (x = [-12.5, 12.5]) translate([x, -4.6, -0.6]) { material("black-iron") { turned([[0.7, 0], [0.7, 0.5], [0.3, 0.9], [0.4, 1.3], [0.16, 1.7], [0.12, 3.4], [0.2, 3.5], [0, 3.6]], sides = 8); for (a = [0 : 90 : 270]) rotate(a) bar([0, 0, 2.6], [0.8, 0, 2.9], 0.09); }
    for (q = [[0, 0, 3.6], [0.8, 0, 2.95], [-0.8, 0, 2.95], [0, 0.8, 2.95], [0, -0.8, 2.95]]) translate(q) { material("glass") cylinder(r1 = 0.13, r2 = 0.22, h = 0.45, $fn = 6); material("black-iron") translate([0, 0, 0.45]) cylinder(r1 = 0.27, r2 = 0.03, h = 0.3, $fn = 6); } }
  // the tower, set back behind the front
  translate([0, 6.3, 0]) scale([0.82, 0.82, 1]) material("caen-stone") {
    box([-11.5, -7.6, 24], [11.5, 9.5, 28]);
    box([-12, -8, 28], [12, 10, 28.8]);
    box([-8.4, -7.6, 28.8], [8.4, 8, 34.5]);
    openings() {
      box([-6.4, -6, 34.4], [6.4, 6, 46.5]);
      for (a = [0 : 90 : 270]) rotate(a) translate([0, a % 180 == 0 ? -6 : -6.4, 35]) opening("round", 5, 9.3, depth = 2.4, fill = "caen-stone", sides = "caen-stone");
    }
    for (a = [0 : 90 : 270]) rotate(a) for (x = [-5.6, -3.6, 3.6, 5.6]) translate([x, -7.2, 34.4]) column(0.55, 10, 0.5);
    box([-8, -8, 44.4], [8, 8, 46.6]);
    // the corners stand out with their columns, and carry urns
    for (x = [-1, 1], y = [-1, 1]) { translate([x * 6.6, y * 6.6, 0]) { box([-1.7, -1.7, 34.4], [1.7, 1.7, 35.2]); box([-1.05, -1.05, 35.2], [1.05, 1.05, 44.6]); box([-1.9, -1.9, 44.3], [1.9, 1.9, 46.6]); box([-1.3, -1.3, 46.6], [1.3, 1.3, 47.6]); translate([0, 0, 47.6]) turned([[0.5, 0], [0.4, 0.4], [0.9, 1.1], [0.8, 1.7], [0.3, 2], [0, 2.4]], sides = 10); }
      for (q = [[8.1, 5.6], [8.1, 7.8], [5.6, 8.1], [7.8, 8.1]]) translate([x * q[0], y * q[1], 35.2]) column(0.42, 9.2, 0.4); }
    // and the top goes up in steps
    box([-6.2, -6.2, 46.5], [6.2, 6.2, 48.2]); box([-6.5, -6.5, 48.2], [6.5, 6.5, 48.6]);
    box([-5.3, -5.3, 48.5], [5.3, 5.3, 49.6]); box([-5, -5, 49.6], [5, 5, 52.4]); box([-5.3, -5.3, 52.4], [5.3, 5.3, 52.8]);
    box([-4.5, -4.5, 52.8], [4.5, 4.5, 53.8]); box([-3.6, -3.6, 53.8], [3.6, 3.6, 54.3]);
    for (x = [-1, 1], y = [-1, 1]) translate([x * 5.6, y * 5.6, 48.6]) hull() { cube([1.6, 1.6, 0.1], center = true); translate([-x * 0.4, -y * 0.4, 2.6]) cube([0.7, 0.7, 0.1], center = true); }
  }
  material("granite") translate([0, 6.3, 0]) scale([0.82, 0.82, 1]) for (a = [0 : 90 : 270]) rotate(a) translate([0, a % 180 == 0 ? -3.55 : -3.95, 35]) slab(0.05, 0.15) arch("round", 4.96, 9.28);
  // Father Thames in the arch, with groups of figures at the foot of the tower and a carved band under them
  translate([0, 6.3, 0]) scale([0.82, 0.82, 1]) {
    material("caen-stone") translate([0, -5.6, 34.4]) box([-1.7, -1.3, 0], [1.7, 1.2, 2]);
    translate([0, -5.8, 36.4]) { scale([1.3, 1.1, 1]) figure(6.9); material("carved-stone") { bar([0.9, 0, 5], [2.4, -1, 6.2], 0.5); bar([-1, -0.2, 5], [-1.4, -0.6, 3.6], 0.5); } material("dark-bronze") bar([-1.2, -0.6, 0], [-1.2, -0.6, 5.6], 0.14); }
    for (s = [-1, 1]) translate([s * 9, -6.8, 28.8]) scale(1.6) { figure(3.6, true); translate([s * 1.2, 0.6, 0]) figure(2.8, true); material("carved-stone") hull() { translate([-1, -1.3, 0]) cube([2.4, 2, 0.2]); translate([-0.7, -0.6, 0.6]) cube([1.6, 1.4, 0.4]); } }
    material("sash-window") for (x = [-9.45 : 3 : 9]) translate([x, -7.66, 25.4]) cube([0.9, 0.1, 1.1]);
    material("carved-stone") { translate([-11.4, -7.75, 27]) cube([22.8, 0.2, 0.8]); for (x = [-10.5 : 1.5 : 10.5]) translate([x, -7.8, 27.4]) rotate([90, 0, 0]) cylinder(r = 0.45, h = 0.14, $fn = 10); }
  }
  translate([0, 6.3, 0]) scale([0.82, 0.82, 1]) for (a = [0 : 90 : 270]) rotate(a) for (x = [-2, 0, 2]) material("shadow") translate([x - 0.4, -5.08, 50.2]) cube([0.8, 0.3, 1.6]);
}

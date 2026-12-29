use <openheritage-1.scad>
// The model is turned so that y runs from the south front to the north one. Zero is Tower Green's height at the north end;
// the ground is 4 m lower at the west and 2.4 m lower at the south. Lines and heights are from the laser survey, and
// windows from an aerial photograph, commons-28524632, scaled by the heights of the parapet.

W = -15.05; E = 14.7; S = -18; N = 17.55;
FOOT = -5.5;
SILL = 23.95;       // the bottom of the gaps in the battlements
TOP = 25.1;
APSE = [14.56, -11.52];
APSE_R = 6.3;
ROUND = [13.77, 17.15];  // the round turret at the north-east
function arc(at, r, from, to, steps) = [for (i = [0 : steps]) let (a = from + (to - from) * i / steps) at + r * [cos(a), sin(a)]];
OUTLINE = concat([[W, N], [W, S]], arc(APSE, APSE_R, -88, 88, 14), [[E, N]]);

// The walls, with a flat top behind the battlements
module body() {
  material("buff-ragstone") {
    translate([0, 0, FOOT]) linear_extrude(SILL - 1.2 - FOOT) polygon(OUTLINE);
    battlements(OUTLINE, 0.8, SILL - 1.25, SILL, TOP, 1.4, 1.35, closed = true);
  }
  material("buff-ragstone") hull() {  // the foot of the walls slopes out
    translate([0, 0, FOOT]) linear_extrude(0.01) offset(delta = 2.6) polygon(OUTLINE);
    translate([0, 0, 0.3]) linear_extrude(0.01) offset(delta = 0.15) polygon(OUTLINE);
  }
  // thin ledges of pale stone at each floor
  material("caen-stone") for (z = [6.9, 13.9, 21]) translate([0, 0, z]) linear_extrude(0.22) offset(delta = 0.12) polygon(OUTLINE);
}

// Two low lead roofs side by side
module roofs() material("lead") {
  translate([0, 0, SILL - 1.25]) linear_extrude(0.1) offset(delta = -0.7) polygon(OUTLINE);
  for (r = [[-13, 0.3, -6.3], [0.3, 13.2, 6.9]]) translate([0, 15.6, 22.2]) rotate([90, 0, 0]) linear_extrude(31.6)
    polygon([[r[0], 0], [r[1], 0], [r[1], 0.4], [r[2], 1.75], [r[0], 0.8]]);
}

// A lead cap with a flared eave, a gilded crown and a weathervane
module cap(across, height, square = true) {
  r = across / 2;
  if (square) material("lead") hull() {
    translate([-r - 0.35, -r - 0.35, 0]) cube([across + 0.7, across + 0.7, 0.18]);
    translate([0, 0, height * 0.22]) cylinder(r = r * 0.92, h = 0.05, $fn = 20);
  }
  profile = [[1.06, 0], [0.9, 0.06], [0.87, 0.13], [0.89, 0.24], [0.84, 0.36], [0.7, 0.48], [0.47, 0.59], [0.27, 0.7], [0.16, 0.82], [0.12, 1]];
  material("weathered-lead") turned([for (p = profile) [p[0] * r, p[1] * height]], sides = 24);
  // the ribs of the lead
  material("lead") for (a = [0 : 45 : 359]) rotate([90, 0, a]) linear_extrude(0.09, center = true) polygon(concat([[0, 0]], [for (p = profile) [p[0] * r + 0.07, p[1] * height + 0.02]], [[0, height]]));
  material("black-iron") translate([-r - (square ? 0.4 : 0.1), -r - (square ? 0.4 : 0.1), -0.3]) if (square) cube([across + 0.8, across + 0.8, 0.3]); else translate([r + 0.1, r + 0.1, 0]) cylinder(r = r + 0.3, h = 0.3, $fn = 20);
  material("lead") translate([0, 0, height + 0.3]) sphere(0.42, $fn = 12);
  material("black-iron") translate([0, 0, height - 0.2]) cylinder(r = 0.06, h = 6.6, $fn = 6);
  material("gilding") {
    translate([0, 0, height + 1.5]) sphere(0.28, $fn = 10);
    for (t = [0, 90]) translate([0, 0, height + 3]) rotate([90, 0, t]) translate([-0.7, 0, -0.03]) square_bar(1.4);
    translate([0, 0.03, height + 4.7]) rotate([90, 0, 0]) linear_extrude(0.06) polygon([[-0.7, 0.2], [0, 0.35], [0, 0], [1, 0], [1.4, 0.4], [1, 0.8], [0, 0.8], [0, 0.5], [-0.7, 0.4]]);
    translate([0, 0, height + 6]) { cylinder(r1 = 0.3, r2 = 0.36, h = 0.3, $fn = 10); sphere(0.2, $fn = 8); }
  }
}
module square_bar(long) cube([long, 0.06, 0.06]);

// A square turret: its west, south, east and north sides, and the height of its eaves
TURRETS = [[-16.2, -18.9, -12.5, -13.8, 31.1], [11.8, -17.9, 15.8, -13.7, 31.1], [-15.8, 13.3, -11.7, 18.3, 31.1]];
module turrets() {
  for (t = TURRETS) {
    openings() {
      material("buff-ragstone") box([t[0], t[1], FOOT], [t[2], t[3], t[4]]);
      for (side = [[[t[0], t[1]], [t[2], t[1]]], [[t[0], t[3]], [t[0], t[1]]], [[t[2], t[1]], [t[2], t[3]]], [[t[2], t[3]], [t[0], t[3]]]])
        for (z = [25.6, 28.9]) stand(side[0], side[1]) translate([norm(side[1] - side[0]) / 2, 0, z]) opening("round", 0.5, 1.1, fill = "shadow", ring = "caen-stone", ring_width = 0.15);
    }
    material("caen-stone") for (x = [t[0], t[2]], y = [t[1], t[3]]) let (e = x == t[2] ? 1 : 0, n = y == t[3] ? 1 : 0) {
      translate([x - 0.04 - e * 0.4, y - 0.04 - n * 0.4, FOOT]) cube([0.48, 0.48, t[4] - FOOT]);
      // the corner stones are long and short by turns
      for (z = [FOOT : 1.3 : t[4] - 0.8]) { translate([x - 0.05 - e * 0.75, y - 0.05 - n * 0.35, z]) cube([0.85, 0.45, 0.6]); translate([x - 0.05 - e * 0.35, y - 0.05 - n * 0.75, z + 0.65]) cube([0.45, 0.85, 0.6]); }
    }
    translate([(t[0] + t[2]) / 2, (t[1] + t[3]) / 2, t[4]]) cap(min(t[2] - t[0], t[3] - t[1]), 3.7);
  }
  // the round turret
  translate(ROUND) {
    material("buff-ragstone") translate([0, 0, FOOT]) cylinder(r = 3.35, h = 32.6 - FOOT, $fn = 24);
    material("caen-stone") translate([0, 0, 32.3]) cylinder(r = 3.5, h = 0.3, $fn = 24);
    material("shadow") for (a = [0 : 60 : 300], z = [26.2, 29.4]) rotate([0, 0, a]) translate([3.2, -0.3, z]) cube([0.2, 0.6, 1.3]);
    translate([0, 0, 32.6]) cap(6.4, 4, square = false);
  }
}

// One front with its flat buttresses and its windows. A row of windows has its sill, width, height and the width of the arch round it.
BIG = [[0, 1.15, 5.4, 0.3], [8.2, 1.15, 3.7, 0.9], [15.4, 1.05, 3.1, 0.3]];
// The wide round arches of pale stone that stand round some of the windows
module relief(wide, high, at) translate([0, 0, at]) material("caen-stone") slab(0.02, 0.07) difference() { arch("round", wide + 0.8, high + 0.4); translate([0, -0.1]) arch("round", wide, high + 0.1); }
// A buttress of long and short stones. It gets thinner at the ledges and stops a little under the battlements
module buttress() {
  translate([-0.62, -0.45, FOOT]) cube([1.24, 0.6, 14 - FOOT]);
  translate([-0.55, -0.3, 13.9]) cube([1.1, 0.4, 8.3]);
  hull() { translate([-0.55, -0.3, 22.2]) cube([1.1, 0.3, 0.01]); translate([-0.55, -0.02, 22.7]) cube([1.1, 0.05, 0.01]); }
  for (z = [FOOT + 0.6 : 1.4 : 21]) translate([-0.82, z < 13.5 ? -0.42 : -0.27, z]) cube([1.64, 0.4, 0.62]);
}
module front(from, to, bays, rows, first = 0) {
  long = norm(to - from);
  bay = long / bays;
  stand(from, to) {
    material("caen-stone") for (i = [1 : bays - 1]) translate([i * bay, 0, 0]) buttress();
    for (i = [0 : bays - 1]) translate([(i + 0.5) * bay, 0, 0]) relief(2.5, 4.9, 7.4);
  }
}
module windows(from, to, bays, rows) {
  bay = norm(to - from) / bays;
  for (i = [0 : bays - 1], r = rows) stand(from, to) translate([(i + 0.5) * bay, 0, r[0]])
    opening("round", r[1], r[2], depth = 0.35, fill = "shadow", ring = "caen-stone", ring_width = r[3] * 0.6 + 0.15, sill = "caen-stone");
}
WEST = [[W, 13.3], [W, -13.8]];
NORTH = [[10.4, N], [-11.7, N]];
EAST = [[E, -5], [E, 13.9]];
SOUTH = [[-12.5, S], [11.8, S]];

openings() {
  body();
  windows(WEST[0], WEST[1], 5, BIG);
  windows(NORTH[0], NORTH[1], 4, BIG);
  windows(EAST[0], EAST[1], 3, BIG);
  // The south front is less regular: smaller windows, and pairs of slits at the top of the two bays by the entrance
  windows(SOUTH[0] + [9.72, 0], SOUTH[1], 3, [[15.6, 0.9, 2.3, 0.2], [9, 0.9, 2.2, 0.5], [2.6, 0.9, 2.2, 0.2]]);
  windows(SOUTH[0], SOUTH[0] + [9.72, 0], 2, [[9, 0.9, 2.2, 0.5]]);
  for (x = [1.35, 3.4, 6.2, 8.3], side = [-0.42, 0.42]) stand(SOUTH[0], SOUTH[1]) translate([x + side, 0, 15.6]) opening("round", 0.5, 1.5, depth = 0.35, fill = "shadow", sides = "caen-stone");
  stand(SOUTH[0], SOUTH[1]) translate([7.3, 0, 2.8]) opening("round", 0.9, 2.2, depth = 0.35, fill = "shadow", ring = "caen-stone", ring_width = 0.25);
  stand(SOUTH[0], SOUTH[1]) translate([2.43, 0, 2.9]) opening("round", 1.7, 3.7, depth = 0.6, fill = "shadow", ring = "caen-stone", ring_width = 0.35);
  for (a = [-52, -17, 18, 53], z = [1.9, 8.6, 15.4]) translate(APSE) rotate([0, 0, a]) translate([APSE_R - 0.04, 0, z]) rotate([0, 0, 90])
    opening("round", 0.95, 2.3, depth = 0.35, fill = "shadow", ring = "pale-golden-stone", ring_width = 0.32, sill = "pale-golden-stone");
}
front(WEST[0], WEST[1], 5);
front(NORTH[0], NORTH[1], 4);
front(EAST[0], EAST[1], 3);
front(SOUTH[0], SOUTH[1], 5);
material("caen-stone") for (a = [-70, -35, 0, 35, 70]) translate(APSE) rotate([0, 0, a]) translate([APSE_R, 0, 0]) rotate([0, 0, 90]) buttress();
for (a = [-52, -17, 18, 53]) translate(APSE) rotate([0, 0, a]) translate([APSE_R - 0.12, 0, 0]) rotate([0, 0, 90]) relief(2, 4.2, 7.6);
stand(SOUTH[0], SOUTH[1]) for (x = [1.35, 3.4, 6.2, 8.3]) translate([x, -0.02, 15.4]) material("caen-stone") { slab(0.02, 0.16) difference() { arch("round", 1.98, 2.75); translate([0, -0.1]) arch("round", 1.48, 2.4); } box([-0.12, -0.12, 0], [0.12, 0, 1.75]); box([-1, -0.18, -0.2], [1, 0, 0]); }
roofs();
turrets();
material("white-paint") translate([-11.4, 4, 22]) cylinder(r1 = 0.12, r2 = 0.06, h = 14, $fn = 8);  // flagpole

// The wooden stair up to the entrance. The survey is from before it was changed, so it follows a photograph of 2026
module flight(from, to, wide) {
  long = norm([to[0] - from[0], to[1] - from[1]]);
  translate([from[0], from[1], 0]) rotate([0, 0, atan2(to[1] - from[1], to[0] - from[0])]) translate([0, wide / 2, 0]) rotate([90, 0, 0]) {
    material("timber") linear_extrude(wide) polygon([[0, from[2] - 0.35], [long, to[2] - 0.35], [long, to[2]], [0, from[2]]]);
    material("dark-timber") for (side = [0, wide - 0.08]) translate([0, 0, side]) linear_extrude(0.08)
      polygon([[0, from[2] + 0.95], [long, to[2] + 0.95], [long, to[2] + 1.05], [0, from[2] + 1.05]]);
  }
}
module landing(from, to, z) {
  material("timber") box([from[0], from[1], z - 0.3], [to[0], to[1], z]);
  material("dark-timber") for (x = [from[0], to[0] - 0.2], y = [from[1], to[1] - 0.2]) box([x, y, FOOT], [x + 0.2, y + 0.2, z + 1.05]);
}
landing([-11.8, -21.6], [-7, -18.1], 2.85);
flight([-7, -20.2, 2.85], [-1.6, -20.2, 0.6], 2.4);
landing([-1.6, -21.5], [0.8, -18.4], 0.6);
flight([0.8, -20.2, 0.6], [8, -20.2, -2.3], 2.4);
material("dark-timber") for (x = [-10.7 : 1.9 : 3]) let (top = x < -7 ? 2.5 : x < -1.6 ? 2.5 - (x + 7) * 0.41 : 0.3 - max(0, x - 0.8) * 0.4, d = [1.9, top - FOOT - 2.5]) {
  box([x - 0.12, -21.5, FOOT], [x + 0.12, -21.26, top]);
  if (top > -1.6) for (up = [0, 1]) hull() { translate([x, -21.4, up == 0 ? -2.4 : top - 0.3]) cube(0.16); translate([x + 1.8, -21.4, up == 0 ? top - 0.6 : -2.4]) cube(0.16); }
}

use <openheritage-1.scad>

// The gateway on the north side, the curved wall on each side of it, and what stands between that wall and the house.
// Zero is under the middle of the gateway's front. x and y run as in house.scad.
// "L" is from the laser points, "OSM" from OpenStreetMap, and "P" worked out from a photograph fitted to both.

WALL = "white-render";
OLD = "whitewashed-brick";
STRING = 1.88;      // P, the band under the parapet
SOLE = 2.22;        // P and L, the foot of the gaps
CREST = 2.5;        // P and L

// The wall's line on each side of the gateway, walking west, so that the road is on the right: OSM, checked with L.
EAST = [[16.1, 3.9], [14.5, 2.7], [11.6, 1.2], [7.7, 0], [4.4, -0.5], [2.45, -0.45]];
WEST = [[-2.4, -0.35], [-5.5, -0.1], [-8.1, 0.6], [-10.2, 1.6], [-12.1, 2.6], [-14.7, 4.3]];

function lengths(p) = [for (i = 0, d = 0; i < len(p); d = d + (i + 1 < len(p) ? norm(p[i + 1] - p[i]) : 0), i = i + 1) d];
function along(p, l, t, i = 0) = i + 2 >= len(p) || t <= l[i + 1] ? p[i] + (p[i + 1] - p[i]) * (t - l[i]) / (l[i + 1] - l[i]) : along(p, l, t, i + 1);

// One bay of the wall between two buttresses, w long.
module bay(w) {
  openings() {
    difference() {
      material(WALL) union() {
        box([0, 0, -0.5], [w, 0.35, SOLE]);
        for (s = [[0.5, 0.2, CREST - 0.04], [w / 2 - 0.55, 1.1, CREST], [w - 0.7, 0.2, CREST - 0.04]]) box([s[0], 0, SOLE - 0.1], [s[0] + s[1], 0.35, s[2]]);
        box([w / 2 - 0.3, 0, CREST - 0.1], [w / 2 + 0.3, 0.35, CREST + 0.22]);
        box([w / 2 - 0.35, -0.05, CREST + 0.16], [w / 2 + 0.35, 0.4, CREST + 0.25]);
        box([0, -0.07, STRING], [w, 0.38, STRING + 0.09]);
        box([0, -0.05, 1.16], [w, 0.1, 1.23]);
      }
      material(WALL) box([0.35, -0.1, 1.28], [w - 0.35, 0.06, 1.82]);
    }
    translate([w / 2, 0, -0.45]) opening("pointed", min(1.7, w - 1.0), 1.1, depth = 0.5, sides = WALL, rise = 0.6);
  }
  // the carved panel
  n = max(3, round((w - 0.7) / 0.5));
  for (i = [0 : n - 1]) let (d = (w - 0.7) / n) translate([0.35 + d * (i + 0.5), 0.04, 1.55]) material(WALL) slab(0.03, 0.05) difference() {
    circle(0.25, $fn = 4); circle(0.1, $fn = 8);
  }
  material(WALL) translate([w / 2, 0, CREST - 0.28]) slab(0.01, 0.06) polygon([[-0.13, 0.2], [-0.13, 0], [0, -0.14], [0.13, 0], [0.13, 0.2]]);
}

// A buttress with a small finial on top.
module pier_between() material(WALL) {
  box([-0.24, -0.16, -0.5], [0.24, 0.36, STRING + 0.02]);
  box([-0.3, -0.24, -0.5], [0.3, 0.36, 0.2]);
  box([-0.3, -0.24, STRING], [0.3, 0.42, STRING + 0.1]);
  translate([0, 0.1, 0]) { translate([0, 0, STRING + 0.1]) cylinder(r1 = 0.26, r2 = 0.13, h = 0.25, $fn = 8); cylinder(r = 0.11, h = CREST + 0.35, $fn = 8);
    translate([0, 0, CREST + 0.33]) cylinder(r = 0.17, h = 0.1, $fn = 8); translate([0, 0, CREST + 0.42]) cylinder(r1 = 0.14, r2 = 0.05, h = 0.1, $fn = 8); }
  translate([0, -0.16, 0.78]) { cylinder(r1 = 0.03, r2 = 0.15, h = 0.22, $fn = 8); translate([0, 0, 0.21]) cylinder(r = 0.17, h = 0.06, $fn = 8); }
}

module run(path, count) {
  l = lengths(path); long = l[len(l) - 1];
  for (i = [0 : count - 1]) let (a = along(path, l, long * i / count), b = along(path, l, long * (i + 1) / count)) stand(a, b) bay(norm(b - a) + 0.02);
  for (i = [1 : count - 1]) let (a = along(path, l, long * i / count), b = along(path, l, long * (i + 0.2) / count)) stand(a, b) pier_between();
}

// The tall pier at each end of the wall.
module end_pier() {
  material(WALL) {
    translate([0, 0, -0.5]) cylinder(r = 0.64, h = 0.95, $fn = 8);
    translate([0, 0, 0.44]) cylinder(r1 = 0.64, r2 = 0.5, h = 0.14, $fn = 8);
    cylinder(r = 0.5, h = 1.7, $fn = 8);
    translate([0, 0, 1.66]) cylinder(r = 0.58, h = 0.12, $fn = 8);
    translate([0, 0, 1.78]) cylinder(r1 = 0.55, r2 = 0.42, h = 0.3, $fn = 8);
    translate([0, 0, 2.06]) cylinder(r = 0.47, h = 0.12, $fn = 8);
    translate([0, 0, 2.1]) cylinder(r = 0.31, h = 1.5, $fn = 16);
    for (z = [2.6, 3.3]) translate([0, 0, z]) cylinder(r = 0.35, h = 0.06, $fn = 16);
  }
  material("weathered-stone") translate([0, 0, 3.58]) turned([[0, 0], [0.42, 0], [0.42, 0.06], [0.34, 0.12], [0.27, 0.27], [0.13, 0.38], [0.06, 0.46], [0, 0.52]], sides = 16);
}

part("wall") { run(EAST, 5); run(WEST, 5); for (p = [[16.1, 3.9], [-14.75, 4.3]]) translate([p[0], p[1], 0]) end_pier(); }

// ---- The gateway ----

// The steps of its top, each [from, to, height] from the middle outwards: P.
STEPS = [[0, 0.52, 4.7], [0.5, 0.98, 4.3], [0.96, 1.45, 3.92], [1.43, 1.76, 3.58], [1.74, 2.35, 3.92]];
part("gateway") {
  FRONT = [[2.35, 0], [-2.35, 0]];
  openings() {
    difference() {
      material(WALL) union() {
        box([-2.35, -1.25, -0.5], [2.35, 0, 3.15]);
        for (s = STEPS, k = [-1, 1]) box([min(k * s[0], k * s[1]), -0.38, 3], [max(k * s[0], k * s[1]), 0, s[2]]);
      }
      // the passage behind the door, open to the court
      material(WALL) { box([-1.15, -1.3, 0.05], [1.15, -0.5, 1.7]); translate([0, -0.9, 1.69]) rotate([90, 0, 0]) linear_extrude(0.8, center = true) arch("four-centred", 2.3, 0.75, 0.75); }
    }
    stand(FRONT[0], FRONT[1]) translate([2.35, 0, 0.1]) opening("four-centred", 1.32, 2.2, depth = 0.34, fill = "maroon-paint", sides = WALL, ring = WALL, ring_width = 0.16, proud = 0.05, rise = 0.55);
  }
  // copings on the steps
  for (s = STEPS, k = [-1, 1]) material(WALL) box([min(k * s[0], k * s[1]) - 0.03, -0.43, s[2] - 0.1], [max(k * s[0], k * s[1]) + 0.03, 0.06, s[2]]);
  stand(FRONT[0], FRONT[1]) translate([2.35, 0, 0]) material(WALL) {
    // the square moulding round the door, and the band that steps up over the shield
    for (x = [-1.2, 1.1]) box([x, -0.09, 0], [x + 0.1, 0.05, 2.75]);
    box([-1.25, -0.11, 2.68], [1.25, 0.05, 2.8]);
    for (x = [-2.35, 0.62]) box([x, -0.09, 3.1], [x + 1.73, 0.05, 3.2]);
    for (x = [-0.68, 0.6]) box([x, -0.09, 2.75], [x + 0.08, 0.05, 3.42]);
    box([-0.68, -0.09, 3.36], [0.68, 0.05, 3.46]);
    translate([0, 0, 2.95]) slab(0.01, 0.1) polygon([[-0.2, 0.32], [-0.2, 0.05], [0, -0.13], [0.2, 0.05], [0.2, 0.32]]);
    for (x = [-2.35, 1.25]) box([x, -0.07, STRING], [x + 1.1, 0.05, STRING + 0.1]);
  }
  // the lamp
  stand(FRONT[0], FRONT[1]) translate([2.35, -0.3, 3.45]) { material("red-paint") { translate([0, 0, 0.3]) cylinder(r1 = 0.17, r2 = 0.02, h = 0.2, $fn = 8); cylinder(r1 = 0.06, r2 = 0.13, h = 0.08, $fn = 8); for (a = [0 : 90 : 270]) rotate(a) box([0.1, -0.012, 0.05], [0.125, 0.012, 0.32]); } material("window-glass") translate([0, 0, 0.07]) cylinder(r = 0.1, h = 0.24, $fn = 8); material("red-paint") box([-0.45, 0.2, 0.12], [0.45, 0.28, 0.3]); }
  // the figure on top
  translate([0, -0.18, 4.65]) material(WALL) { cylinder(r = 0.09, h = 0.5, $fn = 8); translate([0, 0, 0.48]) cylinder(r1 = 0.1, r2 = 0.22, h = 0.18, $fn = 8); translate([0, 0, 0.65]) turned([[0, 0], [0.16, 0], [0.13, 0.3], [0.15, 0.48], [0.07, 0.6], [0.1, 0.7], [0, 0.82]], sides = 8); }
  for (x = [-2.38, 2.28]) translate([x, 0.02, 0]) turret();
  material("stone") box([-0.9, 0.05, -0.1], [0.9, 0.5, 0.1]);
}
// One of the thin turrets beside the door, with a patterned top like a chimney.
module turret() material(WALL) {
  translate([0, 0, -0.5]) cylinder(r = 0.5, h = 0.85, $fn = 8);
  translate([0, 0, 0.34]) cylinder(r1 = 0.5, r2 = 0.38, h = 0.16, $fn = 8);
  cylinder(r = 0.36, h = 4.4, $fn = 8);
  for (z = [STRING, 2.3, 3.1, 4.35]) translate([0, 0, z]) cylinder(r = 0.43, h = 0.1, $fn = 8);
  translate([0, 0, 4.44]) cylinder(r1 = 0.4, r2 = 0.25, h = 0.2, $fn = 8);
  translate([0, 0, 4.6]) cylinder(r = 0.24, h = 1.1, $fn = 12);
  for (k = [0 : 2], a = [0 : 60 : 300]) rotate(a + 30 * (k % 2)) translate([0.24, 0, 4.85 + k * 0.28]) rotate([45, 0, 0]) cube([0.07, 0.15, 0.15], center = true);
  translate([0, 0, 5.62]) turned([[0, 0], [0.3, 0], [0.3, 0.1], [0.24, 0.14], [0.26, 0.24], [0.16, 0.36], [0.05, 0.48], [0, 0.5]], sides = 12);
}

// ---- The open stone screen across the court, and the wall beside it: L for their place and height, P for the rest ----

part("court-screen") {
  X = -8.8; LOW = -7.2; W = 3.95; TOP = 2.15;
  translate([X + 0.1, LOW, 0]) rotate(90) {
    material(WALL) {
      box([0, 0, -0.4], [1.95, 0.2, 0.6]); box([2.95, 0, -0.4], [W, 0.2, 0.6]);
      slab(0.17, -0.03) difference() {
        translate([0, 0.55]) square([W, TOP - 0.55]);
        for (i = [0 : 4]) translate([0.24 + i * 0.37, 0.66]) arch("pointed", 0.27, 1.12, 0.3);
        for (i = [0 : 1]) translate([3.2 + i * 0.37, 0.66]) arch("pointed", 0.27, 1.12, 0.3);
        translate([2.45, 0]) arch("four-centred", 0.86, 1.85, 0.5);
        for (i = [0 : 8]) translate([0.3 + i * 0.42, 1.98]) circle(0.1, $fn = 4);
      }
      for (x = [1.93, 2.89]) box([x, -0.02, -0.4], [x + 0.08, 0.22, 1.5]);
      box([-0.02, -0.05, TOP - 0.02], [W + 0.05, 0.25, TOP + 0.12]);
      for (i = [0 : 15]) box([0.06 + i * 0.245, 0.02, TOP + 0.1], [0.2 + i * 0.245, 0.18, TOP + 0.26]);
    }
    material(OLD) box([W, 0, -0.4], [W + 1.7, 0.3, 2.2]);
  }
}

// The wooden fence of the small garden: L for its line and height, P for its shape.
part("fence") {
  LINE = -1.8; FROM = -22.5; LONG = 13.7;
  translate([FROM, LINE, 0]) material("timber") {
    for (i = [0 : 91]) let (x = i * 0.15, u = (x % 2.6) / 2.6, high = u < 0.42 ? 1.85 + 0.5 * sqrt(max(0, 1 - pow((u - 0.21) / 0.21, 2))) : u < 0.72 ? 1.85 : 1.72)
      box([x, 0, -0.2], [x + 0.135, 0.03, high]);
    for (z = [0.4, 1.4]) box([0, 0.03, z], [LONG, 0.08, z + 0.08]);
  }
}

// The two lamp standards beside the drive: P.
part("lamps") for (p = [[6.4, 5.7, 20], [-8.7, 4.8, 0]]) translate([p[0], p[1], 0]) rotate(p[2]) {
  material("maroon-paint") {
    translate([0, 0, -0.4]) cylinder(r = 0.24, h = 1.15, $fn = 8); cylinder(r = 0.28, h = 0.1, $fn = 8);
    translate([0, 0, 0.72]) cylinder(r = 0.29, h = 0.08, $fn = 8); translate([0, 0, 0.8]) cylinder(r1 = 0.2, r2 = 0.1, h = 0.25, $fn = 8);
    cylinder(r = 0.075, h = 2.9, $fn = 10); for (z = [1.05, 2.5, 2.75]) translate([0, 0, z]) cylinder(r = 0.12, h = 0.07, $fn = 10);
    bar([-0.5, 0, 2.66], [0.5, 0, 2.66], 0.045); translate([0, 0, 2.88]) cylinder(r1 = 0.07, r2 = 0.2, h = 0.16, $fn = 8);
    for (a = [0 : 60 : 300]) rotate(a) bar([0.19, 0, 3.02], [0.24, 0, 3.45], 0.025);
    translate([0, 0, 3.66]) cylinder(r1 = 0.04, r2 = 0.01, h = 0.22, $fn = 6);
  }
  material("verdigris") translate([0, 0, 3.44]) cylinder(r1 = 0.3, r2 = 0.05, h = 0.24, $fn = 8);
  material("window-glass") translate([0, 0, 3.03]) cylinder(r1 = 0.17, r2 = 0.22, h = 0.41, $fn = 6);
}

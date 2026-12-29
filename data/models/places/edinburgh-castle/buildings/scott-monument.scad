// Scott Monument. Lengths are in metres, and zero is 65 m above sea level at the point in the building file.
// Sizes are read off the laser survey unless a comment says otherwise.

use <openheritage-1.scad>

WALL = "darkened-stone";
// A church window whose stone bars are the colour of the building: two lights with a round one above, or for a flat head, a mullion and a transom.
module traceried(kind, wide, high, depth = 0.35, ring = undef, ring_width = 0.2, sides = undef, stone = undef) {
  opening(kind, wide, high, depth, fill = "shadow", sides = is_undef(sides) ? WALL : sides, ring = ring, ring_width = ring_width);
  bar = 0.13;
  light = (wide - bar) / 2;
  if (!$hole) material(is_undef(stone) ? WALL : stone) translate([0, depth - 0.02, 0]) rotate([90, 0, 0]) linear_extrude(0.16) difference() {
    arch(kind, wide, high);
    for (s = [-1, 1]) translate([s * (wide + bar) / 4, 0]) if (kind == "flat") for (z = [0, 1]) translate([-light / 2 + 0.03, z * high * 0.62 - (z == 0 ? 0.02 : 0)]) square([light - 0.06, z == 0 ? high * 0.62 - bar : high * 0.38 - 0.05]);
      else translate([0, -0.02]) arch("pointed", light - 0.06, high - wide * 0.72);
    if (kind != "flat") translate([0, high - wide * 0.52]) circle(r = wide * 0.19, $fn = 12);
  }
}

// A standing figure in bronze or stone, about 1.8 m tall before it is scaled, looking towards -y.
module limb(points) for (i = [0 : 1 : len(points) - 2]) hull() for (p = [points[i], points[i + 1]]) translate([p[0], p[1], p[2]]) sphere(r = p[3], $fn = 8);
// The head has a brow, a nose, a chin and hair, which hangs lower with a bigger `hair`.
module head(z, hair = 0.02) {
  translate([0, 0, z - 0.2]) cylinder(r = 0.062, h = 0.15, $fn = 8);
  translate([0, -0.01, z]) {
    scale([0.82, 1, 1.25]) sphere(r = 0.105, $fn = 12);
    hull() { translate([0, -0.1, 0.03]) sphere(r = 0.013, $fn = 5); translate([0, -0.123, -0.022]) sphere(r = 0.018, $fn = 5); }
    for (s = [-1, 1]) translate([s * 0.036, -0.09, 0.045]) scale([1.7, 1, 0.7]) sphere(r = 0.017, $fn = 5);
    translate([0, -0.082, -0.092]) sphere(r = 0.03, $fn = 6);
    hull() { translate([0, 0.03, 0.068]) scale([1.05, 1, 0.75]) sphere(r = 0.106, $fn = 12); translate([0, 0.05, -hair]) sphere(r = 0.095, $fn = 10); }
    for (s = [-1, 1]) hull() { translate([s * 0.085, 0, 0.05]) sphere(r = 0.035, $fn = 6); translate([s * 0.09, 0.005, 0.03 - hair]) sphere(r = 0.03, $fn = 6); }
  }
}
module standing(coat = 0.75, arm = [[0.24, 0, 1.4, 0.07], [0.32, -0.02, 1.12, 0.06], [0.27, -0.2, 0.95, 0.05]], other = [[-0.24, 0, 1.4, 0.07], [-0.33, 0.02, 1.12, 0.06], [-0.28, -0.12, 0.88, 0.05]]) {
  box([-0.32, -0.28, -0.02], [0.32, 0.28, 0.05]);
  limb([[-0.11, 0.02, 0.85, 0.1], [-0.12, -0.02, 0.45, 0.075], [-0.13, 0.02, 0.08, 0.055], [-0.14, -0.14, 0.07, 0.045]]);
  limb([[0.11, 0.02, 0.85, 0.1], [0.12, 0.02, 0.45, 0.075], [0.13, 0.05, 0.08, 0.055], [0.16, -0.1, 0.07, 0.045]]);
  // The coat or gown, from the shoulders down to `coat`.
  hull() { translate([0, 0.02, coat]) scale([1, 0.75, 1]) cylinder(r = 0.27, h = 0.02, $fn = 12); translate([0, 0, 1.05]) scale([1, 0.7, 1]) cylinder(r = 0.2, h = 0.02, $fn = 12); }
  hull() { translate([0, 0, 1.05]) scale([1, 0.7, 1]) cylinder(r = 0.2, h = 0.02, $fn = 12); translate([0, 0, 1.38]) scale([1, 0.6, 1]) cylinder(r = 0.23, h = 0.02, $fn = 12); translate([0, 0, 1.5]) cylinder(r = 0.09, h = 0.02, $fn = 8); }
  limb(arm);
  limb(other);
  head(1.68);
}

// A seated figure in a chair, about 1.4 m tall before it is scaled, looking towards -y.
module seated() {
  box([-0.35, -0.65, 0], [0.35, 0.35, 0.08]);
  box([-0.33, -0.1, 0.05], [0.33, 0.33, 0.45]);
  box([-0.33, 0.25, 0.4], [0.33, 0.35, 1.05]);
  limb([[-0.13, 0.05, 0.55, 0.1], [-0.15, -0.38, 0.55, 0.08], [-0.15, -0.36, 0.12, 0.055], [-0.16, -0.52, 0.12, 0.045]]);
  limb([[0.13, 0.05, 0.55, 0.1], [0.15, -0.38, 0.55, 0.08], [0.15, -0.42, 0.12, 0.055], [0.17, -0.58, 0.12, 0.045]]);
  hull() { box([-0.22, -0.02, 0.48], [0.22, 0.24, 0.5]); translate([0, 0.1, 0.98]) scale([1, 0.6, 1]) cylinder(r = 0.23, h = 0.02, $fn = 12); translate([0, 0.1, 1.1]) cylinder(r = 0.09, h = 0.02, $fn = 8); }
  limb([[0.24, 0.1, 1.0, 0.07], [0.31, 0.02, 0.74, 0.06], [0.2, -0.24, 0.68, 0.05]]);
  limb([[-0.24, 0.1, 1.0, 0.07], [-0.31, 0.02, 0.74, 0.06], [-0.2, -0.24, 0.68, 0.05]]);
  translate([0, 0.08, 0]) head(1.28);
}

// Four legs hold up the middle, and arches spring from each to a pier that stands further out on the same diagonal.
// Heights of the galleries, the arches and the steps are from the survey's highest points and a photograph (commons-112022451).
LEG = 3.75;                 // from the middle to a leg, along x and along y
PIER = 6.55;                // the same, to an outer pier
FLOOR = 3.4;                // the top of the steps, where Scott sits

// A slender gothic spirelet with knobs (crockets) up its edges, standing on 0.
module spirelet(wide, high, knobs = 5) {
  half = wide * 0.6;
  n = max(2, knobs - 2);
  rotate(45) cylinder(d1 = wide * 1.2, d2 = 0.06, h = high, $fn = 4);
  // The knobs are the teeth of two thin blades, which cross in the middle. The smallest ones are plain.
  teeth = [for (i = [0 : n - 1]) let (up = (i + 0.3) / (n + 0.4), next = (i + 0.95) / (n + 0.4)) each [[half * (1 - up), high * up], [half * (1 - next) + 0.2, high * next]]];
  tip = [[0.05, high - 0.4], [0.17, high - 0.25], [0.02, high]];
  side = concat(teeth, tip);
  if (wide > 0.36) for (turn = [45, 135]) rotate(turn) rotate([90, 0, 0]) translate([0, 0, -0.07]) linear_extrude(0.14) polygon(concat(side, [for (k = [len(side) - 1 : -1 : 0]) [-side[k][0], side[k][1]]]));
}
// A shaft with a gable on each side and a spirelet on top.
module turret(wide, low, shoulder, tip, knobs = 5) {
  box([-wide / 2, -wide / 2, low], [wide / 2, wide / 2, shoulder]);
  for (turn = [0, 90]) rotate(turn) rotate([90, 0, 0]) translate([0, shoulder - 0.02, -wide / 2 - 0.08]) linear_extrude(wide + 0.16) polygon([[-wide * 0.56, 0], [wide * 0.56, 0], [0, wide * 1.15]]);
  translate([0, 0, shoulder]) spirelet(wide * 0.95, tip - shoulder, knobs);
}
// A pierced parapet along x from 0: a rail on little pillars, with a ledge under it.
module pierced(long, z, high = 0.95) {
  box([0, -0.22, z - 0.3], [long, 0.12, z]);
  box([0, -0.12, z + high - 0.16], [long, 0.06, z + high]);
  n = max(1, round(long / 1.05));
  for (i = [0 : n]) box([i * long / n - 0.07, -0.08, z - 0.02], [i * long / n + 0.07, 0.03, z + high]);
}
module gallery(half, z) {
  box([-half, -half, z - 0.4], [half, half, z]);
  for (turn = [0 : 90 : 270]) rotate(turn) translate([-half, -half + 0.12, 0]) pierced(half * 2, z);
}
// A band that curves from one point to another, as the flying arches do: `bow` moves its middle.
module flyer(from, to, bow, deep, thick) {
  function at(t) = from + (to - from) * t + bow * sin(180 * t);
  translate([0, thick / 2, 0]) rotate([90, 0, 0]) linear_extrude(thick) polygon(concat([for (t = [0 : 0.2 : 1]) at(t)], [for (t = [1 : -0.2 : 0]) at(t) - [0, deep]]));
}
// A small carved figure in a niche: a bracket, a person and a canopy.
module niche() {
  box([-0.22, -0.3, -0.25], [0.22, 0.05, 0]); hull() { box([-0.17, -0.25, 0], [0.17, 0, 0.1]); box([-0.13, -0.2, 0.95], [0.13, 0, 1]); } translate([0, -0.12, 1.15]) sphere(r = 0.14, $fn = 5); translate([0, -0.12, 1.4]) cylinder(d1 = 0.5, d2 = 0.04, h = 0.9, $fn = 4);
}

part("base") material(WALL) {
  // Steps climb on every side between the piers.
  for (i = [0 : 9]) let (half = 7.5 - i * 0.4) { box([-half, -5.2, -1], [half, 5.2, 0.35 + i * 0.339]); box([-5.2, -half, -1], [5.2, half, 0.35 + i * 0.339]); }
  for (x = [-1, 1], y = [-1, 1]) translate([x * PIER, y * PIER, 0]) {
    box([-2.4, -2.4, -1.2], [2.4, 2.4, 0.5]);
    box([-2.2, -2.2, 0.4], [2.2, 2.2, 3]);
    hull() { box([-2.35, -2.35, 2.9], [2.35, 2.35, 3.15]); translate([0, 0, 3.6]) rotate(22.5) cylinder(r = 1.75, h = 0.1, $fn = 8); }
    // The pier has eight sides and two steps up its buttresses.
    rotate(22.5) { cylinder(r = 1.2, h = 17.5, $fn = 8); translate([0, 0, 16.6]) cylinder(r1 = 1.2, r2 = 1.95, h = 1.1, $fn = 8); translate([0, 0, 17.7]) cylinder(r = 1.95, h = 0.35, $fn = 8); }
    // Buttresses on the two outer sides, so that the arch between the pier and the leg is open.
    for (turn = [x > 0 ? 0 : 180, y > 0 ? 90 : 270]) rotate(turn) {
      hull() { box([1.1, -0.5, 3], [2.05, 0.5, 8.2]); box([1.1, -0.5, 8.6], [1.5, 0.5, 8.8]); }
      hull() { box([1.1, -0.45, 8], [1.78, 0.45, 12.2]); box([1.1, -0.45, 12.6], [1.4, 0.45, 12.8]); }
      translate([1.6, 0, 13.1]) rotate(90) niche();
      translate([1.55, 0, 0]) turret(0.36, 12.9, 15.6, 17.4, 3);
    }
    for (turn = [22.5 : 45 : 337.5]) rotate(turn) translate([1.12, 0, 3.6]) cylinder(r = 0.16, h = 13.4, $fn = 5);
    rotate(22.5) for (turn = [0 : 45 : 315]) rotate(turn + 22.5) translate([-0.72, -1.72, 0]) pierced(1.44, 18.05, 0.85);
    // The pinnacle above it: a shaft among small ones, a narrower shaft with a ring, and a spirelet.
    rotate(22.5) { translate([0, 0, 17.9]) cylinder(r = 1, h = 4.5, $fn = 8); translate([0, 0, 22.3]) cylinder(r1 = 1, r2 = 0.72, h = 0.5, $fn = 8); translate([0, 0, 22.3]) cylinder(r = 0.72, h = 2.4, $fn = 8); translate([0, 0, 24.4]) cylinder(r1 = 0.72, r2 = 1.02, h = 0.35, $fn = 8); translate([0, 0, 24.75]) cylinder(r = 1.02, h = 0.5, $fn = 8); translate([0, 0, 25.2]) cylinder(r = 0.6, h = 1.9, $fn = 8); }
    for (turn = [0 : 90 : 270]) rotate(turn) { translate([1.05, 0, 0]) turret(0.42, 18, 21, 23.6, 4); translate([0.55, 0, 0]) turret(0.28, 25.2, 26.8, 28, 2); translate([0, -1.02, 18.9]) niche(); }
    translate([0, 0, 27]) spirelet(1.05, 3.4, 6);
  }
  // Between a pier and its leg: a narrow pointed arch, a pierced parapet, and two flying arches above.
  for (turn = [45 : 90 : 315]) rotate(turn) {
    rotate([90, 0, 0]) translate([0, 0, -0.55]) linear_extrude(1.1) difference() {
      polygon([[LEG * 1.414, 10], [PIER * 1.414 - 1, 10], [PIER * 1.414 - 1, 17.9], [LEG * 1.414, 18]]);
      translate([(LEG + PIER) * 0.707 - 0.05, 2]) arch("pointed", 2.5, 13.4);
    }
    for (s = [-1, 1]) translate([LEG * 1.414 - 0.4, s * 0.6, 0]) scale([1, -s, 1]) translate([0, 0, 0]) pierced((PIER - LEG) * 1.414 - 1, 18.05, 0.85);
    flyer([PIER * 1.414 - 0.7, 21.2], [3.7 * 1.414 - 0.6, 26.2], [0.3, -1.1], 0.5, 0.4);
    flyer([PIER * 1.414 - 0.7, 19.2], [LEG * 1.414 - 0.6, 22.6], [-0.2, 0.9], 0.45, 0.4);
  }
  // The legs, and the four great arches between them, each arch cut in three steps.
  difference() {
    union() { box([-4.35, -4.35, FLOOR - 0.4], [4.35, 4.35, 18.6]); hull() { box([-4.35, -4.35, 15.4], [4.35, 4.35, 15.5]); box([-4.7, -4.7, 16.2], [4.7, 4.7, 18.6]); } }
    for (turn = [0, 90]) rotate(turn) { translate([0, 6, FLOOR]) rotate([90, 0, 0]) linear_extrude(12) arch("pointed", 4.7, 12.6);
      for (s = [-1, 1], k = [[4.25, 5.3], [4.5, 5.9]]) translate([0, s > 0 ? 6 : -k[0], FLOOR]) rotate([90, 0, 0]) linear_extrude(6 - k[0]) arch("pointed", k[1], 12.6 + (k[1] - 4.7) * 0.8); }
  }
  for (x = [-1, 1], y = [-1, 1], k = [[2.75, 4.4], [3.4, 4.4], [4.4, 2.75], [4.4, 3.4]]) translate([x * k[0], y * k[1], FLOOR]) { cylinder(r = 0.17, h = 9.4, $fn = 5); translate([0, 0, 9.2]) cylinder(r = 0.27, h = 0.3, $fn = 6); cylinder(r1 = 0.32, r2 = 0.2, h = 0.6, $fn = 6); }
  // The parapet of the first gallery climbs over each arch in a gable, with a statue at its point.
  for (turn = [0 : 90 : 270]) rotate(turn) {
    rotate([90, 0, 0]) translate([0, 0, 4.4]) linear_extrude(0.35) polygon([[-3.3, 17.8], [3.3, 17.8], [0, 21.4]]);
    for (s = [-1, 1]) { translate([0, -4.75, 0]) { hull() { translate([s * 3.35, 0, 18]) cube([0.2, 0.35, 0.25], center = true); translate([0, 0, 21.6]) cube([0.2, 0.35, 0.25], center = true); } hull() { translate([s * 3.35, 0, 18.95]) cube([0.2, 0.25, 0.2], center = true); translate([0, 0, 22.55]) cube([0.2, 0.25, 0.2], center = true); } for (i = [0.5 : 1 : 6]) translate([s * 3.35 * (1 - i / 6.5), 0, 18.45 + 3.6 * i / 6.5]) cube([0.14, 0.15, 0.9], center = true); } translate([s * 3.35, -4.7, 0]) turret(0.36, 17, 19.2, 20.6, 3); for (x = [2.5, 3.4]) translate([s * x, -4.72, 13.6 + (x == 2.5 ? 1 : 0)]) niche(); }
    translate([0, -4.75, 0]) { translate([0, 0, 21.6]) scale([1.5, 1.5, 1.35]) niche(); }
    for (i = [0 : 8]) translate([(i - 4) * 0.62, -4.72, 0]) if (i != 4) box([-0.09, -0.12, 16.9 - abs(i - 4) * 0.15], [0.09, 0.1, 21.2 - abs(i - 4) * 0.65]);
  }
}
// Stage after stage, each narrower than the last: a room with a glazed window, then tall open windows, then the crown.
part("tower") {
  openings() {
    material(WALL) box([-3.3, -3.3, 18.4], [3.3, 3.3, 31.4]);
    for (turn = [0 : 90 : 270]) rotate(turn) translate([0, -3.3, 22.9]) traceried("pointed", 2.1, 5.2, 0.4, ring = WALL, ring_width = 0.35);
  }
  material(WALL) {
    for (x = [-1, 1], y = [-1, 1]) translate([x * 3.25, y * 3.25, 0]) { box([-0.75, -0.75, 18], [0.75, 0.75, 31.4]); for (a = [-1, 1]) for (b = [-1, 1]) if (a == x || b == y) translate([a * 0.6, b * 0.6, 0]) turret(0.4, 18, 24.4, 27.6, 4); }
    for (turn = [0 : 90 : 270]) rotate(turn) { for (s = [-1, 1]) { translate([s * 1.6, -3.4, 0]) turret(0.4, 18.5, 27.4, 30, 4); translate([s * 2.95, -4.05, 24.6]) niche(); translate([s * 2.95, -4.05, 28]) niche(); } for (i = [0 : 7]) translate([(i - 3.5) * 0.36, -3.35, 0]) box([-0.05, -0.1, 28.9], [0.05, 0.1, 31.2]); }
    gallery(3.8, 31.5);
    for (x = [-1, 1], y = [-1, 1]) translate([x * 3.65, y * 3.65, 0]) turret(0.8, 31, 33.2, 36.2);
  }
  openings() {
    material(WALL) { box([-2.5, -2.5, 31.4], [2.5, 2.5, 41]); for (x = [-1, 1], y = [-1, 1]) translate([x * 2.45, y * 2.45, 0]) box([-0.65, -0.65, 31.4], [0.65, 0.65, 41]); }
    for (turn = [0 : 90 : 270]) rotate(turn) translate([0, -2.5, 32]) traceried("pointed", 1.5, 7, 0.9, ring = WALL, ring_width = 0.3);
  }
  material(WALL) {
    for (turn = [0 : 90 : 270]) rotate(turn) { rotate([90, 0, 0]) translate([0, 0, 2.6]) linear_extrude(0.3) difference() { polygon([[-1.35, 37.6], [1.35, 37.6], [0, 41]]); translate([0, 36]) arch("pointed", 1.6, 3.2); } for (s = [-1, 1]) { translate([s * 1.25, -2.65, 0]) turret(0.34, 31.5, 37.4, 39.8, 4); for (z = [33.6, 37]) translate([s * 2.45, -3.1, z]) niche(); translate([s * 2.9, -2.9, 0]) turret(0.36, 31.5, 37, 39, 3); } }
    gallery(2.75, 41);
    for (x = [-1, 1], y = [-1, 1]) translate([x * 2.85, y * 2.85, 0]) { translate([0, 0, 39.4]) cylinder(r1 = 0.2, r2 = 0.55, h = 1.4, $fn = 8); turret(0.72, 40.6, 42.6, 45); }
  }
  openings() {
    material(WALL) { box([-1.75, -1.75, 40.8], [1.75, 1.75, 45.6]); rotate(22.5) translate([0, 0, 45.5]) cylinder(r = 1.5, h = 6, $fn = 8); }
    for (turn = [0 : 90 : 270]) rotate(turn) { translate([0, -1.75, 41.5]) traceried("pointed", 0.75, 3.4, 0.5, ring = WALL, ring_width = 0.2); translate([0, -1.38, 46.4]) opening("pointed", 0.45, 2, 0.3, fill = "shadow", ring = WALL, ring_width = 0.14); }
  }
  material(WALL) {
    for (x = [-1, 1], y = [-1, 1]) translate([x * 1.75, y * 1.75, 0]) { rotate(45) box([-0.55, -0.55, 41], [0.55, 0.55, 45.4]); turret(0.75, 44, 46.6, 50.2); }
    for (turn = [0 : 90 : 270]) rotate(turn) { rotate([90, 0, 0]) translate([0, 45, 1.4]) linear_extrude(0.5) polygon([[-1.3, 0], [1.3, 0], [0, 1.9]]); translate([0, -1.45, 46.9]) niche(); }
    // The highest gallery that visitors climb to, and the spire.
    rotate(22.5) { translate([0, 0, 50.3]) cylinder(r1 = 1.45, r2 = 1.95, h = 0.8, $fn = 8); translate([0, 0, 51.05]) cylinder(r = 1.95, h = 0.25, $fn = 8); }
    for (turn = [0 : 45 : 315]) rotate(turn) translate([-0.74, -1.72, 0]) pierced(1.48, 51.3, 0.9);
    for (turn = [45 : 90 : 315]) rotate(turn) translate([1.75, 0, 0]) turret(0.36, 51, 52.4, 54, 3);
    rotate(22.5) translate([0, 0, 51.2]) cylinder(r = 1.1, h = 2.4, $fn = 8);
    for (turn = [0 : 45 : 315]) rotate(turn) translate([1.05, 0, 0]) turret(0.32, 51.3, 53.8, 55.6, 3);
    rotate(22.5) translate([0, 0, 53.5]) cylinder(r1 = 1.12, r2 = 0.08, h = 7.2, $fn = 8);
    for (turn = [0 : 45 : 315], i = [0 : 8]) let (up = (i + 0.5) / 9.6) rotate(turn + 22.5) translate([1.12 * (1 - up) + 0.05, 0, 53.5 + 7.2 * up]) box([-0.05, -0.06, -0.08], [0.15, 0.06, 0.1]);
    translate([0, 0, 60.5]) sphere(r = 0.2, $fn = 8);
    translate([0, 0, 60.6]) cylinder(r1 = 0.1, r2 = 0.03, h = 0.5, $fn = 6);
  }
}
// Sir Walter Scott, seated with a book, and his dog Maida beside him.
part("statue") material("white-paint") translate([0, 0, FLOOR]) {
  box([-1.6, -1.6, 0], [1.6, 1.6, 0.4]);
  box([-1.3, -1.3, 0.3], [1.3, 1.3, 1]);
  translate([0, 0.1, 1]) scale(1.75) seated();
  translate([-0.95, -0.35, 1]) { scale([0.55, 1, 0.5]) translate([0, 0, 0.5]) sphere(r = 0.62, $fn = 10); translate([0, -0.6, 0.62]) scale([0.7, 1.25, 0.8]) sphere(r = 0.24, $fn = 8); }
}

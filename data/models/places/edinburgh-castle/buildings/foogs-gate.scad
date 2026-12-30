// Foog’s Gate and the cisterns. Lengths are in metres, and zero is 128 m above sea level at the point in the building file.
// Sizes are read off the laser survey unless a comment says otherwise.

use <openheritage-1.scad>

WALL = "coursed-golden-rubble";
BASE = -5;

// A row of merlons along a wall from one point to another, with the outside on the right. They stand on `low`.
module merlons(from, to, low, high, wide = 1.1, gap = 0.7, thick = 0.45) {
  long = norm(to - from);
  count = max(1, round((long + gap) / (wide + gap)));
  each_one = (long - (count - 1) * gap) / count;
  stand(from, to) material(WALL) for (i = [0 : count - 1])
    box([i * (each_one + gap), 0, low - 0.05], [i * (each_one + gap) + each_one, thick, high]);
}

// A pitched roof between two gables that stand a little above it. The ridge runs along "x" or "y".
module gabled(from, to, eaves, ridge, along = "x", proud = 0.25, thick = 0.45, ends = [1, 1], base = BASE, stone = WALL) {
  house(from, to, eaves - 0.12, ridge - 0.12, walls = stone, roof = "slate", along = along, overhang = 0.12, base = base);
  size = to - from;
  half = (along == "x" ? size[1] : size[0]) / 2;
  long = along == "x" ? size[0] : size[1];
  translate((from + to) / 2) rotate(along == "x" ? 0 : 90) for (end = [0, 1]) if (ends[end] == 1)
    material(WALL) translate([end == 0 ? -long / 2 : long / 2 - thick, 0, 0]) rotate([90, 0, 90]) linear_extrude(thick)
      polygon([[-half - 0.1, base], [half + 0.1, base], [half + 0.1, eaves + proud], [0, ridge + proud], [-half - 0.1, eaves + proud]]);
}
module stack(at, size, low, high, pots = 3) {
  material(WALL) box([at[0] - size[0] / 2, at[1] - size[1] / 2, low], [at[0] + size[0] / 2, at[1] + size[1] / 2, high]);
  material(WALL) box([at[0] - size[0] / 2 - 0.1, at[1] - size[1] / 2 - 0.1, high - 0.3], [at[0] + size[0] / 2 + 0.1, at[1] + size[1] / 2 + 0.1, high - 0.1]);
  long = size[0] > size[1];
  material("clay-pot") for (i = [0 : 1 : pots - 1]) let (d = (i - (pots - 1) / 2) * max(size[0], size[1]) / pots)
    translate([at[0] + (long ? d : 0), at[1] + (long ? 0 : d), high - 0.11]) cylinder(d1 = 0.32, d2 = 0.26, h = 0.6, $fn = 8);
}

// Steps up both sides of each gable, for a roof whose ridge runs along x or y.
module crow_steps(from, to, eaves, ridge, along = "x", thick = 0.55, ends = [1, 1], count = 7) {
  size = to - from;
  half = (along == "x" ? size[1] : size[0]) / 2;
  long = along == "x" ? size[0] : size[1];
  translate((from + to) / 2) rotate(along == "x" ? 0 : 90) for (end = [0, 1]) if (ends[end] == 1) translate([end == 0 ? -long / 2 - 0.05 : long / 2 + 0.05 - thick, 0, 0])
    material(WALL) for (i = [0 : count]) let (y = half * (1 - i / (count + 0.6))) box([0, -y - 0.1, eaves - 0.3], [thick, y + 0.1, eaves + 0.35 + i * (ridge - eaves) / (count + 0.6)]);
}

// Rows of windows on a wall that runs between two points, with the outside on the right.
module windows(from, to, along, sills, wide, high, fill = "sash-window", kind = "flat", ring = undef, ring_width = 0.16) stand(from, to) for (x = along, z = sills)
  translate([x, 0, z]) opening(kind, wide, high, 0.15, fill = fill, sides = is_undef(ring) ? WALL : ring, ring = ring, ring_width = ring_width);

// The lower wall in front faces west and has holes for guns and muskets. Behind it stand a round tank and a tower in the
// shape of a cross, which held water for putting out fires. The gate is in the wall that goes on from the tower.
FRONT = [[-0.4, 17.8], [-2.6, 9], [-5.6, 0.2], [-8.4, -10.4]];
TOPS = [6.9, 6.7, 5.6];
TANK = [1.8, 5.2];
TRIM = "sooty-stone";

module slit(wide, high) opening("flat", wide, high, 0.5, fill = "shadow", ring = TRIM, ring_width = 0.16);
part("wall") {
  for (i = [0 : 2]) let (a = FRONT[i], b = FRONT[i + 1], long = norm(b - a)) {
    openings() {
      stand(a, b) material(WALL) box([-0.05, 0, BASE - 1], [long + 0.05, 1.2, TOPS[i]]);
      stand(a, b) for (x = [[1.3, 2.5, 3.7, 7, 7.8, 8.5], [2.7, 3.9, 4.9, 5.7, 8], [0.4, 1.5, 9.6]][i]) translate([x, 0, TOPS[i] - 1.7]) slit(0.28, 0.8);
      stand(a, b) for (x = [[5.3], [1.4, 6.7], [7.2]][i]) translate([x, 0, TOPS[i] - 1.85]) opening("flat", 1.15, 0.95, 0.8, fill = "shadow", ring = TRIM, ring_width = 0.2, proud = 0.06);
    }
    stand(a, b) material(TRIM) box([-0.1, -0.1, TOPS[i] - 0.02], [long + 0.1, 1.3, TOPS[i] + 0.13]);
  }
  material("paving") translate([0, 0, BASE]) linear_extrude(11.4) polygon([[0.3, 17.6], [7.8, 12.7], [5.5, 9], [-1.6, 8.4]]);
  merlons([-0.6, 17], [-2.5, 9.6], 6.9, 7.7, 1.4, 0.5);
}
part("tank") translate([TANK[0], TANK[1], 0]) {
  openings() {
    material(WALL) translate([0, 0, BASE]) cylinder(r = 5.1, h = 9.8 - BASE, $fn = 48);
    rotate(-47) translate([5.08, 0, 3.4]) rotate(90) opening("flat", 1.15, 2.3, 0.4, fill = "navy-door", ring = TRIM, ring_width = 0.25);
    for (a = [-44, 37, 170, 215]) rotate(a) translate([5.08, 0, 6.8]) rotate(90) slit(0.3, 0.75);
  }
  material(TRIM) translate([0, 0, 8.7]) cylinder(r = 5.25, h = 0.3, $fn = 48);
  material("lead") translate([0, 0, 9.85]) cylinder(r = 4.7, h = 0.1, $fn = 48);
  material(WALL) difference() { translate([0, 0, 8.9]) cylinder(r = 5.15, h = 1.6, $fn = 48); translate([0, 0, -1]) cylinder(r = 4.65, h = 20, $fn = 48); for (i = [0 : 7]) rotate(i * 45) translate([4, -0.15, 10]) cube([2, 0.3, 2]); }
  // A rounded coping that follows the battlements down into the gaps.
  material("sooty-stone") {
    difference() { translate([0, 0, 10.48]) rotate_extrude($fn = 48) translate([4.9, 0]) scale([1, 0.4]) circle(r = 0.3, $fn = 10); for (i = [0 : 7]) rotate(i * 45) translate([4, -0.15, 10]) cube([2, 0.3, 2]); }
    for (i = [0 : 7]) rotate(i * 45) translate([4.62, -0.15, 9.98]) cube([0.56, 0.3, 0.12]);
  }
}
part("cells") translate([1, -6, 0]) rotate(-17) {
  // Walls round four open cells, with a taller piece standing out from the middle of each side. A square recess with
  // a frame is in the south face, near the west corner.
  openings() {
  difference() {
    union() {
      material(WALL) box([-7.4, -7, BASE], [5.4, 5, 9.7]);
      material(WALL) { box([-3.4, -7.8, BASE], [1.4, 5.8, 10.7]); box([-8.2, -3.4, BASE], [6.2, 1.4, 10.7]); }
    }
    material(WALL) for (x = [-6.6, -0.6], y = [-6.2, -0.6]) box([x, y, 6.5], [x + 5.2, y + 4.8, 12]);
  }
  stand([-7.4, -7], [-3.4, -7]) translate([1.6, 0, 3.7]) opening("flat", 1.2, 1, 0.3, sides = WALL, ring = TRIM, ring_width = 0.18, proud = 0.06);
  }
  for (b = [[-7.5, -7.1, -3.4, -6.5], [1.4, -7.1, 5.5, -6.5]]) material(TRIM) box([b[0], b[1], 9.65], [b[2], b[3], 9.85]);
  material(TRIM) { box([-3.5, -7.9, 10.65], [1.5, -7.2, 10.85]); box([-8.3, -3.5, 10.65], [-7.6, 1.5, 10.85]); }
}
part("gate") {
  A = [0.6, -13.6]; B = [6.1, -15.5]; C = [11.7, -17.5]; D = [12.7, -27];
  openings() {
    stand(A, B) material(WALL) box([0, 0, -2], [norm(B - A) + 0.05, 1.1, 6.1]);
    stand(A, B) translate([0.9, 0, 2.6]) slit(0.25, 0.8);
    stand(A, B) translate([3.1, 0, 0.6]) opening("pointed", 2.9, 3.7, 3, sides = "darkened-stone", ring = WALL, ring_width = 0.42, proud = 0.12, rise = 1.7);
  }
  stand(A, B) material(TRIM) { box([0.7, -0.18, 5.05], [5.4, 0.1, 5.25]); box([-0.05, -0.1, 6.05], [norm(B - A) + 0.05, 1.2, 6.2]); }
  openings() {
    stand(B, C) material(WALL) box([0, 0, -2], [norm(C - B), 1.1, 5.2]);
    stand(B, C) for (x = [1, 3.4, 5.2]) translate([x, 0, 3.4]) slit(0.3, 0.9);
  }
  stand(B, C) material(TRIM) box([0, -0.1, 5.15], [norm(C - B) + 0.1, 1.2, 5.3]);
  openings() {
    stand(C, D) material(WALL) box([0, 0, -2], [norm(D - C), 1.1, 5.2]);
    stand(C, D) for (x = [1.5, 4, 6.5]) translate([x, 0, 3.4]) slit(0.3, 0.9);
  }
}
// The gate and its walls stand on bare rock, which shows below them. Each piece is [x, y, height, size].
part("rock") material("crag") for (i = [0 : len(CRAG) - 1], m = [0 : 3]) let (b = CRAG[i], s = rands(-0.8, 0.8, 3, 90 + i * 5 + m), c = [b[0] + s[0] * b[3] * 0.7, b[1] + s[1] * b[3] * 0.7, b[2] - abs(s[2]) * 0.5, b[3] * 0.7], r = rands(-1, 1, 24, 40 + i * 5 + m))
  translate([c[0], c[1], c[2]]) hull() for (k = [0 : 7])
    translate([c[3] * (cos(k * 45) + 0.2 * r[k]), c[3] * (sin(k * 45) + 0.2 * r[k + 8]), c[3] * (k % 2 == 0 ? 0.3 : -0.5) + 0.25 * r[k + 16]]) scale([1, 1, 1.3]) sphere(r = 0.45, $fn = 7);
CRAG = [
  [-7, 0.7, -2.9, 2.0], [-7.8, -2.4, -2.5, 2.3], [-7.8, -5.4, -0.9, 2.8], [-8.8, -8, -1.2, 2.8], [-9, -10.4, -1.2, 2.7], [-8.2, -11.8, -0.8, 2.5],
  [-6.6, -1.3, -0.9, 2.0], [-7.8, -6.8, 0.4, 2.6], [-5.8, 1.8, -1.2, 1.8], [-5, 4.8, -2.1, 1.5], [-3.6, 12.6, -2.8, 1.8], [-3, 15.6, -3.4, 1.9], [-4.2, 10, -2.7, 1.5],
  [9.6, -18.4, 1.7, 1.4], [10.9, -19.6, 1.9, 1.5], [11.2, -21.6, 1.8, 1.5], [11.8, -23.6, 1.3, 1.4],
  [-5.8, -10.2, 0.9, 2.4], [-5.4, -12.6, 0.8, 2.3], [-3.8, -14.4, 0.9, 2.2], [-1.8, -15.6, 1.2, 1.9], [-6.4, -13.6, -0.1, 2.3],
  [7.5, -17.3, 1.4, 2.0], [8.5, -18, 1.4, 2.0], [10, -18.8, 1.4, 2.0],
];
part("house") translate([1.7, 19.9, 0]) rotate(-33.5) {
  openings() {
    union() { gabled([0, -2.6], [8.9, 2.6], 7.2, 11.2, proud = 0.1); crow_steps([0, -2.6], [8.9, 2.6], 7.2, 11.2, count = 9); }
    stand([0, 2.6], [0, -2.6]) translate([2.6, 0, 7.4]) opening("flat", 0.85, 1.7, 0.2, fill = "sash-window", ring = TRIM);
    stand([8.9, 2.6], [0, 2.6]) for (x = [2, 6.4]) translate([x, 0, 4.4]) opening("flat", 0.95, 1.7, 0.2, fill = "sash-window", ring = TRIM);
    stand([8.9, -2.6], [8.9, 2.6]) translate([2.6, 0, 3.8]) opening("flat", 1.1, 2.3, 0.2, fill = "door", ring = TRIM);
  }
  stack([0.6, 0], [1, 1.3], 10.5, 12, 0);
}

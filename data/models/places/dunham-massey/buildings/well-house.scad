// The well house: a tiny brick house of two storeys with a round window in each gable. The Bark House leans on one side of it.
// Lengths are in metres. x runs along the ridge. The house is from the laser survey, and the Bark House from a photograph.

use <openheritage-1.scad>

FROM = [-1.5, -1.7];
TO = [1.5, 1.7];
EAVES = 4.4;
RIDGE = 5.6;

part("well-house") {
  openings() {
    house(FROM, TO, EAVES, RIDGE, walls = "limewashed-brick", roof = "stone-slate", overhang = 0.1, base = -0.4);
    stand([FROM[0], TO[1]], FROM) translate([1.7, 0, 0.05]) opening("segmental", 0.85, 1.95, depth = 0.15, fill = "navy-door", ring = "darkened-stone", ring_width = 0.14);
  }
  for (end = [[[FROM[0], TO[1]], FROM], [[TO[0], FROM[1]], TO]]) stand(end[0], end[1]) translate([1.7, 0, 3.75]) {
    material("darkened-stone") slab(0.05, 0.06) circle(0.45, $fn = 28);
    material("lattice-window") slab(0.05, 0.08) circle(0.31, $fn = 28);
  }
}

// Climbing leaves: a round tuft at each of these points, which grow into one another
module climbs(points, size, seed) { r = rands(0.5, 1.4, len(points), seed); material("climbing-leaves") for (i = [0 : len(points) - 1]) translate(points[i]) rotate([130 * r[i], 40 * r[i], 360 * r[i]]) scale([1.15, 0.9, 0.6]) sphere(size * r[i], $fn = 7); }

// ---------- the Bark House

BACK = FROM[1] - 0.05;
PLAN = [[-4.1, BACK], [-4.1, -3.65], [-2.6, -5.1], [-0.2, -5.1], [1.45, -3.8], [1.45, BACK]];
TOP = 4.65;
// A tree trunk that bends as it goes up
module trunk(at, r, seed, high = TOP - 0.02) let (bend = rands(-0.2, 0.2, 12, seed)) for (k = [0 : 4]) hull() for (j = [k, k + 1])
  translate([at[0] + (j == 0 || j == 5 ? 0 : bend[2 * j]), at[1] + (j == 0 || j == 5 ? 0 : bend[2 * j + 1]), -0.3 + (high + 0.3) * j / 5]) cylinder(r = r * (j == 0 ? 1.35 : j == 1 ? 1.05 : 0.9 + bend[j]), h = 0.03, $fn = 9);
part("bark-house") {
  material("bark") {
    for (i = [1 : 4]) trunk(PLAN[i], 0.145, 30 + i);
    trunk([PLAN[1][0] + 0.45, PLAN[1][1] + 0.3], 0.12, 41, 2.6);
    // The back is covered with strips of bark, some long and some short
    box([-4.1, BACK - 0.08, -0.3], [1.45, BACK, TOP]);
    for (i = [0 : 24], k = [0 : 2]) let (cut = 1.2 + 0.7 * sin(i * 77)) box([-4.05 + 0.232 * i, BACK - 0.12 - 0.02 * ((i + k) % 3), k == 0 ? -0.2 : cut + 1.3 * (k - 1) + 0.02], [-4.05 + 0.232 * i + 0.21, BACK - 0.07, min(TOP - 0.05, cut + 1.3 * k)]);
    // Branches laid in chevrons between the trunks, under an arch
    for (i = [0 : 4]) stand(PLAN[i], PLAN[i + 1]) sticks(norm(PLAN[i + 1] - PLAN[i]), 50 + i);
  }
  // The seat, with a back in three arches, in paler wood
  material("silvered-timber") {
    translate([-1.8, BACK - 1.15, 0.38]) {
      box([-0.8, 0, 0.42], [0.8, 0.5, 0.48]);
      for (x = [-0.75, 0.7], y = [0, 0.45]) box([x, y, 0], [x + 0.05, y + 0.05, y == 0 ? 0.68 : 0.9]);
      for (x = [-0.75, 0.7]) box([x, 0, 0.66], [x + 0.05, 0.5, 0.71]);
      translate([0, 0.48, 0.5]) for (x = [-0.5, 0, 0.5]) translate([x, 0, x == 0 ? 0.12 : 0]) slab(0.05) { difference() { arch("round", 0.5, 0.55); translate([0, -0.05]) arch("round", 0.42, 0.55); } for (t = [-40, 0, 40]) rotate(t) translate([-0.015, 0]) square([0.03, 0.45]); }
    }
  }
  // The dark behind the branches
  material("shadow") for (i = [0 : 4]) stand(PLAN[i], PLAN[i + 1]) slab(0.04, 0) under_arch(norm(PLAN[i + 1] - PLAN[i]));
  material("paving") linear_extrude(0.4) offset(0.3) polygon(PLAN);
  material("lead") translate([0, 0, TOP]) linear_extrude(0.1) offset(0.12) polygon(PLAN);
  // Ivy hangs over the arch in front and grows up the corner of the well house
  r = rands(0, 1, 4800, 9);
  climbs(concat(
    [for (i = [0 : 169]) let (t = r[i], a = lerp2(t)) [a[0] + 0.25 * (r[i + 1200] - 0.5), a[1] - 0.12 - 0.35 * r[i + 2400], 3.3 - 0.95 * r[i + 3600] + 0.2 * sin(t * 180) - 0.35 * pow(2 * t - 1, 2)]],
    [for (i = [0 : 69]) [1.5 + 0.25 * r[i], BACK - 0.3 - 0.7 * r[i + 400], 0.1 + 4.3 * r[i + 800]]]), 0.27, 33);
}
// The big shrub on the right, in front of the well house
b = rands(0, 1, 900, 71);
part("bark-house") for (green = [["climbing-leaves", 0], ["hedge", 1]]) material(green[0]) for (i = [green[1] : 2 : 229]) let (a = 360 * b[i], up = b[i + 230], out = 1.35 * sqrt(1 - pow(up * 0.95, 2.5)) * (0.75 + 0.3 * b[i + 460]))
  translate([3.4 + 1.25 * out * cos(a), -4.4 + out * sin(a), 0.25 + 2.3 * up]) rotate([130 * b[i], 40, a]) scale([0.3, 0.2, 0.25] * (0.7 + 0.7 * b[i + 600])) sphere(1, $fn = 6);
// Along the front, from the second trunk to the corner of the well house
function lerp2(t) = let (p = [PLAN[2], PLAN[3], PLAN[4], PLAN[5]], k = min(2, floor(t * 3)), f = t * 3 - k) p[k] * (1 - f) + p[k + 1] * f;
module under_arch(long) polygon([[0, TOP - 0.02], [0, TOP - 2.3], [long * 0.12, TOP - 1.85], [long * 0.3, TOP - 1.5], [long * 0.5, TOP - 1.35], [long * 0.7, TOP - 1.5], [long * 0.88, TOP - 1.85], [long, TOP - 2.3], [long, TOP - 0.02]]);
module sticks(long, seed) let (r = rands(0, 1, 60, seed)) intersection() {
  slab(0.36, 0.24) under_arch(long);
  for (side = [0, 1], k = [0 : 18]) let (q = r[k + 30 * side]) translate([long / 2, -0.08 * q, TOP - 3.1 + 0.165 * k + 0.03 * q]) rotate([0, (side == 0 ? -1 : 1) * (58 + 10 * q), 0]) translate([0, -0.03, 0]) cylinder(r1 = 0.075 - 0.015 * q, r2 = 0.05 + 0.015 * q, h = long, $fn = 6);
}

// Camera Obscura. Lengths are in metres, and zero is 98.5 m above sea level at the point in the building file.
// Sizes are read off the laser survey unless a comment says otherwise.

use <openheritage-1.scad>

WALL = "darkened-stone";
// Rows of windows on a wall that runs between two points, with the outside on the right.
module windows(from, to, along, sills, wide, high, fill = "sash-window", kind = "flat", ring = undef, ring_width = 0.16) stand(from, to) for (x = along, z = sills)
  translate([x, 0, z]) opening(kind, wide, high, 0.15, fill = fill, sides = is_undef(ring) ? WALL : ring, ring = ring, ring_width = ring_width);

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

BASE = -2;
TOP = 19.4;                  // where the brackets under the parapet begin
// An old house of dark brown-grey stone, raised by Maria Short in the 1850s. Its side along the street is harled white below.
// Drawn from photographs commons-73772294, from the west, and commons-27383837, from the east.
module brackets(from, to, z) stand(from, to) let (long = norm(to - from), n = round(long / 0.8)) for (i = [0 : n - 1]) hull() { box([(i + 0.5) * long / n - 0.2, -0.38, z], [(i + 0.5) * long / n + 0.2, 0.05, z + 0.4]); box([(i + 0.5) * long / n - 0.2, -0.05, z - 0.3], [(i + 0.5) * long / n + 0.2, 0.05, z]); }
// A little round turret on a corner, on rings that step out.
module corner_turret(x, y) translate([x, y, 0]) {
  for (i = [0 : 4]) translate([0, 0, TOP - 1.1 + i * 0.24]) cylinder(r1 = 0.25 + i * 0.16, r2 = 0.4 + i * 0.16, h = 0.25, $fn = 16);
  translate([0, 0, TOP]) cylinder(r = 0.92, h = 1.8, $fn = 16);
  translate([0, 0, TOP + 0.05]) cylinder(r = 1, h = 0.16, $fn = 16);
  for (a = [0 : 60 : 300]) rotate(a) translate([0.72, 0, TOP + 2]) cube([0.36, 0.5, 0.5], center = true);
}
rotate(7) {
  openings() {
    union() {
      material(WALL) { box([-1.2, 1.9, BASE], [10.6, 9.5, 19.9]); box([-1.2, 9.4, BASE], [9.6, 14, 17]); }
      material("cream-paint") box([-1.2, 1.82, 0.2], [10.45, 2, 13.4]);
    }
    windows([-1.3, 1.82], [10.4, 1.82], [1.6, 4.1, 6.6, 9.3], [4.4, 7.2, 10], 0.8, 1.5, ring = undef);
    windows([-1.3, 1.9], [10.4, 1.9], [1.6, 4.1, 6.6, 9.3], [15], 1, 1.9, ring = "sooty-stone");
    windows([-1.2, 9.4], [-1.2, 2.4], [3.6], [7.8, 11.5, 15.5], 1.05, 2.3, ring = "sooty-stone");
    windows([-1.2, 9.4], [-1.2, 2.4], [3.6], [5.8], 1.05, 0.95, ring = "sooty-stone");
    windows([-1.2, 14], [-1.2, 9.4], [2.4], [7.8, 11.5, 14.6], 1, 1.7, ring = "sooty-stone");
    translate([-1.2, 5.9, 0.1]) rotate(-90) opening("flat", 1.2, 2.8, 0.4, fill = "shadow", ring = "ashlar", ring_width = 0.25);
    translate([-1.2, 3.2, 0.1]) rotate(-90) opening("flat", 1.7, 2.8, 0.4, fill = "shadow", ring = WALL, ring_width = 0.2);
    translate([7.8, 1.82, 0.1]) opening("flat", 1.2, 2.3, 0.3, fill = "door", ring = "ashlar");
    windows([10.6, 1.9], [10.6, 9.5], [2], [15.4], 1.3, 1.6, ring = "sooty-stone");
  }
  // A carved gable and a sign over the way in, and a stone balcony with battlements on the corner beside it.
  translate([-1.2, 5.9, 3]) rotate(-90) { material("white-paint") box([-1, -0.12, 0.2], [1, 0.05, 0.65]); material("carved-stone") slab(0.05, 0.25) { translate([0, 0.8]) polygon([[-1, 0], [1, 0], [0.95, 0.5], [0, 1.4], [-0.95, 0.5]]); } }
  material(WALL) { box([-2.1, 1.5, 3.4], [-1.1, 4.6, 4.5]); box([-2.1, 1.4, 3.4], [0.2, 2, 4.5]); for (y = [1.5 : 0.75 : 4.2]) box([-2.1, y, 4.45], [-1.8, y + 0.42, 4.95]); for (y = [1.8 : 0.7 : 4.4]) box([-1.9, y, 3.1], [-1.1, y + 0.3, 3.45]); }
  // A stone bay high on the corner.
  material(WALL) { box([-2, 2.3, 15.6], [-1.1, 3.8, 17.7]); hull() { box([-1.9, 2.4, 15.6], [-1.1, 3.7, 15.7]); box([-1.3, 2.7, 15], [-1.1, 3.4, 15.1]); } }
  material("sash-window") box([-2.05, 2.65, 16.1], [-1.9, 3.45, 17.3]);
  // The parapet stands out on little stone brackets, with a turret at three corners. The east wall is plain.
  material(WALL) {
    brackets([-1.2, 9.5], [-1.2, 1.9], TOP); brackets([-1.2, 1.9], [10.6, 1.9], TOP); brackets([-1.2, 14], [-1.2, 9.5], 16.6);
    for (x = [-1.2, 10.2]) corner_turret(x, 2.1);
    corner_turret(-1.2, 9.2);
    box([10.3, 4.6, 19.8], [10.65, 9.5, 20.9]); box([10.25, 4.5, 20.85], [10.75, 9.55, 21]);
    battlements([[-1.2, 14], [-1.2, 9.6]], 0.35, 16.9, 17.7, 18.4, merlon = 0.8, gap = 0.5);
    battlements([[9.6, 9.6], [9.6, 14], [-1.2, 14]], 0.35, 16.9, 17.7, 18.4, merlon = 0.8, gap = 0.5);
  }
  material(WALL) battlements([[-1.5, 8.6], [-1.5, 1.6], [10.4, 1.6]], 0.35, 19.75, 20.3, 20.9, merlon = 0.8, gap = 0.5);
  material(WALL) box([-1.2, 9.2, 19.8], [10.6, 9.55, 20.5]);
  material("lead") { box([-1.2, 1.9, 19.85], [10.4, 9.3, 20]); box([-0.9, 9.6, 16.95], [9.3, 13.7, 17.1]); }
  // A small gabled hut on the terrace, its railing, and three flags.
  material("lead") translate([7.2, 5.4, 20]) { box([-1.4, -1.1, 0], [1.4, 1.1, 1]); hull() { box([-1.5, -1.2, 1], [1.5, 1.2, 1.05]); box([-1.5, -0.05, 1.9], [1.5, 0.05, 1.95]); } }
  material("black-iron") for (z = [20.7, 21.1]) { bar([-1.1, 9.1, z], [10.4, 9.1, z], 0.05); bar([10.4, 2.4, z], [10.4, 4.6, z], 0.05); }
  for (p = [[-0.6, 8.4], [10.1, 2.6], [10.1, 9]]) translate([p[0], p[1], 20]) { material("white-paint") cylinder(r = 0.05, h = 4.4, $fn = 6); material("blue-paint") translate([0, 0, 3]) box([0, -0.02, 0], [1.4, 0.02, 0.95]); material("white-paint") for (s = [[3.05, 3.9], [3.9, 3.05]]) bar([0.05, 0, s[0]], [1.35, 0, s[1]], 0.12); }
  // The timber room that turns the picture of the city down on to a table: white boards with black strips, a white parapet
  // that stands out round it, a dark storey of shingles, and a dark dome with the lens in its lantern.
  translate([1.6, 5.1, 0]) scale([1.15, 1.15, 1]) rotate(22.5) {
    material("white-paint") { translate([0, 0, 19.9]) cylinder(r = 2.4, h = 3.2, $fn = 8); translate([0, 0, 22.95]) cylinder(r = 2.62, h = 0.7, $fn = 8); }
    for (a = [0 : 45 : 315]) rotate(a) {
      half = 2.62 * sin(22.5); face = 2.62 * cos(22.5);
      material("white-paint") rotate(22.5) for (s = [-1, 1]) box([face - 0.2, s > 0 ? half - 0.45 : -half, 23.6], [face, s > 0 ? half : -half + 0.45, 24.15]);
      material("black-iron") {
        bar([2.4, 0, 19.9], [2.4, 0, 23], 0.13); bar([2.62, 0, 22.95], [2.62, 0, 24.2], 0.1);
        rotate(22.5) { for (y = [-0.55, 0, 0.55]) box([2.2, y - 0.04, 19.9], [2.26, y + 0.04, 22.9]); for (y = [-0.75, -0.25, 0.25, 0.75]) box([2.1, y - 0.1, 22.65], [2.42, y + 0.1, 22.95]); box([face - 0.1, -half, 22.9], [face + 0.03, half, 23.02]); for (s = [-1, 1]) { box([face - 0.05, s * (half - 0.45) - 0.05, 23], [face + 0.03, s * (half - 0.45) + 0.05, 24.2]); box([face - 0.2, s * (half - 0.22) - 0.25, 24.12], [face + 0.05, s * (half - 0.22) + 0.25, 24.2]); } box([face - 0.2, -half + 0.45, 23.58], [face + 0.04, half - 0.45, 23.66]); }
      }
    }
    material("dark-timber") translate([0, 0, 23.6]) cylinder(r = 1.85, h = 1.3, $fn = 8);
    material("black-iron") { translate([0, 0, 24.8]) turned([[2.05, 0], [2, 0.08], [1.72, 0.3], [1.6, 0.65], [1.45, 1.1], [1.1, 1.6], [0.6, 1.88], [0.3, 1.95], [0.3, 2.4], [0.36, 2.45], [0.3, 2.52], [0, 2.55]], 24); translate([0, 0, 27.3]) box([-0.25, -0.06, 0], [0.2, 0.06, 0.35]); }
  }
}

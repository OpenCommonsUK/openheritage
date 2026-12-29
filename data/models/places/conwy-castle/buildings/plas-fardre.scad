use <openheritage-1.scad>
// Plas Fardre, the white house with three gables below the castle. x is to the right as you look at the front, and minus y is
// the front, in metres from the left corner of the front. Heights are metres above sea level, and the last line takes 12 from
// them. The walls and roofs are measured from the laser survey of 2021, and the windows and trim are from photographs.

WALL = "white-render";
TRIM = "black-boards";
WIDE = 14.4;
DEEP = 8.4;
GABLES = [[3.3, 3.1, 20, 23.3], [7.4, 1.45, 20.9, 22.5], [11.6, 2.9, 20, 23.4]];  // middle, half of the width, eaves and ridge
BACK = [[3.4, 2.9, 20, 23.2], [12.6, 1.9, 20.8, 23]];

module sash(w = 1.1, h = 1.5) opening("flat", w, h, depth = 0.12, fill = "sash-window", sides = "white-paint", ring = TRIM, ring_width = 0.14, proud = 0.03, sill = TRIM);
module end_of(g) polygon([[-g[1], 10], [g[1], 10], [g[1], g[2]], [0, g[3]], [-g[1], g[2]]]);

// The slates over a gable, back to the main ridge. `trim` adds the carved boards at the edge.
module gable_roof(g, long, trim) {
  material("slate") translate([0, long, 0]) rotate([90, 0, 0]) linear_extrude(long + 0.35)
    polygon([[-g[1] - 0.3, g[2] - 0.25], [0, g[3] + 0.15], [g[1] + 0.3, g[2] - 0.25], [g[1] + 0.3, g[2] - 0.4], [0, g[3]], [-g[1] - 0.3, g[2] - 0.4]]);
  if (trim) material(TRIM) {
    for (s = [-1, 1]) translate([0, -0.32, 0]) rotate([90, 0, 0]) linear_extrude(0.08) polygon([[0, g[3] + 0.05], [0, g[3] - 0.35], [s * (g[1] + 0.3), g[2] - 0.68], [s * (g[1] + 0.3), g[2] - 0.3]]);
    bar([0, -0.36, g[3] - 0.6], [0, -0.36, g[3] + 0.9], 0.06);
  }
}

// A square bay window, painted black and white
module bay(x, z, h) translate([x, 0, z]) {
  material(TRIM) for (t = [-0.15, h]) box([-1.05, -0.5, t], [1.05, 0, t + 0.15]);
  material(TRIM) for (p = [-1, 0.85]) box([p, -0.45, 0], [p + 0.15, 0, h]);
  material("sash-window") box([-0.85, -0.42, 0], [0.85, 0, h]);
}

translate([0, 0, -12]) {
  openings() {
    material(WALL) {
      box([0, 0.3, 10], [WIDE, DEEP, 20.4]);
      for (g = GABLES) translate([g[0], 0.4, 0]) rotate([90, 0, 0]) linear_extrude(0.4) end_of(g);
      for (g = BACK) translate([g[0], DEEP + 0.1, 0]) rotate([90, 0, 0]) linear_extrude(0.4) end_of(g);
      box([-4.6, 3.3, 10], [0.1, DEEP, 20.4]);
      for (x = [-4.6, WIDE - 0.4]) translate([x, 4.6, 0]) rotate([90, 0, 90]) linear_extrude(0.4) polygon([[-4.4 + (x < 0 ? 3.1 : 0), 20 + (x < 0 ? 0.6 : 0)], [3.8, 20.3], [0, 23.3]]);
      box([WIDE, 0.8, 10], [17.7, 8, 14.3]);
    }
    for (x = [GABLES[0][0], GABLES[2][0]]) translate([x, 0, 19.4]) sash(1.15, 1.25);
    translate([GABLES[1][0], 0, 19.4]) sash(0.95, 1.2);
    translate([GABLES[1][0], 0, 16]) sash(1, 1.9);
    translate([GABLES[1][0], 0, 11.9]) opening("flat", 1.1, 2.6, depth = 0.25, fill = "dark-timber", sides = TRIM, ring = TRIM, ring_width = 0.18);
    translate([-2.2, 3.3, 17]) sash(1.1, 1.3);
    stand([WIDE, 0], [WIDE, DEEP]) for (x = [2, 6.4], z = [16.8, 19.3]) translate([x, 0, z]) sash(0.7, 1.1);
    stand([-4.6, DEEP], [-4.6, 3.3]) for (z = [16.2, 19.2]) translate([2.6, 0, z]) sash(1, 1.6);
    stand([WIDE, DEEP + 0.1], [-4.6, DEEP + 0.1]) for (x = [3, 7.6, 12, 16.4], z = [16.4]) translate([x, 0, z]) sash(1, 1.5);
  }
  for (x = [GABLES[0][0], GABLES[2][0]]) {
    bay(x, 15.9, 1.9);
    bay(x, 12.5, 1.9);
  }
  material(TRIM) {
    for (x = [0, 5.5, 8.85, WIDE - 0.2]) box([x, -0.03, 11], [x + 0.2, 0.02, 20]);
    box([-4.6, 3.27, 11], [-4.4, 3.32, 20.2]);
    box([WIDE - 0.02, -0.02, 11], [WIDE + 0.03, 0.2, 20]);
  }
  material("slate") translate([-4.8, 4.6, 0]) rotate([90, 0, 90]) linear_extrude(WIDE + 5)
    polygon([[-1.7, 21.8], [0, 23.4], [4.1, 20.15], [4.1, 20], [0, 23.2], [-1.7, 21.65]]);
  material("slate") translate([-4.8, 4.6, 0]) rotate([90, 0, 90]) linear_extrude(4.9) polygon([[-1.65, 20.3], [-1.65, 20.45], [-1, 22.5], [-1, 22.2]]);
  material("slate") translate([0.1, 4.6, 0]) rotate([90, 0, 90]) linear_extrude(WIDE - 0.2) polygon([[-4.5, 20.3], [-1.6, 21.9], [-1.6, 21.7], [-4.5, 20.1]]);
  for (g = GABLES) translate([g[0], 0, 0]) gable_roof(g, 4.6, true);
  for (g = BACK) translate([g[0], DEEP + 0.1, 0]) rotate(180) gable_roof(g, 4, false);
  material("lead") box([WIDE, 0.6, 14.3], [17.9, 8.2, 14.45]);
  translate([6.4, 5.6, 21.8]) chimney([2.4, 0.9], 2.6, stone = "old-red-brick", pots = 5);
}

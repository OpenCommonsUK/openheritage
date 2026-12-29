use <openheritage-1.scad>
// x is east and y is north. Zero is the ground at the front. Sizes are from the laser survey, and the windows and stone from a
// photograph of the north side. The other sides follow it.

// A window with stone round it and between its lights: so many beside each other, and so many above each other
module window(wide, high, many = 2, rows = 2, kind = "flat", hood = false, cusp = false) {
  w = (wide - 0.14 * (many - 1)) / many;
  h = (high - 0.16 * (rows - 1)) / rows;
  material("caen-stone") {
    slab(0.05, 0.08) if (kind == "flat") translate([-wide / 2 - 0.26, -0.26]) square([wide + 0.52, high + 0.52]); else arch(kind, wide + 0.52, high + 0.3);
    box([-wide / 2 - 0.32, -0.18, -0.3], [wide / 2 + 0.32, 0, -0.12]);
    if (hood) for (i = [0 : 4]) box([-wide / 2 - 0.2 + i * (wide + 0.2) / 4, -0.26, high + 0.2], [-wide / 2 + i * (wide + 0.2) / 4, 0, high + 0.42]);
    if (hood) box([-wide / 2 - 0.3, -0.3, high + 0.42], [wide / 2 + 0.3, 0, high + 0.58]);
  }
  material("leaded-panes") slab(0.02, 0.1) intersection() {
    if (kind == "flat") translate([-wide / 2, 0]) square([wide, high]); else arch(kind, wide, high);
    for (i = [0 : many - 1], j = [0 : rows - 1]) translate([-wide / 2 + i * (w + 0.14), j * (h + 0.16)]) if (cusp && j == rows - 1) translate([w / 2, 0]) arch("pointed", w, h, w * 0.6); else square([w, h]);
  }
}
module face(x, y, z, turn = 0) translate([x, y, z]) rotate(turn) children();

WALLS = "buff-ragstone";
function corners(a, b) = [a, [b[0], a[1]], b, [a[0], b[1]]];
// Each block: its two corners, its roof and the top of its battlements
BLOCKS = [
  [[-7.5, 7], [9.5, 14.5], 13.2, 14.2],    // north wing
  [[-7.5, -14], [9.5, -6.2], 13.2, 14.2],  // south wing
  [[-7.2, -7], [2.8, 7.5], 15.1, 16],      // middle
  [[8.4, 2.5], [14.2, 14], 10.7, 12],      // joined to the wall behind
];
for (b = BLOCKS) tower(corners(b[0], b[1]), -2, b[2], b[3] - 0.7, b[3], WALLS, merlon = 1.6, gap = 0.7, thick = 0.45, string = b[2] - 1);
for (z = [1.4, 5.6, 9.4]) {
  for (y = [-10.1, 10.8]) face(-7.5, y, z, -90) window(2.4, 2.2, 3);
  for (y = [-2.8, 0.4, 3.4]) if (z > 2 || y != 0.4) face(-7.2, y, z, -90) window(1.4, 2.2);
  for (x = [-4, 0, 4, 7.6]) { face(x, -14, z) window(x == 0 ? 0.8 : 1.5, 2.2, x == 0 ? 1 : 2); face(x, 14.5, z, 180) window(x == 0 ? 0.8 : 1.5, 2.2, x == 0 ? 1 : 2); }
}
material("caen-stone") for (b = [BLOCKS[0], BLOCKS[1]], x = [b[0][0], b[1][0]], y = [b[0][1], b[1][1]]) translate([x, y, 6]) cube([0.7, 0.7, 12.6], center = true);
face(-7.2, 0.4, 0, -90) { material("caen-stone") slab(0.02, 0.25) arch("pointed", 2.7, 4); material("dark-timber") slab(0.02, 0.29) arch("pointed", 1.7, 3.1); }
TURRETS = [[-7.4, 5.4], [1.6, 5.4], [-7.4, -5.9], [1.6, -5.9]];
for (t = TURRETS) translate([t[0], t[1], 0]) tower([for (a = [22.5 : 45 : 360]) 1.7 * [cos(a), sin(a)]], -2, 18.7, 19.2, 19.8, WALLS, merlon = 0.7, gap = 0.5, thick = 0.35, string = 17.8);
for (y = [-13.4, 13.9]) translate([-1, y, 10]) material("caen-stone") translate([-0.7, -0.6, 0]) cube([1.4, 1.2, 6.2]);

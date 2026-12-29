use <openheritage-1.scad>
// Tower Bridge. x runs along the road from the middle of the river, to the south, and y across it, to the east.
// Zero is sea level, so every height is the one in the laser survey. The outlines of the piers are from OpenStreetMap.
// Windows, arches and colours are from photographs.
WALL = "warm-granite";
DRESSED = "caen-stone";
TOWER = 41;            // the middle of each tower, from the middle of the river
HALF = [5.4, 9.9];     // half of a tower's size, along the bridge and across it
TURRETS = [4.6, 8.9];  // the middles of the round shafts at its corners
GATE = 138.4;          // the middle of each gate on the banks
CHAIN = 9.3;           // how far the chains are from the middle of the road
ROAD = 13.1;           // the height of the road at the towers
PIERS = [[[-43.46, -27.05], [-41.41, -27.88], [-38.34, -26.63], [-36.46, -25.57], [-34.68, -23.9], [-32.89, -21.85], [-32.03, -20.07], [-31.27, -17.99], [-30.76, -15.53], [-30.73, -14.57], [-30.69, -9.11], [-30.66, -5.31], [-30.59, 5.66], [-30.6, 9.82], [-30.53, 16.35], [-31.31, 19.55], [-32.65, 22.2], [-34.12, 24.45], [-35.82, 26.12], [-37.68, 27.39], [-40.09, 28.6], [-41.26, 28.9], [-44.04, 27.82], [-46.03, 26.52], [-47.68, 25.17], [-49.19, 23.56], [-50.37, 21.95], [-51.18, 20.15], [-51.64, 18.5], [-51.85, 16.37], [-51.86, -14.94], [-51.63, -17.6], [-50.6, -20.36], [-49.11, -22.79], [-47.15, -24.86], [-45.5, -26.03]], [[39.11, -27.58], [41.16, -28.25], [44.24, -27.16], [45.92, -25.87], [47.57, -24.26], [49.4, -22.19], [50.26, -20.52], [50.75, -18.7], [51.25, -16.61], [51.4, -13.71], [51.83, 13.01], [51.75, 16.14], [51.25, 19.02], [49.92, 21.67], [48.46, 23.93], [46.75, 25.59], [44.89, 26.86], [42.49, 28.07], [41.31, 28.53], [38.52, 27.29], [36.54, 25.99], [34.88, 24.64], [33.38, 23.03], [32.2, 21.42], [31.39, 19.62], [30.93, 17.96], [30.72, 15.85], [30.68, 9.52], [30.66, 5.49], [30.59, -5.04], [30.56, -8.96], [30.53, -15.08], [31.08, -17.86], [32.28, -20.53], [33.53, -22.68], [35.51, -24.83], [36.82, -26.23]]];

// The bottom and top of each chain, as [from the middle of the river, height]
LONG = [[47, 46.3], [50, 44.3], [55, 40], [60, 35.8], [65, 32.2], [70, 28.9], [75, 26.2], [80, 23.6], [85, 21.3], [90, 19.2], [95, 17.5], [99, 16.4], [103, 15.8]];
SHORT = [[103, 15.8], [106, 15.8], [110, 16.4], [115, 17.7], [120, 19.1], [125, 20.8], [130, 22.7], [134, 24.3]];
function sag(line, deep) = [for (i = [0 : len(line) - 1]) [line[i][0], line[i][1] - deep * sin(180 * (line[i][0] - line[0][0]) / (line[len(line) - 1][0] - line[0][0]))]];
function raised(line, by) = [for (p = line) [p[0], p[1] + by]];
function back(line) = [for (i = [len(line) - 1 : -1 : 0]) line[i]];
function band(line, low, high) = concat(raised(line, low), back(raised(line, high)));

// A flat shape in x and z, standing at y
module flat(y, thick) translate([0, y + thick / 2, 0]) rotate([90, 0, 0]) linear_extrude(thick) children();
module line(a, b, wide) let (d = (b - a) / norm(b - a) * wide / 2, s = [-d[1], d[0]]) polygon([a - s, b - s, b + s, a + s]);

// A window as a frame and a dark panel on the wall behind y = 0: so many lights, and so many rows of them
module window(wide, high, lights = 2, rows = 2, pointed = false) {
  material(DRESSED) {
    slab(0.05, 0.12) difference() {
      if (pointed) arch("pointed", wide + 0.5, high + 0.35); else translate([-wide / 2 - 0.25, -0.25]) square([wide + 0.5, high + 0.5]);
      if (pointed) arch("pointed", wide, high); else translate([-wide / 2, 0]) square([wide, high]);
    }
    for (i = [1 : 1 : lights - 1]) translate([-wide / 2 + i * wide / lights - 0.09, -0.1, 0]) cube([0.18, 0.12, high * (pointed ? 0.86 : 1)]);
    for (i = [1 : 1 : rows - 1]) translate([-wide / 2, -0.1, i * high / rows - 0.08]) cube([wide, 0.12, 0.16]);
  }
  material("shadow") slab(0.05, 0.03) if (pointed) arch("pointed", wide, high); else translate([-wide / 2, 0]) square([wide, high]);
}
module octagon(r, from, to, sides = 10) translate([0, 0, from]) rotate(180 / sides) cylinder(r = r, h = to - from, $fn = sides);

// The four walls of a tower: 0 and 180 face along the road, 90 and 270 along the river
module face(turn, out) rotate(turn) translate([0, -out, 0]) children();

module gable(wide, low, eaves, top) {
  material(DRESSED) slab(1, 0) polygon([[-wide / 2, low], [wide / 2, low], [wide / 2, eaves], [0.35, top], [-0.35, top], [-wide / 2, eaves]]);
  material("lead") translate([0, 1, 0]) rotate([90, 0, 180]) mirror([0, 0, 1]) mirror([1, 0, 0]) translate([0, 0, -4]) linear_extrude(4) polygon([[-wide / 2 + 0.2, low], [wide / 2 - 0.2, low], [wide / 2 - 0.2, eaves - 0.2], [0, top - 0.5], [-wide / 2 + 0.2, eaves - 0.2]]);
}

module balcony(wide, z) material(DRESSED) { box([-wide / 2, -1.1, z], [wide / 2, 0.1, z + 0.25]); box([-wide / 2, -1.1, z + 0.25], [wide / 2, -0.95, z + 1.2]); for (s = [-wide / 2, wide / 2 - 0.15]) box([s, -1.1, z + 0.25], [s + 0.15, 0, z + 1.2]);
  for (x = [-wide / 2 + 0.3 : 1.05 : wide / 2]) translate([x - 0.2, 0, 0]) rotate([90, 0, 90]) linear_extrude(0.4) polygon([[0.1, z - 1.7], [0.1, z], [-1, z]]); }
// A statue under a pointed stone canopy, on a bracket
module niche(z) { material(DRESSED) { rotate([0, 0, 0]) translate([0, 0, z - 1]) hull() { box([-0.9, -0.9, 0.9], [0.9, 0.1, 1.1]); box([-0.2, -0.1, -0.4], [0.2, 0.1, -0.3]); } for (x = [-0.85, 0.65]) box([x, -0.85, z], [x + 0.2, 0.1, z + 3]); box([-0.95, -0.95, z + 3], [0.95, 0.1, z + 3.3]); translate([0, -0.42, z + 3.3]) rotate(45) cylinder(r1 = 0.95, r2 = 0.05, h = 2.4, $fn = 4); }
  material("shadow") box([-0.65, -0.1, z], [0.65, 0.06, z + 3]); material("weathered-stone") { translate([0, -0.4, z]) cylinder(r1 = 0.4, r2 = 0.28, h = 1.7, $fn = 5); translate([0, -0.4, z + 1.95]) sphere(0.22, $fn = 5); } }

module bridge_tower() {
  difference() {
    material(WALL) box([-HALF[0], -HALF[1], 11], [HALF[0], HALF[1], 53]);
    // The arch over the road
    material(DRESSED) translate([-9, 0, ROAD - 0.1]) rotate([90, 0, 90]) linear_extrude(18) arch("segmental", 10.6, 8, 3.9);
  }
  // The blue steel ribs inside the arch, and the pavements' gates beside it
  material("pale-blue-paint") for (x = [-4.4 : 1.1 : 4.4]) translate([x - 0.15, 0, ROAD]) rotate([90, 0, 90]) linear_extrude(0.3) difference() { arch("segmental", 10.6, 8, 3.9); translate([0, -0.1]) arch("segmental", 9.4, 7.3, 3.4); }
  // Round the arch, and the blue steel frame inside it
  for (t = [90, 270]) face(t, HALF[0]) {
    material(DRESSED) translate([0, 0, ROAD]) { slab(0.1, 0.3) difference() { arch("segmental", 12.2, 9, 4.3); arch("segmental", 10.6, 8, 3.9); } slab(0.1, 0.55) difference() { arch("segmental", 13, 9.6, 4.6); arch("segmental", 12.2, 9, 4.3); } }
    material("pale-blue-paint") for (x = [-6.1, 6.1]) translate([x, -0.35, 20.5]) rotate([90, 0, 0]) cylinder(r = 0.85, h = 0.3, $fn = 8);
    // Statues' niches beside the middle window, and the balconies on their brackets
    for (x = [-4.5, 4.5]) translate([x, 0, 0]) niche(28.4);
    balcony(3.6, 33.6); balcony(7.6, 47);
    translate([0, 0, 28.2]) window(3.6, 4, 4, 3);
    translate([0, 0, 37.2]) { window(3, 4.6, 3, 2, true); for (x = [-4.6, 4.6]) translate([x, 0, 0]) window(1.6, 3.2, 2, 2); }
    for (x = [-3.6, -1.2, 1.2, 3.6]) translate([x, 0, 48.9]) window(1.4, 3, 2, 2);
    gable(9.6, 53, 57.6, 63.3);
    for (x = [-1.3, 1.3]) translate([x, 0, 55.6]) window(1.5, 3, 2, 2);
  }
  for (t = [0, 180]) face(t, HALF[1]) {
    translate([0, 0, ROAD + 0.2]) window(1.9, 3.6, 1, 1, true);
    for (x = [-2.1, 0, 2.1]) translate([x, 0, 18.6]) window(1.5, 6, 2, 4);
    for (x = [-2.1, 0, 2.1]) translate([x, 0, 28.4]) window(1.3, 3.4, 2, 2);
    for (x = [-2.1, 0, 2.1]) translate([x, 0, 37.5]) window(1.3, 3.1, 2, 2);
    // The balcony on its brackets
    material(DRESSED) { box([-2.9, -1.2, 46.9], [2.9, 0.1, 48.2]); for (x = [-2.4, -0.8, 0.8, 2.4]) translate([x - 0.2, 0, 0]) rotate([90, 0, 90]) linear_extrude(0.4) polygon([[0.1, 45], [0.1, 46.9], [-1.1, 46.9]]); }
    for (x = [-2.1, 0, 2.1]) translate([x, 0, 48.9]) window(1.2, 3.1, 1, 2);
    gable(5.4, 53, 58, 62);
    translate([0, 0, 55.2]) window(1.9, 4, 2, 2, true);
  }
  // Mouldings round the tower and its turrets
  material(DRESSED) {
    for (z = [24.8, 27, 36, 45, 53]) {
      difference() { box([-HALF[0] - 0.25, -HALF[1] - 0.25, z], [HALF[0] + 0.25, HALF[1] + 0.25, z + 0.5]); if (z < 24) box([-9, -5.5, z - 1], [9, 5.5, z + 1]); }
      for (x = [-1, 1], y = [-1, 1]) translate([x * TURRETS[0], y * TURRETS[1], 0]) octagon(2.45, z, z + 0.5);
    }
    for (z = [18.5, 31.5, 40.5, 49], x = [-1, 1], y = [-1, 1]) translate([x * TURRETS[0], y * TURRETS[1], 0]) octagon(2.32, z, z + 0.3);
    // the row of brackets under the upper floors
    for (y = [-1, 1], x = [-2.4 : 0.8 : 2.4]) translate([x - 0.2, y * (HALF[1] + 0.2) - 0.2, 43.4]) cube([0.4, 0.4, 1.6]);
    battlements([[-HALF[0], -HALF[1]], [HALF[0], -HALF[1]], [HALF[0], HALF[1]], [-HALF[0], HALF[1]]], 0.4, 53, 54, 54.8, merlon = 0.85, gap = 0.6, closed = true);
  }
  // The corner turrets and their spires
  for (x = [-1, 1], y = [-1, 1]) translate([x * TURRETS[0], y * TURRETS[1], 0]) {
    material(WALL) octagon(2.2, 11, 53.2);
    material(DRESSED) {
      octagon(2, 53.2, 59, 8);
      octagon(2.4, 58.8, 59.4);
      
      translate([0, 0, 66.4]) rotate(45) cylinder(r1 = 0.1, r2 = 0.42, h = 0.5, $fn = 4);
      translate([-0.08, -0.08, 66]) cube([0.16, 0.16, 1.7]);
      translate([-0.08, -0.45, 66.9]) cube([0.16, 0.9, 0.16]);
    }
    material(WALL) translate([0, 0, 59.4]) rotate(22.5) cylinder(r1 = 1.95, r2 = 0.15, h = 7, $fn = 8);
    material("shadow") for (a = [0 : 90 : 270]) rotate(a) translate([-0.25, -1.95, 54.6]) cube([0.5, 0.1, 3.2]);
  }
  // The steep roof with its gilded crown
  material("weathered-lead") hull() { box([-5.2, -9.2, 53.3], [5.2, 9.2, 53.4]); box([-1.3, -2.9, 71.4], [1.3, 2.9, 71.5]); }
  material("gilding") box([-1.65, -3.25, 71.5], [1.65, 3.25, 71.9]);
  material("lead") hull() { box([-1.4, -2.9, 72.1], [1.4, 2.9, 72.2]); box([-0.4, -0.9, 74], [0.4, 0.9, 74.1]); }
  material("gilding") {
    for (y = [-2.8 : 1.4 : 2.8], x = [-1.4, 1.4]) translate([x, y, 72.1]) cylinder(r1 = 0.25, r2 = 0.02, h = 1.5, $fn = 4);
    translate([0, 0, 74]) cylinder(r1 = 0.3, r2 = 0.04, h = 2.4, $fn = 6);
  }
}

// A pier, with its rounded ends stepping in below the top
module smooth(o) offset(r = 1.6, $fn = 12) offset(delta = -1.6) polygon(o);
module pier(outline) {
  material("warm-granite") {
    translate([0, 0, -6]) linear_extrude(15) smooth(outline);
    translate([0, 0, 9]) linear_extrude(3.9) offset(delta = -1.3) smooth(outline);
  }
  // the band that the tide keeps wet, green and dark, and a rounded ledge where the sheer sides end
  material("damp-ragstone") translate([0, 0, -6]) linear_extrude(9.2) offset(delta = 0.05) smooth(outline);
  material("weathered-stone") { translate([0, 0, 8.5]) linear_extrude(0.6) offset(delta = 0.22) smooth(outline); }
  material(DRESSED) translate([0, 0, 12.8]) linear_extrude(1.2) difference() { offset(delta = -1.1) smooth(outline); offset(delta = -1.7) smooth(outline); }
  material("paving") translate([0, 0, 12.8]) linear_extrude(0.25) offset(delta = -1.6) smooth(outline);
}

// One side of a chain bridge: the chains, their bracing and the rods that hold up the road. The road falls to `low` at the gate
module chains(low) {
  function road(x) = ROAD + (x - 47) / (GATE - 47) * (low - ROAD);
  for (y = [-CHAIN, CHAIN]) {
    for (s = [[LONG, 4.3], [SHORT, 2.7]]) let (up = s[0], down = sag(up, s[1]), last = len(up) - 1) {
      material("pale-blue-paint") flat(y, 0.75) { polygon(band(up, -0.75, 0)); polygon(band(down, -0.75, 0)); }
      material("white-paint") {
        flat(y, 0.85) polygon(band(up, -0.12, 0.06));
        flat(y, 0.3) for (i = [1 : last - 1]) { line(down[i], up[i], 0.28); line(i % 2 == 1 ? down[i] : up[i], i % 2 == 1 ? up[i + 1] : down[i + 1], 0.24); }
        for (i = [1 : last - 1]) translate([down[i][0], y, road(down[i][0])]) cylinder(r = 0.12, h = max(0.2, down[i][1] - 0.5 - road(down[i][0])), $fn = 4);
      }
    }
    // The pin that joins the two parts of the chain
    material("white-paint") translate([103, y, 15.3]) rotate([90, 0, 0]) cylinder(r = 0.95, h = 1, center = true, $fn = 10);
    material("deep-blue-paint") translate([103, y, 15.3]) rotate([90, 0, 0]) cylinder(r = 0.6, h = 1.15, center = true, $fn = 8);
    // The straight ties behind the gate, down to where they are held in the road
    material("pale-blue-paint") flat(y, 0.8) polygon([[142, 23.7], [142, 25], [164, low + 1.7], [164, low + 0.4]]);
    material("white-paint") flat(y, 0.9) for (d = [0, -1.15]) polygon([[142, 24.9 + d], [142, 25.05 + d], [164, low + 1.75 + d], [164, low + 1.6 + d]]);
    material("deep-blue-paint") box([159.5, y - 0.75, low - 1.4], [167, y + 0.75, low + 1.4]);
  }
  // The road, on its blue girders
  material("tarmac") flat(0, 13) polygon([[46, ROAD - 0.5], [134, road(134) - 0.5], [134, road(134)], [46, ROAD]]);
  material("paving") for (y = [-8.2, 8.2]) flat(y, 3.4) polygon([[46, ROAD - 0.5], [134, road(134) - 0.5], [134, road(134) + 0.15], [46, ROAD + 0.15]]);
  for (y = [-10.1, 10.1]) {
    material("deep-blue-paint") { flat(y, 0.4) polygon([[50, ROAD - 1.7], [134, road(134) - 1.7], [134, road(134) - 0.1], [50, ROAD - 0.1]]); flat(y, 0.25) polygon([[50, ROAD - 0.1], [134, road(134) - 0.1], [134, road(134) + 1.2], [50, ROAD + 1.2]]); }
    material("white-paint") for (x = [51 : 2.5 : 131]) translate([x, y - 0.16, road(x) + 0.18]) cube([2, 0.32, 0.78]);
  }
  material("deep-blue-paint") for (x = [50 : 9 : 134]) translate([x, -10, road(x) - 1.6]) cube([0.5, 20, 1.1]);
}

// The half of the road that lifts
module bascule() {
  material("tarmac") box([0.05, -5.6, 12.9], [36, 5.6, 13.45]);
  material("paving") for (y = [-7, 7]) box([0.05, y - 1.4, 12.9], [36, y + 1.4, 13.6]);
  for (y = [-8.5, 8.5]) {
    material("pale-blue-paint") flat(y, 0.3) difference() {
      polygon([[0.05, 13.4], [0.05, 12.2], [12, 11.4], [24, 10], [34, 8.2], [34, 13.4]]);
      for (x = [2 : 3 : 32]) let (low = x < 12 ? 12.2 - x / 12 * 0.8 : x < 24 ? 11.4 - (x - 12) / 12 * 1.4 : 10 - (x - 24) / 10 * 1.8) if (12.6 - low > 0.9) polygon([[x, low + 0.35], [x + 2.6, low + 0.1], [x + 2.6, 12.7], [x, 12.7]]);
    }
    material("white-paint") flat(y, 0.16) for (x = [8 : 3 : 32]) let (low = x < 12 ? 12.2 - x / 12 * 0.8 : x < 24 ? 11.4 - (x - 12) / 12 * 1.4 : 10 - (x - 24) / 10 * 1.8) { line([x, low + 0.2], [x + 2.7, 12.8], 0.2); line([x, 12.8], [x + 2.7, low], 0.2); }
    material("deep-blue-paint") flat(y, 0.36) polygon([[0.05, 13.2], [34, 13.2], [34, 14.6], [0.05, 14.6]]);
    material("white-paint") for (x = [0.6 : 2.5 : 31]) translate([x, y - 0.22, 13.68]) cube([2, 0.44, 0.74]);
  }
}

// The two high walkways
module walkway(y) {
  half = TOWER - HALF[0] + 0.2;
  material("lead") box([-half, y - 2.7, 50.7], [half, y + 2.7, 50.95]);
  material("white-paint") {
    box([-half, y - 2.6, 46.2], [half, y + 2.6, 46.6]);
    for (s = [-2.6, 2.6]) { flat(y + s, 0.3) { translate([-half, 46.2]) square([2 * half, 0.5]); translate([-half, 50.1]) square([2 * half, 0.4]); } for (x = [-half : 7.04 : half]) translate([x - 0.2, y + s - 0.2, 46]) cube([0.4, 0.4, 4.8]); }
    for (s = [-2.6, 2.6]) flat(y + s, 0.14) for (x = [-half : 2.35 : half - 2]) { line([x, 46.8], [x + 2.35, 50], 0.26); line([x + 2.35, 46.8], [x, 50], 0.26); }
  }
  material("pale-blue-paint") for (s = [-2.6, 2.6], z = [45.6, 50.4]) flat(y + s, 0.46) translate([-half, z]) square([2 * half, 0.6]);
  material("glass") box([-half, y - 2.4, 46.6], [half, y + 2.4, 50.7]);
}

// A gate on the bank, over the road
module gate(low) {
  difference() {
    material(WALL) box([-4.4, -12.4, -4], [4.4, 12.4, 27]);
    material(DRESSED) translate([-7, 0, low - 0.1]) rotate([90, 0, 90]) linear_extrude(14) arch("pointed", 11, 11);
  }
  material("tarmac") box([-4.6, -5.5, low - 0.6], [4.6, 5.5, low]);
  for (t = [90, 270]) face(t, 4.4) material(DRESSED) { translate([0, 0, low]) slab(0.1, 0.3) difference() { arch("pointed", 12.4, 11.8); arch("pointed", 11, 11); } }
  for (t = [0, 180]) face(t, 12.4) for (z = [low + 1.5, low + 7]) translate([0, 0, z]) window(1, 3, 1, 2);
  material(DRESSED) {
    for (z = [low + 0.2, 25.6]) difference() { box([-4.6, -12.6, z], [4.6, 12.6, z + 0.4]); if (z < 20) box([-9, -5.6, z - 1], [9, 5.6, z + 1]); }
    battlements([[-4.4, -12.4], [4.4, -12.4], [4.4, 12.4], [-4.4, 12.4]], 0.45, 26.8, 27.7, 28.6, merlon = 0.9, gap = 0.6, closed = true);
  }
  for (x = [-4, 4], y = [-9.6, 9.6]) translate([x, y, 0]) {
    material(WALL) octagon(1.6, -4, 28);
    material(DRESSED) { octagon(1.8, 25.6, 26); octagon(2, 27.4, 28.3); battlements([for (a = [22.5 : 45 : 337.5]) 1.85 * [cos(a), sin(a)]], 0.3, 28.2, 28.8, 29.4, merlon = 0.5, gap = 0.45, closed = true); }
  }
  // The stones that hold out the parapet, and a gable over the arch on each side
  material(DRESSED) for (y = [-7.6 : 0.95 : 7.6], x = [-4.75, 4.4]) translate([x, y - 0.2, 25]) cube([0.35, 0.4, 0.7]);
  for (t = [90, 270]) face(t, 4.4) { gable(5, 26.8, 29.4, 32.4); translate([0, 0, 27.4]) window(1.9, 2.4, 2, 2); for (x = [-2.2, 2.2]) translate([x, 0, 23]) window(0.9, 1.6, 1, 1); }
  // The steep roof, with a finial at each end
  material("weathered-lead") hull() { box([-3.4, -8, 26.8], [3.4, 8, 26.9]); box([-0.2, -5.4, 33.6], [0.2, 5.4, 33.7]); }
  material("black-iron") for (y = [-5.2, 5.2]) translate([0, y, 33.5]) cylinder(r1 = 0.12, r2 = 0.03, h = 2.6, $fn = 6);
}

// The approach behind a gate, from the gate to `end`: a row of arches in both sides, blue ironwork instead of a parapet, and lamps
module approach(low, end, fall, through, side) {
  function road(x) = low + (x - 142) / (end - 142) * (fall - low);
  material(WALL) difference() {
    flat(0, 20.4) polygon([[142, 3], [end, 3], [end, fall], [142, low]]);
    for (a = through) translate([a[0], 20, 3.5]) rotate([90, 0, 0]) linear_extrude(40) arch("segmental", a[1], a[2], 1.6);
  }
  // close-set arches, tall and narrow, with doors in them
  for (y = side, k = [0 : floor((end - 160) / 3.9)]) let (x = 159 + k * 3.9, top = road(x) - 0.5, high = top - 5.5) translate([x, y * 10.2, 4.6]) rotate(y < 0 ? 0 : 180) {
    material("damp-ragstone") slab(0.02, 0.6) difference() { translate([-1.95, -1.6]) square([3.9, top - 3]); translate([0, -1.7]) arch("round", 2.9, high + 1.7); }
    material("granite") slab(0.02, 0.66) difference() { arch("round", 3.5, high + 0.3); translate([0, -0.1]) arch("round", 2.9, high + 0.1); }
    material(["dark-red-paint", "dark-timber", "dark-timber", "deep-blue-paint", "dark-brown-brick"][k % 5]) slab(0.02, 0.06) arch("round", 2.95, high);
  }
  // a big pale pier at the river end of them, with the arms of the City on the ironwork over it
  for (y = side) let (x = 156, top = road(x)) translate([x, y * 10.2, 0]) rotate(y < 0 ? 0 : 180) {
    material("ashlar") { box([-1.1, -1, 3], [1.1, 0.4, top - 0.3]); box([-1.35, -1.25, 3], [1.35, 0.4, 5.4]); box([-1.3, -1.2, top - 0.9], [1.3, 0.4, top - 0.3]); }
    material("deep-blue-paint") { box([-1.15, -1, top - 0.3], [1.15, 0.4, top + 1.6]); box([-1.35, -1.2, top + 1.6], [1.35, 0.5, top + 1.85]); }
    translate([0, -1, top]) { material("lead") slab(0.02, 0.06) translate([-0.85, 0]) square([1.7, 1.35]); material("white-paint") slab(0.02, 0.1) polygon([[-0.4, 1.2], [0.4, 1.2], [0.4, 0.6], [0, 0.15], [-0.4, 0.6]]); material("dark-red-paint") slab(0.02, 0.13) { translate([-0.06, 0.25]) square([0.12, 0.95]); translate([-0.4, 0.75]) square([0.8, 0.12]); } }
  }
  material("tarmac") flat(0, 13) polygon([[142, low - 0.3], [end, fall - 0.3], [end, fall + 0.02], [142, low + 0.02]]);
  material("paving") for (y = [-8.2, 8.2]) flat(y, 3.4) polygon([[142, low - 0.3], [end, fall - 0.3], [end, fall + 0.15], [142, low + 0.15]]);
  for (y = [-10.1, 10.1]) {
    material("deep-blue-paint") { flat(y, 0.5) { polygon([[142, low], [end, fall], [end, fall + 0.3], [142, low + 0.3]]); polygon([[142, low + 1.15], [end, fall + 1.15], [end, fall + 1.35], [142, low + 1.35]]); }
      for (x = [142.5 : 3.6 : end]) translate([x - 0.35, y - 0.35, road(x)]) cube([0.7, 0.7, 1.5]); }
    // pierced panels of silver ironwork
    material("lead") for (x = [142.85 : 3.6 : end - 3], j = [0 : 3], d = [0, 1]) let (w = 0.725) hull() for (e = [0, 1]) translate([x + (j + e) * w, y - 0.04, road(x) + 0.3 + (d == e ? 0 : 0.76)]) cube([0.01, 0.08, 0.09]);
    for (x = [146.1 : 21.6 : end]) translate([x, y, road(x) + 1.5]) lamp();
  }
}
module lamp() {
  material("turquoise-paint") turned([[0.32, 0], [0.32, 0.3], [0.16, 0.6], [0.2, 0.9], [0.08, 1.4], [0.07, 3.2], [0.16, 3.3], [0.02, 3.4]], sides = 8);
  material("glass") translate([0, 0, 3.4]) cylinder(r1 = 0.16, r2 = 0.28, h = 0.6, $fn = 6);
  material("black-iron") translate([0, 0, 4]) cylinder(r1 = 0.34, r2 = 0.03, h = 0.45, $fn = 6);
}
// A stone cabin on the end of a pier
module cabin() {
  material(WALL) box([-4, -3, 12.5], [4, 3, 17.2]);
  material(DRESSED) box([-4.25, -3.25, 17], [4.25, 3.25, 17.5]);
  for (t = [0, 180]) face(t, 3) for (x = [-2.4, 0, 2.4]) translate([x, 0, 14.4]) window(1.3, 1.8, 2, 1);
  for (t = [90, 270]) face(t, 4) for (x = [-1.4, 1.4]) translate([x, 0, 14.4]) window(1.3, 1.8, 2, 1);
}
// The arms in the middle of each walkway
module arms() {
  material("white-paint") slab(0.1, 0.35) polygon([[-2, 45.6], [2, 45.6], [2, 51.2], [1.2, 51.2], [0, 52.6], [-1.2, 51.2], [-2, 51.2]]);
  material("gilding") slab(0.1, 0.42) polygon([[0, 46.6], [1.1, 48], [1.1, 50], [-1.1, 50], [-1.1, 48]]);
}

part("piers") { for (o = PIERS) pier(o); for (x = [-TOWER, TOWER], y = [-16.4, 16.4]) translate([x, y, 0]) cabin(); }
part("towers") for (x = [-1, 1]) translate([x * TOWER, 0, 0]) bridge_tower();
part("chains") { chains(11); rotate(180) chains(11.8); }
part("bascules") for (t = [0, 180]) rotate(t) bascule();
part("walkways") for (y = [-7.5, 7.5]) { walkway(y); translate([0, y > 0 ? y + 2.6 : y - 2.6, 0]) rotate(y > 0 ? 180 : 0) arms(); }

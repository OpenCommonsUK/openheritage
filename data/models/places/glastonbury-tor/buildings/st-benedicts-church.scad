// The Church of St Benedict, on Benedict Street. Lengths are in metres. x runs along the church from the tower in the west
// to the chancel in the east, and y runs to the north. Zero is in the nave, 12.7 m above the sea. The walls, roofs and the
// tower are where the laser survey found them. The windows, parapets and gables are from photographs.

use <openheritage-1.scad>

STONE = "worn-grey-stone";   // blue lias in thin courses
TRIM = "weathered-stone";
GOLD = "pale-golden-stone"; // the frames of the windows and doors
SLATE = "weathered-slate";
TILE = "mossy-clay-tile";
LEAD = "weathered-lead";
GLASS = "leaded-window";
TOWER = [[-17.3, -2.9], [-11, 3.9]];
MIDDLE = (TOWER[0] + TOWER[1]) / 2;
STRING = 14.6;
SILL = 22.4;
AISLE = 5.8;

module window(kind, width, height, rise = undef) opening(kind, width, height, depth = 0.25, fill = GLASS, sides = GOLD, ring = GOLD, ring_width = 0.16, proud = 0.05, rise = rise);
module bars(width, height, lights, rise = undef, transom = undef) material(GOLD) {
  up = is_undef(rise) ? width * 0.8 : rise;
  for (i = [1 : lights - 1]) let (x = -width / 2 + i * width / lights, far = abs(x) / (width / 2))
    box([x - 0.055, 0.04, 0], [x + 0.055, 0.2, height - up * (0.12 + 0.75 * far * far)]);
  for (i = [0 : lights - 1]) translate([-width / 2 + (i + 0.5) * width / lights, 0.16, height - up - 0.3]) slab(0.06, 0.04) difference() {
    translate([-width / lights / 2, 0]) square([width / lights, 0.4]);
    translate([0, -0.01]) arch("pointed", width / lights - 0.08, 0.36, rise = 0.26);
  }
  if (!is_undef(transom)) box([-width / 2, 0.06, transom], [width / 2, 0.18, transom + 0.1]);
}
module side(k) translate([MIDDLE[0], MIDDLE[1], 0]) rotate(90 * k) translate([0, k % 2 == 0 ? -3.4 : -3.15, 0]) children();
module crest(from, to, low, stone = STONE) {
  material(stone) battlements([from, to], 0.35, low - 0.3, low + 0.35, low + 0.8, merlon = 1, gap = 0.6, cap = 0.1);
  material(TRIM) stand(from, to) box([0, -0.12, low - 0.4], [norm(to - from), 0.1, low - 0.25]);
}

module tower() {
  openings() {
    material(STONE) {
      box([TOWER[0][0], TOWER[0][1], -0.5], [TOWER[1][0], TOWER[1][1], STRING]);
      box([TOWER[0][0] + 0.2, TOWER[0][1] + 0.2, STRING - 0.1], [TOWER[1][0] - 0.2, TOWER[1][1] - 0.2, SILL]);
    }
    side(3) translate([0, 0, 3.8]) window("pointed", 2.2, 4.2);
    side(3) opening("pointed", 1.5, 2.8, depth = 0.4, fill = "door", sides = GOLD, ring = GOLD, ring_width = 0.25);
    for (k = [0 : 3], s = [-1, 1]) side(k) translate([s * 1.05 + (k == 0 || k == 1 ? 0.35 : 0) * (k == 0 ? 1 : 0), 0.2, 15.2]) opening("pointed", 1.3, 5.3, depth = 0.4, fill = "louvres", sides = GOLD, ring = GOLD, ring_width = 0.15, proud = 0.08);
  }
  side(3) translate([0, 0, 3.8]) bars(2.2, 4.2, 3);
  for (k = [0 : 3]) side(k) {
    // The bell openings are filled with stone cut through with holes.
    for (s = [-1, 1]) translate([s * 1.05 + (k == 0 ? 0.35 : 0), 0.2, 15.2]) {
      bars(1.3, 5.3, 2, transom = 2.4);
      material(GOLD) for (x = [-0.32, 0.32], z = [0.35 : 0.45 : 3.9]) box([x - 0.27, 0.2, z], [x + 0.27, 0.28, z + 0.13]);
    }
    material(TRIM) {
      box([-3.3, -0.18, STRING - 0.1], [3.3, 0.25, STRING + 0.15]);
      box([-3.2, 0, SILL - 0.15], [3.2, 0.25, SILL + 0.1]);
      box([-3.35, -0.2, 0.9], [3.35, 0.05, 1.1]);
    }
    for (s = [-1, 1]) if (!(k == 0 && s == -1) && !(k == 3 && s == 1)) translate([s * 2.75, 0, 0]) material(TRIM) buttress(0.75, [[1, 5], [0.75, 10], [0.45, STRING - 0.2], [0.2, 21]]);
  }
  material(TRIM) battlements([[TOWER[0][0] + 0.15, TOWER[0][1] + 0.15], [TOWER[1][0] - 0.15, TOWER[0][1] + 0.15], [TOWER[1][0] - 0.15, TOWER[1][1] - 0.15], [TOWER[0][0] + 0.15, TOWER[1][1] - 0.15]], 0.35, SILL - 0.1, SILL + 0.5, 23.2, merlon = 1, gap = 0.65, closed = true, cap = 0.1);
  material(LEAD) box([TOWER[0][0] + 0.4, TOWER[0][1] + 0.4, SILL - 0.1], [TOWER[1][0] - 0.4, TOWER[1][1] - 0.4, SILL + 0.1]);
  for (p = [[TOWER[1][0] - 0.2, TOWER[0][1] + 0.2], [TOWER[1][0] - 0.2, TOWER[1][1] - 0.2], [TOWER[0][0] + 0.2, TOWER[1][1] - 0.2]]) translate([p[0], p[1], 0]) {
    material(TRIM) { box([-0.35, -0.35, 21], [0.35, 0.35, 23.5]); translate([0, 0, 23.4]) pinnacle(0.6, 2.3); for (a = [45 : 90 : 315]) rotate(a) translate([0.35, 0, 23]) pinnacle(0.16, 1.4); }
    material("black-iron") { box([-0.02, -0.02, 25.6], [0.02, 0.02, 26.5]); box([-0.02, -0.28, 26.1], [0.02, 0.2, 26.25]); }
  }
  // The stair turret at the south-west corner stands above the parapet.
  material(TRIM) translate([TOWER[0][0] + 0.7, TOWER[0][1] + 0.7, 0]) rotate(22.5) {
    translate([0, 0, -0.5]) cylinder(r = 1.45, h = 24.4, $fn = 8);
    translate([0, 0, 23.7]) cylinder(r = 1.55, h = 0.2, $fn = 8);
  }
}

module nave() {
  openings() {
    material(STONE) {
      box([-11.1, -3, -0.5], [5, 4, 8.4]);
      box([-11, 3.9, -0.5], [5, 7.6, AISLE - 0.2]);
      box([-11, -7, -0.5], [8, -2.9, AISLE]);
      box([-1, -9, -0.5], [4, -6.9, AISLE]);
    }
    for (x = [-8.6, -4.6, -0.6, 3]) { translate([x, -3, 6.55]) window("flat", 1.3, 0.95); translate([x, 4, 6.55]) rotate(180) window("flat", 1.3, 0.95); }
    for (x = [-9.2, -5.4]) translate([x, -7, 1.5]) window("pointed", 1.7, 3.2);
    translate([1.5, -9, 1.3]) window("pointed", 1.9, 4.1);
    translate([5.7, -7, 1.5]) window("pointed", 1.5, 3.1);
    translate([8, -5, 1.5]) rotate(90) window("pointed", 1.2, 3.2);
    for (x = [-8.6, 2.6]) translate([x, 7.6, 1.5]) rotate(180) window("pointed", 1.8, 3.4);
    translate([-11, 5.8, 1.5]) rotate(-90) window("pointed", 1.6, 3.1);
  }
  for (x = [-8.6, -4.6, -0.6, 3]) { translate([x, -3, 6.55]) bars(1.3, 0.95, 3, rise = 0.1); translate([x, 4, 6.55]) rotate(180) bars(1.3, 0.95, 3, rise = 0.1); }
  for (x = [-9.2, -5.4]) translate([x, -7, 1.5]) bars(1.7, 3.2, 3);
  translate([1.5, -9, 1.3]) bars(1.9, 4.1, 3, transom = 1.5);
  translate([5.7, -7, 1.5]) bars(1.5, 3.1, 3);
  translate([8, -5, 1.5]) rotate(90) bars(1.2, 3.2, 2);
  for (x = [-8.6, 2.6]) translate([x, 7.6, 1.5]) rotate(180) bars(1.8, 3.4, 3);
  // The south parapets are plain, and rise to a low gable with a cross over the great window. The north ones have battlements.
  material(TRIM) {
    for (w = [[[-11, -7], [-1, -7]], [[4, -7], [8, -7]], [[8, -7], [8, -3.6]], [[-1, -7], [-1, -9]], [[4, -9], [4, -7]]]) stand(w[0], w[1]) box([-0.1, -0.12, AISLE - 0.2], [norm(w[1] - w[0]) + 0.1, 0.3, AISLE + 0.5]);
    translate([1.5, -9, 0]) slab(0.35, 0.1) polygon([[-2.6, AISLE - 0.3], [2.6, AISLE - 0.3], [2.6, AISLE + 0.5], [1.4, AISLE + 0.6], [0, 7.4], [-1.4, AISLE + 0.6], [-2.6, AISLE + 0.5]]);
    translate([1.5, -8.95, 7.3]) { box([-0.05, -0.05, 0], [0.05, 0.05, 0.9]); box([-0.28, -0.05, 0.45], [0.28, 0.05, 0.57]); }
    translate([-3, 0, 0]) slab(0.01) square([0.01, 0.01]);
    stand([-11, -3], [5, -3]) slab(0.3, 0.1) polygon([[0, 8], [16, 8], [16, 8.6], [14.5, 9.2], [12.5, 9.2], [0, 8.6]]);
    for (x = [-7.3, -1.5, 4.2]) translate([x, x < -2 ? -7 : -9, 0]) buttress(0.6, [[0.8, 2.2], [0.5, 4.8]]);
    for (x = [-10.7, -6.7, 0.6, 4.6]) translate([x, 7.6, 0]) rotate(180) buttress(0.6, [[0.8, 2.2], [0.5, 4.6]]);
  }
  crest([5, 4], [-11, 4], 8.4, TRIM);
  crest([5, 7.6], [-11, 7.6], AISLE - 0.2, TRIM);
  crest([-11, 7.6], [-11, 4], AISLE - 0.2, TRIM);
  material(LEAD) {
    hull() { box([-11, -2.7, 8.3], [4.9, 3.7, 8.4]); box([-11, 0.4, 8.9], [4.9, 0.6, 8.95]); }
    box([-10.8, 3.8, AISLE - 0.4], [4.8, 7.3, AISLE - 0.1]);
    box([-10.8, -6.8, AISLE - 0.1], [7.8, -2.9, AISLE + 0.12]);
    box([-0.8, -8.8, AISLE - 0.1], [3.8, -6.8, AISLE + 0.12]);
  }
}

module porch() {
  openings() {
    material(TRIM) box([-3.1, 7.5, -0.5], [0.1, 10, 4]);
    translate([-1.5, 10, 0]) rotate(180) opening("pointed", 1.5, 2.5, depth = 0.35, fill = "door", sides = GOLD, ring = GOLD, ring_width = 0.2);
    translate([-1.5, 10, 2.85]) rotate(180) opening("pointed", 0.5, 0.75, depth = 0.25, fill = "stone", sides = GOLD);
  }
  crest([0.1, 10], [-3.1, 10], 4, TRIM);
  crest([-3.1, 10], [-3.1, 7.8], 4, TRIM);
  crest([0.1, 7.8], [0.1, 10], 4, TRIM);
}

module chancel() {
  openings() {
    house([4.8, -3.8], [13.3, 4], 5, 8.1, STONE, SLATE, overhang = 0.12);
    translate([13.3, 0.1, 1.9]) rotate(90) window("pointed", 2.2, 4);
    translate([10.4, -3.8, 1.6]) window("flat", 1.3, 1.7);
  }
  translate([13.3, 0.1, 1.9]) rotate(90) bars(2.2, 4, 3);
  translate([10.4, -3.8, 1.6]) bars(1.3, 1.7, 2, rise = 0.3);
  material(TRIM) {
    translate([13.32, 0.1, 0]) rotate(90) slab(0.35, 0.06) polygon([[-4.1, 4.7], [-4.1, 5.2], [0, 8.6], [4.1, 5.2], [4.1, 4.7], [0, 8.1]]);
    translate([13.2, 0.1, 8.5]) { box([-0.05, -0.05, 0], [0.05, 0.05, 0.9]); box([-0.05, -0.28, 0.45], [0.05, 0.28, 0.57]); }
    for (y = [-3.4, 3.4]) translate([13.3, y, 0]) rotate(90) buttress(0.6, [[0.7, 2], [0.45, 4]]);
  }
}

// The vestry on the north side, with one gable to the east and another to the north.
module vestry() {
  openings() {
    union() {
      house([4, 5.6], [13, 11.7], 4.6, 6.9, STONE, TILE, overhang = 0.1);
      house([4.4, 7], [8, 11.9], 4.6, 7, STONE, TILE, along = "y", overhang = 0.1);
      material(STONE) box([5, 3.8, -0.5], [12.4, 5.8, 4]);
    }
    translate([13, 8.65, 3.6]) rotate(90) window("flat", 1.5, 1.4);
    translate([13, 8.65, 0]) rotate(90) opening("pointed", 1.05, 2.1, depth = 0.35, fill = "black-boards", sides = GOLD, ring = GOLD, ring_width = 0.25, proud = 0.1);
    translate([12.4, 4.7, 1.2]) rotate(90) window("flat", 1.2, 1.9);
    translate([6.2, 11.9, 1.7]) rotate(180) window("pointed", 1.6, 3.6);
    translate([10.4, 11.7, 1.5]) rotate(180) window("flat", 1.2, 1.5);
  }
  translate([13, 8.65, 3.6]) rotate(90) bars(1.5, 1.4, 3, rise = 0.3);
  translate([12.4, 4.7, 1.2]) rotate(90) bars(1.2, 1.9, 3, rise = 0.3);
  translate([6.2, 11.9, 1.7]) rotate(180) bars(1.6, 3.6, 3);
  translate([10.4, 11.7, 1.5]) rotate(180) bars(1.2, 1.5, 2, rise = 0.3);
  material(TRIM) {
    translate([13.02, 8.65, 0]) rotate(90) slab(0.3, 0.06) polygon([[-3.2, 4.4], [-3.2, 4.8], [0, 7.3], [3.2, 4.8], [3.2, 4.4], [0, 6.9]]);
    translate([6.2, 11.92, 0]) rotate(180) slab(0.3, 0.06) polygon([[-1.95, 4.4], [-1.95, 4.8], [0, 7.4], [1.95, 4.8], [1.95, 4.4], [0, 7]]);
    box([12.95, 5.5, 3.1], [13.12, 11.8, 3.25]);
  }
  crest([12.4, 3.9], [12.4, 5.6], 4, TRIM);
  crest([13, 11.7], [8, 11.7], 4.7, TRIM);
}

tower();
nave();
porch();
chancel();
vestry();

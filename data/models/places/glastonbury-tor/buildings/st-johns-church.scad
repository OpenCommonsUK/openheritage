// The Church of St John the Baptist, on the High Street. Lengths are in metres. x runs along the church from the tower in
// the west to the chancel in the east, and y runs to the north. Zero is in the nave, 24.6 m above the sea. The walls, roofs
// and the tower's stages are where the laser survey found them. The windows, parapets and porch are from photographs.

use <openheritage-1.scad>

STONE = "weathered-stone";
GREY = "worn-grey-stone";    // blue lias in thin courses: the transepts and the chapels beside the chancel
TRIM = "stone";
LEAD = "weathered-lead";
GLASS = "leaded-window";
TOWER = [-22.85, 4];         // its middle
HALF = [3.75, 3.65, 3.5];    // half its width in each stage
STAGES = [13.9, 24.5, 36];
TOP = 39.3;
NAVE = [[-18.8, -0.1], [9.6, 9.3]];
AISLE_TOP = 8.2;
NAVE_TOP = 12.3;

module side(k, half) translate([TOWER[0], TOWER[1], 0]) rotate(90 * k) translate([0, -half, 0]) children();
module square_at(half, low, high) translate([TOWER[0], TOWER[1], 0]) box([-half, -half, low], [half, half, high]);

// The bars of a window: `lights` lights, and a lattice of small ones in its pointed head.
module bars(width, height, lights, transom = undef, rise = undef) material(TRIM) {
  up = is_undef(rise) ? width * 0.8 : rise;
  for (i = [1 : lights - 1]) let (x = -width / 2 + i * width / lights, far = abs(x) / (width / 2))
    box([x - 0.06, 0.04, 0], [x + 0.06, 0.2, height - up * (0.12 + 0.75 * far * far)]);
  for (i = [0 : lights - 1]) translate([-width / 2 + (i + 0.5) * width / lights, 0.16, height - up - 0.35]) slab(0.06, 0.04) difference() {
    translate([-width / lights / 2, 0]) square([width / lights, 0.45]);
    translate([0, -0.01]) arch("pointed", width / lights - 0.08, 0.42, rise = 0.3);
  }
  if (!is_undef(transom)) box([-width / 2, 0.06, transom], [width / 2, 0.18, transom + 0.12]);
}
module window(kind, width, height, rise = undef) opening(kind, width, height, depth = 0.25, fill = GLASS, sides = TRIM, ring = TRIM, ring_width = 0.16, proud = 0.07, rise = rise);

module tower() {
  openings() {
    material(STONE) {
      square_at(HALF[0], -0.5, STAGES[0]);
      square_at(HALF[1], STAGES[0] - 0.1, STAGES[1]);
      square_at(HALF[2], STAGES[1] - 0.1, STAGES[2]);
    }
    side(3, HALF[0]) translate([0, 0, 4.9]) window("pointed", 2.5, 5.2);
    side(3, HALF[0]) opening("pointed", 1.6, 3.2, depth = 0.4, fill = "door", sides = TRIM, ring = TRIM, ring_width = 0.3, proud = 0.1);
    for (k = [0 : 3]) {
      side(k, HALF[1]) translate([0, 0, 15.3]) opening("flat", 0.95, 1.9, depth = 0.3, fill = "louvres", sides = TRIM, ring = TRIM, ring_width = 0.1);
      side(k, HALF[2]) for (s = [-1, 1]) translate([s * 1.15, 0, 26.2]) opening("pointed", 1.55, 7.6, depth = 0.4, fill = "louvres", sides = TRIM, ring = TRIM, ring_width = 0.16, proud = 0.1);
    }
  }
  side(3, HALF[0]) translate([0, 0, 4.9]) bars(2.5, 5.2, 4, transom = 1.9);
  for (k = [0 : 3]) {
    side(k, HALF[2]) {
      for (s = [-1, 1]) translate([s * 1.15, 0, 26.2]) {
        bars(1.55, 7.6, 2, transom = 3.5);
        // The lower half of each bell opening is a blank panel of stone.
        material(STONE) box([-0.75, 0.22, 0], [0.75, 0.32, 2]);
      }
      material(TRIM) for (x = [-2.2, 0, 2.2]) {
        box([x - 0.12, -0.24, 25], [x + 0.12, 0.02, 35.6]);
        translate([x, -0.12, 35.4]) pinnacle(0.22, 1.2);
      }
    }
    // Rows of panels cut into the middle stage.
    side(k, HALF[1]) material(TRIM) {
      for (x = [-2.1, -1.05, 1.05, 2.1]) box([x - 0.06, -0.09, 14.2], [x + 0.06, 0.02, 23.6]);
      box([-0.06, -0.09, 17.6], [0.06, 0.02, 23.6]);
      for (z = [17.4, 20.3, 23.4]) {
        box([-2.15, -0.09, z], [2.15, 0.02, z + 0.12]);
        for (i = [0 : 3]) translate([-1.58 + i * 1.05, 0, z - 0.55]) slab(0.02, 0.08) difference() {
          translate([-0.5, 0]) square([1, 0.6]);
          translate([0, -0.01]) arch("pointed", 0.85, 0.5, rise = 0.4);
        }
      }
    }
  }
  material(TRIM) for (band = [[HALF[0] + 0.3, -0.5, 0.8], [HALF[0] + 0.18, 4.2, 4.4], [HALF[0] + 0.2, STAGES[0] - 0.1, STAGES[0] + 0.15], [HALF[1] + 0.22, STAGES[1] - 0.1, STAGES[1] + 0.18], [HALF[2] + 0.22, STAGES[2] - 0.15, STAGES[2] + 0.12]])
    difference() {
      square_at(band[0], band[1], band[2]);
      square_at(3, -1, 40);
      side(3, HALF[0]) box([-1.1, -2, -1], [1.1, 3, 3.4]);
    }
  // Buttresses in pairs at every corner.
  for (k = [0 : 3]) side(k, HALF[0]) for (s = [-1, 1]) translate([s * 2.95, 0, 0]) {
    material(STONE) buttress(1.15, [[1.35, 6.8], [1.05, 13.2], [0.75, 23.6], [0.3, 31.4]]);
    material(TRIM) {
      box([-0.66, -1.16, STAGES[0] - 0.75], [0.66, 0, STAGES[0] - 0.55]);
      box([-0.64, -0.86, STAGES[1] - 0.95], [0.64, 0, STAGES[1] - 0.75]);
      translate([0, -0.62, 24.3]) pinnacle(0.4, 5);
    }
  }
  crown();
}

// The parapet is a screen of thin stone bars with many little pinnacles.
module crown() material(TRIM) {
  for (k = [0 : 3]) side(k, HALF[2]) {
    box([-3.6, -0.12, STAGES[2]], [3.6, 0.2, STAGES[2] + 0.45]);
    for (i = [0 : 2]) let (x = (i - 1) * 2.15) {
      for (z = [STAGES[2] + 1.2, TOP - 0.25]) box([x - 0.75, -0.08, z], [x + 0.75, 0.16, z + 0.2]);
      for (j = [-2 : 2]) box([x + j * 0.34 - 0.055, -0.04, STAGES[2] + 0.4], [x + j * 0.34 + 0.055, 0.12, TOP - 0.2]);
    }
    for (x = [-1.08, 1.08]) {
      box([x - 0.4, -0.08, STAGES[2] + 1.1], [x + 0.4, 0.16, STAGES[2] + 1.3]);
      for (j = [-1, 0, 1]) box([x + j * 0.27 - 0.05, -0.04, STAGES[2] + 0.4], [x + j * 0.27 + 0.05, 0.12, STAGES[2] + 1.2]);
    }
    for (x = [-1.75, 0, 1.75]) translate([x, 0.04, STAGES[2] + 0.3]) pinnacle(0.24, 4);
  }
  for (x = [-1, 1], y = [-1, 1]) translate([TOWER[0] + x * 3.5, TOWER[1] + y * 3.5, STAGES[2]]) {
    pinnacle(0.85, 7);
    for (a = [0 : 90 : 270]) rotate(a) translate([0.62, 0, -1]) pinnacle(0.22, 4.2);
  }
}
module vanes() for (x = [-1, 1], y = [-1, 1]) translate([TOWER[0] + x * 3.5, TOWER[1] + y * 3.5, STAGES[2] + 6.9]) {
  material("black-iron") box([-0.03, -0.03, 0], [0.03, 0.03, 1.2]);
  material("bright-gold-paint") box([-0.02, -0.4, 0.75], [0.02, 0.25, 0.98]);
}

module lead_roof(from, to, low, ridge) {
  middle = (from[1] + to[1]) / 2;
  material(LEAD) stand([from[0], middle], [from[0], middle - 1]) slab(to[0] - from[0]) let (half = (to[1] - from[1]) / 2)
    polygon([[-half, low], [half, low], [half, low + 0.02], [0, ridge], [-half, low + 0.02]]);
}
// A battlemented parapet along the top of a wall, between two points on the ground.
module crest(from, to, low, stone = STONE) {
  material(stone) battlements([from, to], 0.35, low - 0.3, low + 0.45, low + 1, merlon = 1.1, gap = 0.6, cap = 0.1);
  material(TRIM) stand(from, to) box([0, -0.12, low - 0.42], [norm(to - from), 0.1, low - 0.26]);
}

module nave() {
  openings() {
    material(STONE) box([NAVE[0][0], NAVE[0][1], -0.5], [NAVE[1][0], NAVE[1][1], NAVE_TOP - 0.9]);
    for (side = [0, 1], i = [0 : 6]) translate([side == 0 ? -16.4 + i * 3.7 : -16.4 + i * 3.7, NAVE[side][1], 9]) rotate(180 * side) window("segmental", 1.7, 1.75);
  }
  for (side = [0, 1], i = [0 : 6]) translate([-16.4 + i * 3.7, NAVE[side][1], 9]) rotate(180 * side) bars(1.7, 1.75, 3, rise = 0.4);
  lead_roof(NAVE[0] + [0, 0.3], NAVE[1] - [0, 0.3], NAVE_TOP - 0.95, NAVE_TOP + 0.35);
  crest(NAVE[0], [NAVE[1][0], NAVE[0][1]], NAVE_TOP - 0.9);
  crest(NAVE[1], [NAVE[0][0], NAVE[1][1]], NAVE_TOP - 0.9);
  // The east gable, with the turret for a small bell on top.
  material(STONE) translate([NAVE[1][0], 4.6, 0]) rotate(90) slab(0.4, 0.05) polygon([[-4.9, NAVE_TOP - 1.5], [4.9, NAVE_TOP - 1.5], [4.9, NAVE_TOP + 0.1], [0, NAVE_TOP + 1.5], [-4.9, NAVE_TOP + 0.1]]);
  material(TRIM) translate([NAVE[1][0] - 0.2, 4.6, NAVE_TOP + 1.2]) pinnacle(0.7, 3);
  for (x = [-14.55, -7.15, 0.25]) for (y = [NAVE[0][1], NAVE[1][1]]) material(TRIM) translate([x, y, NAVE_TOP - 0.6]) pinnacle(0.32, 2.4);
}

module aisles() {
  openings() {
    material(STONE) {
      box([-20.3, -4, -0.5], [0.1, 0, AISLE_TOP - 0.7]);
      box([-20.3, 9.2, -0.5], [0.1, 13, AISLE_TOP - 0.7]);
    }
    for (x = [-15.2, -3.2]) translate([x, -4, 2.1]) window("pointed", 1.75, 3.7);
    for (x = [-17, -12.6, -8.2, -3.8]) translate([x, 13, 2.1]) rotate(180) window("pointed", 1.75, 3.7);
    for (v = [-2, 11.2]) translate([-20.3, v, 2.1]) rotate(-90) window("pointed", 1.5, 3.4);
  }
  for (x = [-15.2, -3.2]) translate([x, -4, 2.1]) bars(1.75, 3.7, 3);
  for (x = [-17, -12.6, -8.2, -3.8]) translate([x, 13, 2.1]) rotate(180) bars(1.75, 3.7, 3);
  material(LEAD) {
    hull() { box([-20.2, -3.9, AISLE_TOP - 0.75], [0.1, -3.8, AISLE_TOP - 0.7]); box([-20.2, -0.2, AISLE_TOP - 0.75], [0.1, 0, AISLE_TOP + 0.2]); }
    hull() { box([-20.2, 12.8, AISLE_TOP - 0.75], [0.1, 12.9, AISLE_TOP - 0.7]); box([-20.2, 9.2, AISLE_TOP - 0.75], [0.1, 9.3, AISLE_TOP + 0.2]); }
  }
  crest([-20.3, -4], [0, -4], AISLE_TOP - 0.7);
  crest([0, 13], [-20.3, 13], AISLE_TOP - 0.7);
  crest([-20.3, 0], [-20.3, -4], AISLE_TOP - 0.7);
  crest([-20.3, 13], [-20.3, 9], AISLE_TOP - 0.7);
  for (x = [-20, -12.6, -1]) translate([x, -4, 0]) material(STONE) buttress(0.65, [[0.95, 2.4], [0.6, 5.6]]);
  for (x = [-19.8, -14.8, -10.4, -6, -1.4]) translate([x, 13, 0]) rotate(180) material(STONE) buttress(0.65, [[0.95, 2.4], [0.6, 5.6]]);
}

// The two-storey porch, with a window of three lights over its round arch and niches beside it.
module porch() {
  PORCH = [[-11, -8.1], [-6, -3.9]];
  openings() {
    difference() {
      material(STONE) box([PORCH[0][0], PORCH[0][1], -0.5], [PORCH[1][0], PORCH[1][1], 8.6]);
      material(STONE) box([PORCH[0][0] + 0.6, PORCH[0][1] + 0.6, 0], [PORCH[1][0] - 0.6, PORCH[1][1] + 1, 4.6]);
    }
    translate([-8.5, PORCH[0][1], 0]) {
      opening("round", 2.4, 3.7, depth = 0.8, sides = TRIM, ring = TRIM, ring_width = 0.4, proud = 0.1);
      translate([0, 0, 5.6]) window("segmental", 1.9, 1.75);
    }
    for (s = [0, 1]) translate([PORCH[s][0], -6, 5.6]) rotate(s == 0 ? -90 : 90) window("segmental", 1.2, 1.5);
  }
  translate([-8.5, PORCH[0][1], 5.6]) bars(1.9, 1.75, 3, rise = 0.4);
  material("door") box([-9.2, -4.1, 0], [-7.8, -3.95, 2.6]);
  material("paving") box([-10.6, -8, -0.4], [-6.4, -4, 0.05]);
  material(TRIM) {
    translate([-8.5, PORCH[0][1], 0]) for (s = [-1, 1]) {
      box([s * 1.5 - 0.3, -0.12, 5.2], [s * 1.5 + 0.3, 0.02, 5.35]);
      box([s * 1.5 - 0.3, -0.3, 7], [s * 1.5 + 0.3, 0.02, 7.5]);
      translate([s * 1.5, -0.12, 5.35]) cylinder(r = 0.15, h = 1.2, $fn = 8);
    }
    for (p = [[-11, -8.1], [-6, -8.1]]) translate([p[0], p[1], 0]) {
      box([-0.3, -0.3, -0.5], [0.3, 0.3, 8.6]);
      translate([0, 0, 8.5]) pinnacle(0.4, 2.6);
    }
    box([PORCH[0][0] - 0.1, PORCH[0][1] - 0.1, 4.7], [PORCH[1][0] + 0.1, PORCH[0][1], 4.88]);
  }
  material(LEAD) box([PORCH[0][0] + 0.3, PORCH[0][1] + 0.3, 8.5], [PORCH[1][0] - 0.3, PORCH[1][1], 8.7]);
  crest(PORCH[0], [PORCH[1][0], PORCH[0][1]], 8.7);
  crest([PORCH[1][0], PORCH[0][1]], PORCH[1], 8.7);
  crest([PORCH[0][0], PORCH[1][1]], PORCH[0], 8.7);
}

// A transept: grey stone, a wide window and a parapet that rises to a low gable.
module transept(far, turn) {
  deep = 5.3;
  translate([4.8, 0, 0]) rotate(turn) translate([0, -far, 0]) {
    openings() {
      material(GREY) box([-4.8, 0, -0.5], [4.8, far, 7.7]);
      translate([0, 0, 2.6]) window("pointed", 3.3, 5.2);
      for (s = [-1, 1]) translate([s * 4.8, 2.4, 2.4]) rotate(90 * s) window("pointed", 1.5, 3.6);
    }
    translate([0, 0, 2.6]) bars(3.3, 5.2, 5);
    material(GREY) slab(0.4) polygon([[-4.8, 7.6], [4.8, 7.6], [4.8, 8.4], [1.2, 9.2], [0, 9.7], [-1.2, 9.2], [-4.8, 8.4]]);
    material(TRIM) {
      slab(0.02, 0.14) polygon([[-4.9, 7.5], [-4.9, 7.7], [-1.2, 8.5], [0, 8.95], [1.2, 8.5], [4.9, 7.7], [4.9, 7.5], [1.2, 8.3], [0, 8.75], [-1.2, 8.3]]);
      slab(0.45, 0.06) polygon([[-4.85, 8.35], [-4.85, 8.5], [-1.2, 9.3], [0, 9.8], [1.2, 9.3], [4.85, 8.5], [4.85, 8.35], [1.2, 9.15], [0, 9.65], [-1.2, 9.15]]);
      translate([0, 0.2, 9.6]) pinnacle(0.22, 1.1);
    }
    material(LEAD) box([-4.6, 0.3, 7.6], [4.6, far, 7.8]);
    for (s = [-1, 1]) stand([s * 4.8, s > 0 ? 0 : far - 0.4], [s * 4.8, s > 0 ? far - 0.4 : 0]) material(GREY) battlements([[0, 0], [far - 0.4, 0]], 0.35, 7.5, 8, 8.5, merlon = 1.1, gap = 0.6);
  }
}

module chancel() {
  openings() {
    house([NAVE[1][0], 0.2], [24, 9], 7, 11, STONE, LEAD, along = "x", overhang = 0.15);
    translate([24, 4.6, 2.6]) rotate(90) window("pointed", 3.8, 6);
    translate([21.9, 0.2, 2.3]) window("segmental", 2, 3);
    translate([21.9, 9, 2.3]) rotate(180) window("segmental", 2, 3);
  }
  translate([24, 4.6, 2.6]) rotate(90) bars(3.8, 6, 5);
  translate([21.9, 0.2, 2.3]) bars(2, 3, 3, rise = 0.5);
  material(TRIM) {
    translate([24.02, 4.6, 0]) rotate(90) slab(0.35, 0.08) polygon([[-4.8, 6.6], [-4.8, 7.1], [0, 11.5], [4.8, 7.1], [4.8, 6.6], [0, 11]]);
    translate([23.9, 4.6, 11.4]) { box([-0.07, -0.07, 0], [0.07, 0.07, 1.1]); box([-0.06, -0.32, 0.6], [0.06, 0.32, 0.74]); }
  }
  // A chapel stands on each side of it.
  for (north = [0, 1]) let (y = north == 0 ? -6.6 : 14.6, turn = 180 * north) {
    openings() {
      material(GREY) box([9.4, min(y, north == 0 ? 0.4 : 8.8), -0.5], [19.6, max(y, north == 0 ? 0.4 : 8.8), 6.4]);
      for (x = [12.3, 16.6]) translate([x, y, 2.9]) rotate(turn) window("segmental", 3, 3, rise = 0.6);
      if (north == 0) translate([16.8, y, -0.1]) opening("segmental", 0.95, 2.2, depth = 0.3, fill = "door", sides = TRIM, ring = TRIM, ring_width = 0.15);
      translate([19.6, north == 0 ? -3.4 : 11.6, 2.9]) rotate(90) window("segmental", 2.6, 2.9, rise = 0.6);
    }
    for (x = [12.3, 16.6]) translate([x, y, 2.9]) rotate(turn) bars(3, 3, 4, transom = 1.2, rise = 0.5);
    material(LEAD) box([9.5, min(y + 0.3, north == 0 ? 0.4 : 8.8), 6.3], [19.3, max(y - 0.3, north == 0 ? 0.4 : 8.8), 6.55]);
    if (north == 0) {
      crest([9.5, y], [19.6, y], 6.4, GREY);
      crest([19.6, y], [19.6, 0], 6.4, GREY);
    } else {
      crest([19.6, y], [9.5, y], 6.4, GREY);
      crest([19.6, 9], [19.6, y], 6.4, GREY);
    }
    for (x = [9.9, 14.4, 19.2]) translate([x, y, 0]) rotate(turn) material(GREY) buttress(0.6, [[0.8, 2.2], [0.5, 4.8]]);
  }
}

tower();
vanes();
nave();
aisles();
porch();
transept(8.3, 0);
translate([0, 0.4, 0]) transept(16, 180);
chancel();

// The churchyard: chest tombs near the path and a few headstones. The photographs show the two tombs by the transept, and the
// rest are a guess: [x, y, turn, kind].
for (g = [[-1.5, -10.8, 0, 1], [3.8, -11.6, 4, 1], [-14, -9.4, 0, 1], [-17.6, -12.2, 3, 0], [-15.4, -14.6, -4, 0], [-3, -14.8, 5, 0], [0.5, -16.4, -3, 0], [7.4, -14.4, 2, 0], [12.5, -11.2, 0, 1], [15.6, -13.4, -5, 0], [18.8, -11.4, 4, 0], [21.6, -8.8, 0, 0], [26.6, -2.4, 3, 0], [27.4, 3, -4, 0], [-10, 17.4, 2, 0], [-6.2, 18.6, -3, 0], [-13.4, 19, 5, 0]])
  translate([g[0], g[1], -0.05]) rotate(g[2]) material("lichened-stone") {
    if (g[3] == 1) {
      box([-0.95, -0.42, -0.4], [0.95, 0.42, 0.85]);
      box([-1.08, -0.54, 0.85], [1.08, 0.54, 0.98]);
      box([-1.05, -0.5, -0.4], [1.05, 0.5, 0.14]);
    } else rotate(90) slab(0.06, 0.06) translate([0, -0.4]) arch("segmental", 0.65, 1.45);
  }

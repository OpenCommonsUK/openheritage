// The Abbey House, south of the visitor centre. x runs along the old range, nearly east, and y nearly north. Zero is in the
// middle of the old range, 49.4 m above the sea, which is the level of the yard. Plans, ridges, eaves, dormers and chimneys are
// from the laser survey of 2016. The east side is measured on photograph commons-24899759, where a metre is about 33 pixels.
// Nothing open shows the other sides from the ground, so their windows and doors are guesses.

use <openheritage-1.scad>

STONE = "warm-rubble";
TRIM = "smooth-buff-stone";
SLATE = "slate";
TILE = "clay-tile";
RED = "red-limewash";          // the toothed brick under the eaves
FOOT = -1.5;

OLD = [-16, -5.1, 7.5, 5.3];  // the old range
OLD_EAVES = 8.1;
OLD_KNEE = 10.9;              // where the tiles meet the lead
OLD_TOP = 11.4;
EAVES = 9.1;                  // of the slate roofs
RIDGE = 12.45;                // 61.85 m above the sea
SOUTH = -7.6;                 // the south front of the east block
EAST = 22.8;                  // its east wall
NORTH = [8.8, 6, 25.4, 12.7]; // the range with the gable to the east
TALL = [11.7, -2.3, 16.9, 6.3];

// A block with a pitched roof. `hips` are how far each end of the ridge is from its wall
module range(a, eaves, ridge, along, hips = [0, 0], walls = STONE, roof = SLATE, over = 0.2, foot = FOOT) {
  material(walls) box([a[0], a[1], foot], [a[2], a[3], eaves]);
  mid = along == "x" ? (a[1] + a[3]) / 2 : (a[0] + a[2]) / 2;
  if (hips == [0, 0]) material(walls) hull() {
    box([a[0], a[1], eaves - 0.05], [a[2], a[3], eaves]);
    if (along == "x") box([a[0], mid - 0.02, ridge - 0.15], [a[2], mid + 0.02, ridge - 0.12]); else box([mid - 0.02, a[1], ridge - 0.15], [mid + 0.02, a[3], ridge - 0.12]);
  }
  material(roof) difference() {
    hull() {
      box([a[0] - over, a[1] - over, eaves - 0.12], [a[2] + over, a[3] + over, eaves - 0.02]);
      if (along == "x") box([a[0] - (hips[0] ? -hips[0] : over), mid - 0.03, ridge - 0.06], [a[2] + (hips[1] ? -hips[1] : over), mid + 0.03, ridge]);
      else box([mid - 0.03, a[1] - (hips[0] ? -hips[0] : over), ridge - 0.06], [mid + 0.03, a[3] + (hips[1] ? -hips[1] : over), ridge]);
    }
    if (hips == [0, 0]) hull() {
      if (along == "x") box([a[0] - 1, a[1] + 0.02, eaves - 0.5], [a[2] + 1, a[3] - 0.02, eaves - 0.1]); else box([a[0] + 0.02, a[1] - 1, eaves - 0.5], [a[2] - 0.02, a[3] + 1, eaves - 0.1]);
      if (along == "x") box([a[0] - 1, mid - 0.02, ridge - 0.3], [a[2] + 1, mid + 0.02, ridge - 0.2]); else box([mid - 0.02, a[1] - 1, ridge - 0.3], [mid + 0.02, a[3] + 1, ridge - 0.2]);
    }
  }
}

module stone_window(wide, high, lights, transoms = []) mullioned_window(wide, high, lights = lights, transoms = transoms, stone = TRIM, glass = "lattice-window", sides = TRIM, ring = TRIM, ring_width = 0.12, sill = TRIM);
module sash(wide = 1.1, high = 1.8) sash_window(wide, high, panes = [3, 2], sides = TRIM, ring = TRIM, ring_width = 0.18, sill = TRIM);

// White windows between stone mullions, as on the east side
module white_lights(wide, high, count) casement_window(wide, high, lights = count, panes = [2, 4], sides = TRIM, ring = TRIM, ring_width = 0.12, sill = TRIM);

module old_brick_stack(x, y, size) translate([x, y, 10.6]) chimney_stack(size, 2.2, stone = "old-red-brick", cap = "stepped", pots = 0);

// The tall stone stacks, with upright ribs and a moulded top: 64.85 m above the sea
module tall_stack(x, y, size) translate([x, y, 0]) {
  material("brown-sandstone") {
    box([-size.x / 2 - 0.12, -size.y / 2 - 0.12, 8.5], [size.x / 2 + 0.12, size.y / 2 + 0.12, 12.2]);
    box([-size.x / 2, -size.y / 2, 12], [size.x / 2, size.y / 2, 15.2]);
    for (sx = [-1, 1]) for (i = [0 : 3]) translate([sx * size.x / 2, -size.y / 2 + 0.08 + i * (size.y - 0.16) / 3, 12.1]) box([-0.05, -0.07, 0], [0.05, 0.07, 2.9]);
    for (sy = [-1, 1]) for (i = [0 : 3]) translate([-size.x / 2 + 0.08 + i * (size.x - 0.16) / 3, sy * size.y / 2, 12.1]) box([-0.07, -0.05, 0], [0.07, 0.05, 2.9]);
    for (k = [[0.07, 15.02], [0.15, 15.14], [0.24, 15.26]]) box([-size.x / 2 - k[0], -size.y / 2 - k[0], k[1]], [size.x / 2 + k[0], size.y / 2 + k[0], k[1] + 0.16]);
  }
}

// A row of brick teeth under an eave, from p to q with the outside on the right
module teeth(p, q, top = EAVES - 0.1) material(RED) {
  long = norm(q - p);
  stand(p, q) { box([0, -0.16, top - 0.26], [long, 0.05, top]); for (i = [0 : floor(long / 0.3) - 1]) translate([0.08 + i * 0.3, 0, top - 0.48]) box([0, -0.12, 0], [0.15, 0.05, 0.22]); }
}

part("old-range") {
  openings() {
    material(STONE) box([OLD[0], OLD[1], FOOT], [OLD[2], OLD[3], OLD_EAVES]);
    for (i = [0 : 5]) stand([OLD[0], OLD[1]], [OLD[2], OLD[1]]) translate([2.6 + i * 3.45, 0, 0]) {
      translate([0, 0, 0.3]) if (i == 3) opening("flat", 1.1, 2.2, fill = "door", sides = TRIM, ring = TRIM); else stone_window(1.5, 1.7, 3);
      translate([0, 0, 3.1]) if (i % 2 == 0) stone_window(1.6, 1.8, 3, [1.2]); else sash(1.1, 1.8);
      translate([0, 0, 5.8]) sash(1, 1.5);
    }
    for (i = [0 : 4]) stand([OLD[2], OLD[3]], [OLD[0], OLD[3]]) translate([2.4 + i * 3.6, 0, 0]) {
      translate([0, 0, 0.8]) if (i == 2) translate([0, 0, -0.75]) opening("flat", 1.2, 2.3, fill = "door", sides = TRIM, ring = TRIM); else sash(1.1, 1.7);
      translate([0, 0, 3.5]) sash(1.1, 1.8);
      translate([0, 0, 6.1]) sash(1, 1.3);
    }
  }
  material(TRIM) { box([OLD[0], OLD[1] - 0.2, OLD_EAVES - 0.25], [OLD[2], OLD[1] + 0.3, OLD_EAVES + 0.05]); box([OLD[0], OLD[3] - 0.3, OLD_EAVES - 0.25], [OLD[2] + 1.3, OLD[3] + 0.15, OLD_EAVES]); }
  // tiles up to a knee, then nearly flat lead
  material(TILE) translate([OLD[0] + 0.35, 0, 0]) rotate([90, 0, 90]) linear_extrude(OLD[2] - OLD[0] + 2)
    polygon([[OLD[1] - 0.05, OLD_EAVES - 0.1], [OLD[1] - 0.05, OLD_EAVES], [-2.5, OLD_KNEE], [2.6, OLD_KNEE], [OLD[3] + 0.05, OLD_EAVES], [OLD[3] + 0.05, OLD_EAVES - 0.1]]);
  material("lead") translate([OLD[0] + 0.3, 0, 0]) rotate([90, 0, 90]) linear_extrude(OLD[2] - OLD[0] + 1)
    polygon([[-2.6, OLD_KNEE - 0.1], [-2.6, OLD_KNEE + 0.05], [0, OLD_TOP], [2.7, OLD_KNEE + 0.05], [2.7, OLD_KNEE - 0.1]]);
  material(STONE) translate([OLD[0], 0, 0]) rotate([90, 0, 90]) linear_extrude(0.4)
    polygon([[OLD[1], 8], [OLD[1], OLD_EAVES + 0.2], [-2.5, OLD_KNEE + 0.2], [0, OLD_TOP + 0.2], [2.6, OLD_KNEE + 0.2], [OLD[3], OLD_EAVES + 0.2], [OLD[3], 8]]);
  for (i = [0 : 5]) translate([-12.8 + i * 3.45, -4.55, OLD_EAVES + 0.55]) dormer(1.1, 0.95, 1.08, walls = "lead", roof = "lead", kind = "flat", rise = 0.15) casement_window(0.85, 0.75, lights = 2, panes = [1, 2], sides = "lead");
  for (x = [-9.1, -5.1, -1.9, 3, 7.7]) translate([x, 4.75, OLD_EAVES + 0.6]) rotate(180) dormer(1, 1, 1.03, walls = "lead", roof = "lead", kind = "flat", rise = 0.2) casement_window(0.8, 0.8, lights = 2, panes = [1, 2], kind = "segmental", rise = 0.15, sides = "lead");
  old_brick_stack(-14.4, -0.4, [1, 1.9]);
  old_brick_stack(-3.7, 0.1, [1, 2.2]);
  old_brick_stack(6.2, 2.3, [0.9, 1.6]);
  old_brick_stack(6.2, -1.8, [0.9, 1.5]);
}

part("east-block") {
  // the two gabled ranges to the south, the roof between them, and the taller block behind
  openings() {
    union() {
      range([6.7, SOUTH, 12.6, 5.3], EAVES + 0.1, RIDGE, "y", [0, 0]);
      range([9.6, SOUTH + 0.3, 19.6, -0.9], EAVES + 0.1, RIDGE - 0.2, "x");
      range([16.9, SOUTH, EAST, 6.3], EAVES, RIDGE, "y");
      for (b = [[9.7, 5.2, 2], [20, 5, 1.7]]) translate([b[0], SOUTH, 0]) bay(b[1], b[2], 9, STONE, roof = "lead", rise = 0.15) union() {
        for (z = [0.8, 4.6]) translate([0, 0, z]) stone_window(max($wide - 0.5, 0.6), 2, $wide > 2 ? 3 : 1, [1.4]);
      }
      material(STONE) box([EAST - 0.1, 1.5, FOOT], [24, 6.1, 8.5]);
    }
    stand([12.8, SOUTH + 0.3], [16.8, SOUTH + 0.3]) translate([2, 0, 0]) { translate([0, 0, 0.1]) opening("flat", 1.3, 2.4, fill = "door", sides = TRIM, ring = TRIM); translate([0, 0, 4.8]) stone_window(1.8, 1.8, 3); }
    // the east side, below the dormers
    stand([24, 1.5], [24, 6.1]) translate([1.3, 0, 6.1]) white_lights(0.7, 1.55, 1);
    stand([24, 1.5], [24, 6.1]) translate([1.6, 0, 1]) stone_window(1.2, 1.5, 2);
    for (x = [9.65, 19.85]) stand([0, SOUTH], [30, SOUTH]) translate([x, 0, 9.6]) white_lights(1.3, 1.2, 2);
  }
  material("lead") translate([EAST - 0.1, 1.4, 8.45]) rotate([0, 4, 0]) box([-0.1, 0, -0.05], [1.4, 4.7, 0.08]);
  openings() {
    range(TALL, 12.55, 15, "y", over = 0.02, foot = 8);
    // the round-headed window that shows in its north gable
    stand([TALL[2], TALL[3]], [TALL[0], TALL[3]]) translate([2.6, 0, 12.3]) opening("round", 1.3, 1, fill = "lattice-window", sides = TRIM);
  }
  stand([TALL[2], TALL[3]], [TALL[0], TALL[3]]) translate([2.6, 0, 0]) gable(5.2, 12.55, 15, STONE, TRIM, up = 0.18, thick = 0.35);
  stand([TALL[0], TALL[1]], [TALL[2], TALL[1]]) translate([2.6, 0, 0]) gable(5.2, 12.55, 15, STONE, TRIM, up = 0.18, thick = 0.35);
  // two timbered dormers to the east, and a small one to the south
  for (y = [-3.6, 3.4]) translate([EAST - 0.25, y, EAVES + 0.2]) rotate(90) {
    dormer(1.35, 1.75, 1.13, walls = STONE, roof = SLATE, kind = "gabled", rise = 0.8) casement_window(0.95, 1.5, lights = 2, panes = [2, 4], sides = STONE);
    material("white-paint") translate([0, 0, 1.72]) slab(0.05, 0.03) polygon([[-0.6, 0], [0.6, 0], [0, 0.68]]);
    material("dark-timber") { for (x = [-0.6, 0.6]) box([x - 0.06, -0.06, 0], [x + 0.06, 0.02, 1.75]); box([-0.62, -0.07, 1.68], [0.62, 0.02, 1.8]); box([-0.05, -0.07, 1.75], [0.05, 0.02, 2.35]); }
  }
  translate([14.8, SOUTH + 0.55, EAVES + 0.35]) dormer(1.2, 1, 1, walls = STONE, roof = SLATE, kind = "gabled", rise = 0.65) casement_window(0.8, 0.8, lights = 2, panes = [1, 2], sides = STONE);
  teeth([EAST, SOUTH], [EAST, 1.5]);
  // the oriel over the conservatory
  translate([EAST, -3.6, 0]) rotate(90) { bay(2.3, 0.65, 8.7, STONE, roof = "lead", rise = 0.1, foot = 4.9) translate([0, 0, 1.4 + 4.9]) white_lights(max($wide - 0.25, 0.35), 1.5, $wide > 1 ? 2 : 1); }
  material(TRIM) for (z = [5.6, 8]) box([EAST - 0.05, SOUTH, z], [EAST + 0.09, 1.5, z + 0.13]);
  tall_stack(16.5, -4.3, [0.8, 1.85]);
  tall_stack(18.8, 1.25, [1.8, 0.8]);
}

part("north-range") {
  a = NORTH;
  openings() {
    range(a, EAVES + 0.05, RIDGE, "x");
    stand([a[2], a[1]], [a[2], a[3]]) translate([3.35, 0, 0]) {       // the gable to the east
      translate([0, 0, 6.1]) white_lights(1.95, 1.6, 4);
      translate([0, 0, 9.3]) white_lights(1.4, 1.3, 3);
      translate([0, 0, 1]) stone_window(1.8, 1.6, 3);
    }
    stand([a[2], a[3]], [a[0], a[3]]) {
      translate([7.6, 0, 5.8]) white_lights(0.75, 1.75, 1);
      for (x = [2.5, 7.6, 12.5]) translate([x, 0, 1]) stone_window(1.2, 1.4, 2);
    }
    stand([a[0], a[3]], [a[0], a[1]]) translate([3.35, 0, 0]) for (z = [1, 5.8]) translate([0, 0, z]) stone_window(1.6, 1.7, 3);
  }
  material(TRIM) { // two string courses
    for (z = [5.45, 8]) { box([a[2] - 0.05, a[1], z], [a[2] + 0.09, a[3] + 0.09, z + 0.13]); box([a[0], a[3] - 0.05, z], [a[2] + 0.09, a[3] + 0.09, z + 0.13]); }
  }
  teeth([a[2], a[3]], [a[0], a[3]]);
  // brick teeth up the gable, and a brick ring at its top
  mid = (a[1] + a[3]) / 2;
  material(RED) {
    // a broad band under the slates, with teeth along its lower edge
    stand([a[2], a[1]], [a[2], a[3]]) translate([(a[3] - a[1]) / 2, 0, 0]) {
      slab(0.05, 0.16) difference() {
        polygon([[-3.42, 8.62], [-3.42, 9.04], [0, RIDGE - 0.08], [3.42, 9.04], [3.42, 8.62], [0, RIDGE - 0.5]]);
      }
      for (s = [-1, 1], i = [0 : 13]) translate([s * (3.25 - i * 0.24), 0, 8.5 + i * 0.234]) box([-0.06, -0.12, 0], [0.06, 0.05, 0.34]);
    }
    translate([a[2], mid, 11.3]) rotate([0, 90, 0]) difference() { translate([0, 0, -0.05]) cylinder(r = 0.27, h = 0.16, $fn = 16); translate([0, 0, -0.1]) cylinder(r = 0.14, h = 0.3, $fn = 12); }
  }
  translate([17.8, a[3] - 0.3, EAVES + 0.25]) rotate(180) dormer(1.5, 1.7, 1, walls = STONE, roof = SLATE, kind = "gabled", rise = 0.8) casement_window(0.75, 1.4, lights = 2, panes = [1, 4], sides = STONE);
  tall_stack(15.9, 9.2, [0.8, 2.2]);
  tall_stack(18.6, 6.15, [1.75, 0.8]);
}

// The white glasshouse at the foot of the east side
part("conservatory") translate([EAST, -2.1, 0]) {
  // the roof falls from 53.4 to 52.5 m above the sea, on the laser points of 2020
  RIM = [[0, -5.1], [1.6, -5], [3.4, -3.8], [4.7, -2], [4.7, -0.6], [3, 1.6], [0, 2.7]];
  material("white-paint") { translate([0, 0, -0.5]) linear_extrude(1.1) polygon(RIM); translate([0, 0, 2.85]) linear_extrude(0.12) polygon(RIM); }
  for (i = [0 : 5]) let (p = RIM[i], q = RIM[i + 1], long = norm(q - p)) {
    material("glass") stand(p, q) box([0.02, 0.06, 0.55], [long - 0.02, 0.1, 2.9]);
    material("white-paint") stand(p, q) box([-0.06, 0, 0.5], [0.06, 0.12, 2.9]);
    material("white-paint") bar([p.x, p.y, 3], [0, p.y * 0.45, 4.05], 0.09);
    material("white-paint") let (m = (p + q) / 2) bar([m.x, m.y, 3], [0, m.y * 0.45, 4.05], 0.07);
    material("window-glass") hull() for (k = [[p.x, p.y, 2.95], [q.x, q.y, 2.95], [0, p.y * 0.45, 4], [0, q.y * 0.45, 4]]) translate(k) cube(0.03, center = true);
  }
}

part("west-wing") {
  LOW = -3.4;
  openings() {
    union() {
      range([-31.8, -5.1, -15.9, 4.3], 2.55, 5.35, "x", over = 0.12, foot = LOW);
      range([-28, 4.3, -14.2, 10], 2.5, 4.3, "x", over = 0.12, foot = LOW + 1.5);
    }
    stand([-31.8, -5.1], [-15.9, -5.1]) for (i = [0 : 3]) translate([2.2 + i * 3.8, 0, -1.6]) stone_window(1.5, 1.8, 3);
    stand([-31.8, 4.3], [-31.8, -5.1]) translate([4.7, 0, -1.6]) stone_window(2, 2, 4);
    stand([-14.2, 10], [-28, 10]) for (i = [0 : 2]) translate([3 + i * 4, 0, 0.2]) stone_window(1.2, 1.3, 2);
  }
  stand([-31.8, 4.3], [-31.8, -5.1]) translate([4.7, 0, 0]) gable(9.4, 2.55, 5.35, STONE, TRIM, up = 0.2);
}

// The old wall that joins the house to the Cholmleys' new wing, with a tiled lean-to behind it
part("yard-wall") {
  material("stained-rubble") {
    box([-14.4, 5, FOOT], [-13.1, 22.6, 10.1]);
    box([-14.4, 17.5, 10], [-13.1, 22.6, 11]);
    box([-14.4, 5, 10], [-13.1, 7.5, 10.4]);
  }
  openings() {
    lean_to([-13.2, 5.2], [-10.4, 18.2], 8.4, 9.35, STONE, TILE, up = "-x", base = FOOT);
    stand([-10.4, 5.2], [-10.4, 18.2]) for (i = [0 : 3]) translate([1.8 + i * 3.1, 0, 0]) { translate([0, 0, 0.9]) stone_window(1.2, 1.4, 2); translate([0, 0, 4.6]) stone_window(1.2, 1.4, 2); }
  }
}

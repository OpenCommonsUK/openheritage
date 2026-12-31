// The Abbey Lodge and its archway, north-west of the abbey. x runs nearly east and y nearly north, so the front is at plus y.
// Zero is 51.15 m above the sea, where the arch meets the lodge. Plans, ridges, eaves, chimneys and the small gables are from
// the laser surveys. Openings on the north and west are read from photographs 157304572 and 134465259.

use <openheritage-1.scad>

STONE = "warm-rubble";
TRIM = "smooth-buff-stone";
ROOF = "slate";
FOOT = -0.8;

WEST = -5.2;                       // ends of the lodge
NORTH = 4;
SOUTH = -4;
RIDGE = [-1.4, 6.95];              // [y, height]. The roof comes much lower on the north
LOW = 3.95;                        // eaves on the north
HIGH = 5.75;                       // eaves on the south

GATE = [-0.2, -4, 5.6, 2.8];       // the archway
GATE_MIDDLE = 2.7;
GATE_EAVES = 5.75;
GATE_RIDGE = 8.35;

module across(from, to) translate([from, 0, 0]) rotate([90, 0, 90]) linear_extrude(to - from) children();
module white(wide, high, lights = 2) casement_window(wide, high, lights = lights, panes = [2, 2], sides = TRIM, ring = TRIM, ring_width = 0.12, sill = TRIM);

part("lodge") {
  openings() {
    material(STONE) across(WEST, 0.3) polygon([[SOUTH, FOOT], [NORTH, FOOT], [NORTH, LOW], [RIDGE[0], RIDGE[1] - 0.12], [SOUTH, HIGH]]);
    stand([0, NORTH], [WEST, NORTH]) { translate([1.35, 0, 1.5]) white(0.8, 1); translate([3.6, 0, 1.55]) white(1.35, 1); }
    stand([WEST, NORTH], [WEST, SOUTH]) translate([3.1, 0, 3.85]) white(0.95, 0.85);
    stand([WEST, SOUTH], [0, SOUTH]) for (x = [1.3, 3.1]) translate([x, 0, 1.2]) white(1.1, 1.3);
  }
  material(ROOF) across(WEST - 0.15, 0.4) polygon([[SOUTH - 0.2, HIGH - 0.09], [SOUTH - 0.2, HIGH + 0.03], [RIDGE[0], RIDGE[1] + 0.05], [NORTH + 0.25, LOW - 0.09], [NORTH + 0.25, LOW - 0.21], [RIDGE[0], RIDGE[1] - 0.09]]);
  // small stone teeth under the eaves and up the west gable, and a band across it
  material(TRIM) {
    for (i = [0 : 17]) box([WEST + 0.1 + i * 0.28, NORTH - 0.05, LOW - 0.42], [WEST + 0.24 + i * 0.28, NORTH + 0.08, LOW - 0.22]);
    for (i = [0 : 17]) let (t = (i + 0.5) / 18, y = NORTH + (RIDGE[0] - NORTH) * t) translate([WEST, y, LOW + (RIDGE[1] - LOW) * t - 0.4]) box([-0.08, -0.08, 0], [0.05, 0.08, 0.2]);
    for (i = [0 : 7]) let (t = (i + 0.5) / 8, y = SOUTH + (RIDGE[0] - SOUTH) * t) translate([WEST, y, HIGH + (RIDGE[1] - HIGH) * t - 0.4]) box([-0.08, -0.08, 0], [0.05, 0.08, 0.2]);
    box([WEST - 0.08, SOUTH, 4.75], [WEST + 0.05, 0.1, 4.87]);
    for (i = [0 : 13]) box([WEST - 0.06, SOUTH + 0.1 + i * 0.29, 4.58], [WEST + 0.05, SOUTH + 0.24 + i * 0.29, 4.76]);
  }
  translate([-1.6, 3.4, 4.32]) rotate(180) dormer(1.6, 0.95, 0.57, walls = STONE, roof = ROOF, kind = "gabled", rise = 0.5) casement_window(1.2, 0.82, lights = 2, panes = [2, 2], sides = STONE);
  // two small gables in the south wall
  for (x = [-3.6, -1.6]) {
    material(STONE) hull() { box([x - 0.85, SOUTH, 5.4], [x + 0.85, RIDGE[0], 5.6]); box([x - 0.02, SOUTH, 6.75], [x + 0.02, RIDGE[0], 6.78]); }
    material(ROOF) for (s = [-1, 1]) hull() { box([x + s * 0.98 - 0.02, SOUTH - 0.12, 5.55], [x + s * 0.98 + 0.02, RIDGE[0], 5.65]); box([x - 0.02, SOUTH - 0.12, 6.82], [x + 0.02, RIDGE[0], 6.92]); }
    stand([x - 1, SOUTH], [x + 1, SOUTH]) translate([1, 0, 5]) white(0.8, 0.9);
  }
  translate([-4.35, -1.6, 6.3]) rotate(90) tudor_chimney(2, 2.85, foot = 0.7, radius = 0.3, patterns = ["octagonal"], stone = "dark-red-brick");
}

module gate_front() polygon([[GATE[0], FOOT], [GATE[2], FOOT], [GATE[2], GATE_EAVES], [GATE_MIDDLE, GATE_RIDGE - 0.1], [GATE[0], GATE_EAVES]]);

part("arch") {
  mid = GATE_MIDDLE; half = (GATE[2] - GATE[0]) / 2;
  ENDS = [[[GATE[2], GATE[3]], [GATE[0], GATE[3]]], [[GATE[0], GATE[1]], [GATE[2], GATE[1]]]];
  openings() {
    union() {
      material(STONE) translate([0, GATE[3], 0]) rotate([90, 0, 0]) linear_extrude(GATE[3] - GATE[1]) difference() {
        gate_front();
        translate([mid, -0.1]) arch("pointed", 2.7, 3.5, 1.5);
        translate([mid - 1.35, -2]) square([2.7, 2]);
      }
      for (e = ENDS) stand(e[0], e[1]) translate([half, 0, 0]) gable(half * 2, GATE_EAVES, GATE_RIDGE, STONE, TRIM, up = 0.12, thick = 0.3);
    }
    // the round window over each end of the arch, deep in its stone ring
    for (e = ENDS) stand(e[0], e[1]) translate([half, 0, 5.15])
      round_window(1.1, bars = "cross", depth = 0.3, frame = "darkened-stone", glass = "window-glass", sides = "golden-stone", ring = TRIM, ring_width = 0.2, proud = 0.07);
  }
  for (e = ENDS) stand(e[0], e[1]) translate([half, 0, 0]) material("golden-stone")
    slab(0.05, 0.08) difference() { arch("pointed", 3.5, 4, 1.9); translate([0, -0.1]) arch("pointed", 3.1, 3.8, 1.75); }
  material(ROOF) for (s = [-1, 1]) hull() {
    box([mid + s * (half + 0.12) - 0.03, GATE[1] + 0.25, GATE_EAVES - 0.16], [mid + s * (half + 0.12) + 0.03, GATE[3] - 0.25, GATE_EAVES - 0.06]);
    box([mid - 0.03, GATE[1] + 0.25, GATE_RIDGE - 0.1], [mid + 0.03, GATE[3] - 0.25, GATE_RIDGE]);
  }
}

// The glass porch on the west side
part("porch") translate([WEST, 0, 0]) {
  material("grey-paint") {
    box([-1.35, -0.4, 2.65], [0.05, 3.3, 2.9]);
    for (y = [-0.3, 1, 2.1, 3.1]) box([-1.25, y, -0.5], [-1.13, y + 0.12, 2.7]);
  }
  material("glass-wall") { box([-1.21, -0.25, -0.3], [-1.17, 1, 2.66]); box([-1.21, 2.1, -0.3], [-1.17, 3.2, 2.66]); for (y = [-0.26, 3.16]) box([-1.2, y, -0.3], [0.02, y + 0.04, 2.66]); }
  material("shadow") box([-0.03, 0.2, 0], [0.02, 2.8, 2.5]);
}

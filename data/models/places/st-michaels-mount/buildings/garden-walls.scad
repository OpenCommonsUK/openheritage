// The walled terraces below the south-east side of the castle. Zero is grid 151490 29808 at 20 m above the sea.
// x runs along the terraces and y up the slope towards the castle. Levels are from the Environment Agency laser survey.
use <openheritage-1.scad>
use <stone-urn.scad>

WEST = -16.5;          // the west end wall
CROSS = 3.5;           // the wall between the terraces and the lawn
EAST = 14.5;           // the far side of the lawn
LOW = 2.15;  MIDDLE = 4.5;  HIGH = 7.5;  LAWN = 4.9;
// edges across the slope: outer wall, lower retaining wall, upper retaining wall, foot of the rock
V0 = -5.2;  V1 = -1.8;  V2 = 4.6;  V3 = 8.6;

module slab(x0, x1, y0, y1, top, what, foot = -3) {
  material(what) translate([x0, y0, foot]) cube([x1 - x0, y1 - y0, top - foot]);
}
// a wall with a coping; `face` is what it is built of
module wall(a, b, foot, top, thick = 0.5, face = "granite-rubble", cope = "granite") {
  d = b - a; l = norm(d);
  translate([a[0], a[1], 0]) rotate(atan2(d[1], d[0])) {
    material(face) translate([0, -thick / 2, foot]) cube([l, thick, top - foot - 0.14]);
    material(cope) translate([-0.05, -thick / 2 - 0.08, top - 0.16]) cube([l + 0.1, thick + 0.16, 0.16]);
  }
}
module plant(x, y, z, r, what) { translate([x, y, z - 0.05]) clipped_dome(r, r * 1.2, plant = what, sides = 8); }
// a bed of earth with rows of clumps; `s` varies which plant comes where
module bed(x0, x1, y0, y1, z, step = 0.9, s = 0) {
  slab(x0, x1, y0, y1, z + 0.1, "bare-earth", z - 0.3);
  nx = floor((x1 - x0) / step); ny = max(1, floor((y1 - y0) / step));
  for (i = [0:nx-1], j = [0:ny-1]) let (k = (i * 7 + j * 3 + s) % 6)
    plant(x0 + (i + 0.5) * (x1 - x0) / nx + 0.12 * sin(k * 77 + i * 31), y0 + (j + 0.5) * (y1 - y0) / ny, z + 0.1,
          [0.36, 0.25, 0.42, 0.22, 0.32, 0.28][k], ["pale-sage-paint", "box-hedge", "hedge", "yellow-paint", "pale-sage-paint", "yew-hedge"][k]);
}

// the three levels, each with a brick path and beds
slab(WEST, CROSS, V0, V1 + 0.05, LOW, "worn-brick");
slab(WEST, CROSS, V1, V2 + 0.05, MIDDLE, "worn-brick");
slab(WEST, CROSS, V2, V3, HIGH, "worn-brick");
bed(WEST + 3.4, CROSS - 1.2, V0 + 0.45, V1 - 1.2, LOW, s = 2);
bed(WEST + 2.2, CROSS - 1.8, V1 + 1.5, V2 - 1.4, MIDDLE);
bed(WEST + 1.2, CROSS - 1.2, V1 + 0.4, V1 + 0.8, MIDDLE, 0.8, 1);
bed(WEST + 1.2, CROSS - 1.2, V2 - 0.8, V2 - 0.35, MIDDLE, 0.7, 4);
bed(WEST + 1.0, CROSS - 1.0, V2 + 1.6, V3 - 0.4, HIGH, s = 3);

// outer wall of granite, then the two retaining walls, faced with brick
wall([WEST, V0], [CROSS, V0], -3, LOW + 0.95);
wall([WEST, V1], [CROSS, V1], LOW - 0.5, MIDDLE + 0.7, 0.55, "tudor-brick");
wall([WEST, V2], [CROSS, V2], MIDDLE - 0.5, HIGH + 0.6, 0.55, "tudor-brick");
wall([WEST + 0.2, V3], [CROSS, V3], HIGH - 1, HIGH + 1.2);
// the west end: a tall wall of brick on the upper part, stepping down in granite
wall([WEST, V1], [WEST, V3], -2, HIGH + 1.9, 0.6, "tudor-brick");
wall([WEST, V0], [WEST, V1], -3, MIDDLE + 0.6, 0.6);
// the high granite wall across, sloping down to the sea side
material("granite-rubble") translate([CROSS, 0, 0]) rotate([90, 0, 90]) linear_extrude(0.65, center = true)
  polygon([[V0 - 0.2, -3], [V3 + 0.2, -3], [V3 + 0.2, HIGH + 1.6], [V2, HIGH + 1], [V1, MIDDLE + 1.4], [V0 - 0.2, LOW + 1.5]]);
material("granite") for (p = [[[V3 + 0.2, HIGH + 1.6], [V2, HIGH + 1]], [[V2, HIGH + 1], [V1, MIDDLE + 1.4]], [[V1, MIDDLE + 1.4], [V0 - 0.2, LOW + 1.5]]])
  bar([CROSS, p[0][0], p[0][1]], [CROSS, p[1][0], p[1][1]], 0.8);

// the square lawn beside them, inside a low wall
slab(CROSS, EAST, -2.4, 6, LAWN, "short-grass");
wall([CROSS, -2.4], [EAST, -2.4], -2, LAWN + 0.7);
wall([EAST, -2.4], [EAST, 6], -1, LAWN + 0.7);
wall([EAST, 6], [CROSS, 6], LAWN - 1, LAWN + 0.7);

// the little shelter at the west end, open to the garden, under slates
difference() {
  material("granite-rubble") translate([WEST + 0.2, V0 + 0.2, LOW - 0.3]) cube([2.3, 3.4, 4.6]);
  material("shadow") translate([WEST + 0.9, V0 + 0.8, MIDDLE]) cube([2.5, 2.2, 1.75]);
}
translate([0, 0, MIDDLE + 1.9]) house([WEST + 0.1, V0 + 0.1], [WEST + 2.8, V0 + 3.7], 0.05, 0.9, walls = "granite-rubble",
                                      roof = "slate", along = "y", overhang = 0.2, base = -0.1);

// stone urns on the walls
for (p = [[-9, V1, MIDDLE + 0.7], [-2, V1, MIDDLE + 0.7], [WEST, V2, HIGH + 1.9], [CROSS, V2, HIGH + 0.9]])
  translate(p) stone_urn();

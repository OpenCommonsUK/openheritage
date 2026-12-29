// Nash Conservatory. Lengths are in metres, and zero is 5.82 m above sea level. The laser surveys of 2018 and 2021 give the
// walls and the roof, and x runs along its ridge. The columns, windows and glazing are measured from photographs of the west
// end and the south side. No photograph shows the other two, which are taken to be alike, without the columns.

use <openheritage-1.scad>

SEA = 5.82;
LONG = [-14.6, 12.9];
WIDE = [-5.2, 9.2];
MIDDLE = (WIDE[0] + WIDE[1]) / 2;  HALF = (WIDE[1] - WIDE[0]) / 2;
EAVES = 12.1 - SEA;
RIDGE = 14.55 - SEA;
STONE = "stone";
SILL = 1.2;  HEAD = 5.6;
BAYS = 12;  BAY = (LONG[1] - LONG[0] - 1.1) / BAYS;
COLUMNS = [-5.8, -3.48, -1.16, 1.16, 3.48, 5.8];

module west() translate([LONG[0], MIDDLE, 0]) rotate(-90) children();
module east() translate([LONG[1], MIDDLE, 0]) rotate(90) children();
module side(s) translate([(LONG[0] + LONG[1]) / 2, s < 0 ? WIDE[0] : WIDE[1], 0]) rotate(s < 0 ? 0 : 180) children();
function under(x) = EAVES + (RIDGE - EAVES) * (1 - abs(x) / HALF) - 0.32;

// The four windows and the door between the columns, and the windows in the gable
module holes(gable = true) {
  for (i = [0 : 4]) let (x = (COLUMNS[i] + COLUMNS[i + 1]) / 2) translate([x - 1.05, i == 2 ? 0 : 0.95]) square([2.1, i == 2 ? 5.6 : 4.65]);
  if (gable) for (w = [[-0.9, 0.9], [1.3, 3.1], [-3.1, -1.3], [3.55, 5], [-5, -3.55]])
    polygon(concat([[w[0], EAVES + 0.15], [w[1], EAVES + 0.15], [w[1], max(EAVES + 0.2, under(w[1]))]], w[0] < 0 && w[1] > 0 ? [[0, under(0)]] : [], [[w[0], max(EAVES + 0.2, under(w[0]))]]));
}
module panes(wide, low, high, across, up) {
  for (i = [0 : across]) translate([-wide / 2 + i * wide / across - 0.025, low]) square([0.05, high - low]);
  for (i = [0 : up]) translate([-wide / 2, low + i * (high - low) / up - 0.025]) square([wide, 0.05]);
}
module gable_end() difference() {
  material(STONE) slab(0.55) polygon([[-HALF, -0.5], [HALF, -0.5], [HALF, EAVES], [0, RIDGE], [-HALF, EAVES]]);
  material(STONE) translate([0, -1, 0]) slab(3) holes();
}

for (s = [0, 1]) {
  if (s == 0) west() gable_end(); else east() gable_end();
}
west() material("timber") translate([0, 0.35, 0]) slab(0.02, 0.03) intersection() { panes(12, 0.9, 9, 24, 14); holes(); }
east() material("timber") translate([0, 0.35, 0]) slab(0.02, 0.03) intersection() { panes(12, 0.9, 9, 24, 14); holes(); }
for (e = [0, 1]) translate([e ? LONG[1] - 0.42 : LONG[0] + 0.38, MIDDLE, 0]) rotate(90) material("glass") slab(0.03) holes();

// The long sides: twelve windows between flat piers
for (s = [-1, 1]) side(s) {
  difference() {
    material(STONE) box([-(LONG[1] - LONG[0]) / 2, 0, -0.5], [(LONG[1] - LONG[0]) / 2, 0.45, EAVES]);
    for (i = [0 : BAYS - 1]) material(STONE) translate([(i - (BAYS - 1) / 2) * BAY, 0, 0]) box([-0.82, -1, SILL], [0.82, 2, HEAD]);
  }
  material(STONE) {
    for (i = [0 : BAYS]) translate([(i - BAYS / 2) * BAY, 0, 0]) { box([-0.27, -0.1, SILL], [0.27, 0.1, HEAD]); box([-0.33, -0.15, HEAD - 0.18], [0.33, 0.1, HEAD]); box([-0.33, -0.15, SILL - 0.05], [0.33, 0.1, SILL + 0.15]); }
    box([-13.85, -0.2, -0.5], [13.85, 0.1, SILL - 0.25]);
    box([-13.95, -0.35, EAVES - 0.2], [13.95, 0.1, EAVES]);
  }
  for (i = [0 : BAYS - 1]) translate([(i - (BAYS - 1) / 2) * BAY, 0.3, 0]) {
    material("glass") slab(0.03) translate([-0.82, SILL]) square([1.64, HEAD - SILL]);
    material("cream-paint") slab(0.02, 0.05) panes(1.64, SILL, HEAD, 4, 8);
  }
}
// The west end has six Ionic columns in front of the glass
west() material(STONE) {
  box([-HALF - 0.2, -0.5, -0.5], [-0.95, 0.1, 0.6]);  box([0.95, -0.5, -0.5], [HALF + 0.2, 0.1, 0.6]);
  for (x = COLUMNS) translate([x, -0.12, 0]) {
    box([-0.42, -0.42, 0.55], [0.42, 0.42, 0.95]);
    translate([0, 0, 0.95]) turned([[0.4, 0], [0.4, 0.12], [0.33, 0.2], [0.33, 1.9], [0.28, 4.25]], 24);
    box([-0.42, -0.33, 5.16], [0.42, 0.33, 5.3]);
    for (s = [-1, 1]) translate([s * 0.34, 0.33, 5.08]) rotate([90, 0, 0]) cylinder(r = 0.17, h = 0.66, $fn = 14);
  }
  box([-HALF - 0.05, -0.55, 5.3], [HALF + 0.05, 0.1, EAVES - 0.28]);
  for (s = [-1, 1]) box([s * 6.75 - 0.42, -0.35, 0.5], [s * 6.75 + 0.42, 0.1, 5.35]);
}
for (e = [0, 1]) translate([e ? LONG[1] : LONG[0], MIDDLE, 0]) rotate(e ? 90 : -90) material(STONE) {
  box([-HALF - 0.4, -0.7, EAVES - 0.28], [HALF + 0.4, 0.1, EAVES - 0.02]);
  for (s = [-1, 1]) mirror([s < 0 ? 1 : 0, 0]) slab(0.1, 0.7) polygon([[HALF + 0.4, EAVES - 0.05], [HALF + 0.4, EAVES + 0.22], [0, RIDGE + 0.27], [0, RIDGE]]);
}
// The door in the middle, and two boxes of plants in front
west() translate([0, 0.2, 0]) {
  material("timber") slab(0.02, 0.1) difference() { translate([-0.75, 0]) square([1.5, 3.1]); for (x = [-0.6, 0.06]) { translate([x, 0.75]) square([0.54, 1.55]); translate([x, 2.5]) square([0.54, 0.45]); } }
  material("timber") slab(0.02, 0.06) for (x = [-0.34, 0.32]) translate([x, 0.75]) square([0.03, 1.55]);
}
west() for (s = [-1, 1]) translate([s * 2.35, -1.6, 0]) { material("dark-timber") box([-1.2, -0.45, -0.2], [1.2, 0.45, 0.75]); material("hedge") hull() { box([-1.05, -0.35, 0.7], [1.05, 0.35, 0.95]); box([-0.6, -0.15, 1], [0.6, 0.15, 1.3]); } }
material("paving") translate([LONG[0], WIDE[0], 0]) box([0.3, 0.3, -0.1], [26.9, 14, 0.03]);

// The roof is glass on white bars
module roof(low, high) rotate([90, 0, 90]) linear_extrude(LONG[1] - LONG[0] - 0.2)
  for (s = [0, 1]) mirror([s, 0]) polygon([[0, RIDGE + low], [HALF + 0.2, EAVES + low], [HALF + 0.2, EAVES + high], [0, RIDGE + high]]);
translate([LONG[0] + 0.1, MIDDLE, 0]) material("glass") roof(0.02, 0.06);
material("cream-paint") for (i = [0 : BAYS]) translate([LONG[0] + 0.5 + i * BAY, MIDDLE, 0]) rotate([90, 0, 90]) linear_extrude(0.1)
  for (s = [0, 1]) mirror([s, 0]) polygon([[0, RIDGE - 0.05], [HALF + 0.2, EAVES - 0.05], [HALF + 0.2, EAVES + 0.12], [0, RIDGE + 0.12]]);
material("lead") translate([LONG[0], MIDDLE - 0.2, RIDGE]) cube([LONG[1] - LONG[0], 0.4, 0.2]);
// Gravel in front of the doors, with an edging of stone. The shape is judged from a photograph
material("buff-gravel") box([LONG[0] - 25, WIDE[0] + 0.5, -0.4], [LONG[0] - 0.8, WIDE[1] - 0.5, 0.3]);
material("weathered-stone") for (y = [WIDE[0] + 0.35, WIDE[1] - 0.5]) box([LONG[0] - 25, y, -0.4], [LONG[0] - 0.8, y + 0.15, 0.36]);

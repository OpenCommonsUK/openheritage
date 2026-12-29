// Slaughterhouse: two rooms, one over the other, with a chimney on one gable.
// Lengths are in metres. x runs along the ridge. Plan and heights are from the laser survey, and the openings from photographs.

use <openheritage-1.scad>

FROM = [-2.8, -3.9];
TO = [2.8, 2.5];
EAVES = 5.4;
RIDGE = 7.95;
MID = (FROM[1] + TO[1]) / 2;

module lattice(width, height) {
  // A wooden window of two lights with pointed heads
  opening("flat", width, height, depth = 0.08, fill = "lattice-window", ring = "white-paint", ring_width = 0.08);
}
module lights(width, height) material("white-paint") {
  slab(0.08, 0) translate([-0.03, 0]) square([0.06, height]);
  slab(0.08, 0) translate([-width / 2, height * 0.7]) square([width, 0.05]);
  for (side = [-1, 1]) slab(0.08, 0) polygon([[side * width / 2, height], [side * width / 2, height * 0.8], [side * width * 0.4, height * 0.87], [side * 0.03, height]]);
}
module grille(width, height) material("black-iron") for (x = [-width / 2 : 0.14 : width / 2]) translate([x, 0.05, 0]) cylinder(r = 0.012, h = height, $fn = 5);

// The old whitewash is faded nearly all over the brick, so the walls are one material
openings() {
  house(FROM, TO, EAVES, RIDGE, walls = "whitewashed-brick", roof = "stone-slate", along = "x", overhang = 0.14);
  stand(FROM, [TO[0], FROM[1]]) translate([2.75, 0, 0]) {
    translate([0, 0, 0.62]) opening("flat", 1.05, 1.5, depth = 0.12, fill = "shadow", sides = "whitewashed-brick");
    translate([0, 0, 3.2]) lattice(1.05, 1.75);
  }
  stand([FROM[0], TO[1]], FROM) translate([2.7, 0, 0.05]) opening("flat", 0.95, 2, depth = 0.25, fill = "shadow", sides = "whitewashed-brick");
}
stand(FROM, [TO[0], FROM[1]]) translate([2.75, 0, 0]) { translate([0, 0, 3.2]) lights(1.05, 1.75); translate([0, 0, 0.62]) grille(1, 1.5); }
stand([FROM[0], TO[1]], FROM) translate([2.7, 0, 0.05]) grille(0.9, 2);
// Stone copings on both gables, with a block at each foot
material("darkened-stone") for (x = [FROM[0] - 0.08, TO[0] - 0.27]) translate([x, 0, 0]) {
  rotate([90, 0, 90]) linear_extrude(0.35)
    polygon([[FROM[1] - 0.2, EAVES - 0.05], [MID, RIDGE + 0.02], [TO[1] + 0.2, EAVES - 0.05], [TO[1] + 0.2, EAVES + 0.15], [MID, RIDGE + 0.24], [FROM[1] - 0.2, EAVES + 0.15]]);
  for (y = [FROM[1] - 0.24, TO[1] - 0.06]) box([0, y, EAVES - 0.25], [0.35, y + 0.3, EAVES + 0.02]);
}
material("whitewashed-brick") {
  box([TO[0] - 0.1, MID - 0.55, -0.5], [TO[0] + 0.2, MID + 0.45, RIDGE]);
  box([TO[0] - 0.75, MID - 0.55, 6.8], [TO[0] + 0.2, MID + 0.45, 9.4]);
}
material("darkened-stone") box([TO[0] - 0.82, MID - 0.62, 9.32], [TO[0] + 0.27, MID + 0.52, 9.5]);

// The iron bracket over the door
stand([FROM[0], TO[1]], FROM) translate([2.7, 0, 3.3]) material("black-iron") { box([-0.04, -0.45, 0], [0.04, 0.02, 0.07]); box([-0.03, -0.45, -0.22], [0.03, -0.39, 0.05]); }

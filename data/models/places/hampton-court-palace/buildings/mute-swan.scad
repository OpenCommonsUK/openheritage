use <openheritage-1.scad>

// The Mute Swan, the white pub beside the Mitre.
//
// Metres. x runs north-east along the front, from the corner of the Mitre, and y runs back. The plan and the roof are measured from
// the laser survey of 2017. The front is drawn from a photograph that leaves out its right-hand end, which is taken to match the
// left.

WHITE = "white-paint";
IRON = "black-iron";
WIDE = 10.6;
DEEP = 12.5;
TOP = 7.9;

material(WHITE) {
  box([0, 0, -0.5], [WIDE, 0.4, TOP]);
  box([0, 0, -0.5], [WIDE, DEEP, 5.8]);
}
material("lead") box([-0.05, -0.06, TOP], [WIDE + 0.05, 0.45, TOP + 0.1]);
house([0, 0.3], [WIDE, DEEP], 5.9, 7.9, WHITE, "slate", along = "y", overhang = 0, base = 5);
stand([0, 0], [WIDE, 0]) {
  for (x = [2.95, 7.4]) sash(x, 5.55, 1, 1.15);
  for (x = [0.65, WIDE - 0.65]) sash(x, 2.8, 0.5, 1.5);
  for (x = [2.95, 5.2, 7.4]) sash(x, 2.6, 1.05, 2.1, sill = false);
  // The swan
  material(IRON) translate([5.2, 0, 5.75]) slab(0.02, 0.04) {
    translate([0.08, 0.2]) scale([1, 0.5]) circle(0.42, $fn = 20);
    polygon([[-0.32, 0.12], [-0.5, 0.45], [-0.36, 0.66], [-0.42, 0.8], [-0.58, 0.68], [-0.46, 0.9], [-0.28, 0.82], [-0.24, 0.62], [-0.34, 0.42], [-0.1, 0.25]]);
    polygon([[0, 0.3], [0.55, 0.45], [0.42, 0.1]]);
  }
}
// The shop front and the balcony over it
material("slate") {
  box([1.35, -1.05, 1.95], [WIDE - 1.35, 0, 2.45]);
  for (x = [1.45, 4.45, 5.95, WIDE - 1.45]) box([x - 0.1, -1, -0.3], [x + 0.1, -0.8, 1.95]);
}
material("sash-window") for (x = [[1.5, 4.4], [6, WIDE - 1.5]]) box([x[0], -0.92, 0.55], [x[1], -0.86, 1.95]);
material(WHITE) {
  for (x = [[1.5, 4.4], [6, WIDE - 1.5]]) {
    box([x[0], -0.98, -0.3], [x[1], -0.1, 0.55]);
    for (i = [0 : 3]) let (at = x[0] + (x[1] - x[0]) * i / 3) box([at - 0.05, -0.97, 0.5], [at + 0.05, -0.85, 1.95]);
    box([x[0], -0.97, 1.4], [x[1], -0.85, 1.48]);
  }
}
material("shadow") box([4.55, -0.4, -0.3], [5.85, -0.3, 1.95]);
material(IRON) {
  for (z = [2.55, 3.4]) box([1.4, -1, z], [WIDE - 1.4, -0.95, z + 0.05]);
  for (x = [1.4 : 0.26 : WIDE - 1.35]) box([x - 0.012, -0.99, 2.45], [x + 0.012, -0.965, 3.4]);
  for (x = [1.4, WIDE - 1.4], z = [2.55, 3.4]) box([x - 0.02, -1, z], [x + 0.02, 0, z + 0.05]);
}
// Window boxes on the balcony
material("hedge") for (x = [2.95, 5.2, 7.4]) box([x - 0.7, -0.93, 2.46], [x + 0.7, -0.65, 2.85]);

// A sash window with a sill, `at` its foot. `lintel` is the material of a flat arch over it.
module sash(x, at, wide, high, lintel = undef, sill = true) translate([x, 0, at]) {
  material("sash-window") slab(0.02, 0.03) translate([-wide / 2, 0]) square([wide, high]);
  material("white-paint") {
    slab(0.02, 0.06) difference() {
      translate([-wide / 2, 0]) square([wide, high]);
      translate([-wide / 2 + 0.07, 0.07]) square([wide - 0.14, high - 0.14]);
    }
    if (sill) box([-wide / 2 - 0.1, -0.14, -0.12], [wide / 2 + 0.1, 0.02, 0]);
  }
  if (lintel != undef) material(lintel) slab(0.02, 0.025)
    polygon([[-wide / 2, high], [wide / 2, high], [wide / 2 + 0.14, high + 0.28], [-wide / 2 - 0.14, high + 0.28]]);
}

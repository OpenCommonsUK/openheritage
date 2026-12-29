use <openheritage-1.scad>

// A stone alcove in a garden wall, with one of the village's iron taps in it. Its place, width and height are from the
// laser survey, and its arch and stones from a photograph. It faces the road, which is minus y.
HALF = 1.02;
DEEP = 1.5;
TOP = 2.7;
ARCH = [1.25, 2.3];      // width and height

difference() {
  material("dark-rubble") translate([0, 0, -0.5]) slab(DEEP) polygon([[-HALF, 0], [HALF, 0], [HALF, TOP + 0.45], [0, TOP + 0.52], [-HALF, TOP + 0.45]]);
  material("dark-rubble") translate([0, -0.1, -0.6]) slab(DEEP - 0.3) arch("round", ARCH[0], ARCH[1] + 0.6);
}
// Dressed stones up the two sides and round the arch
material("darkened-stone") {
  for (side = [-1, 1]) box([side * 0.83 - 0.2, -0.08, -0.5], [side * 0.83 + 0.2, 0.2, 1.8]);
  for (side = [-1, 1]) box([side * 0.83 - 0.24, -0.13, 1.78], [side * 0.83 + 0.24, 0.2, 1.9]);
  slab(0.2, 0.08) difference() { arch("round", ARCH[0] + 0.42, ARCH[1] + 0.21); arch("round", ARCH[0], ARCH[1]); translate([-2, -0.1]) square([4, 1.78]); }
}
material("darkened-stone") box([-HALF - 0.08, -0.12, TOP - 0.02], [HALF + 0.08, 0.35, TOP + 0.12]);
// It is dark at the back
material("shadow") translate([0, 1, 0]) slab(0.1) arch("round", ARCH[0] - 0.02, ARCH[1] - 0.01);
material("paving") box([-ARCH[0] / 2, 0, -0.5], [ARCH[0] / 2, DEEP - 0.3, 0.06]);
material("black-iron") translate([0, 0.7, 0.05]) {
  turned([[0.18, 0], [0.18, 0.1], [0.13, 0.14], [0.12, 0.95], [0.17, 1], [0.17, 1.06], [0.13, 1.1], [0.1, 1.25], [0.03, 1.33], [0, 1.4]], sides = 14);
  bar([0, 0, 0.8], [0, -0.28, 0.8], 0.07);
}
// The garden wall on each side, with rounded stones along the top. Trees hide its south end from the survey.
for (run = [[-9, -HALF], [HALF, 6.5]]) material("dark-rubble") {
  box([run[0], 0.2, -0.5], [run[1], 0.6, 1.75]);
  for (x = [run[0] + 0.2 : 0.38 : run[1] - 0.15]) let (r = rands(0, 1, 2, x * 9 + 40)) translate([x, 0.4, 1.73]) scale([0.23, 0.25, 0.08 + 0.05 * r[0]]) sphere(r = 1, $fn = 8);
}
// The grass verge
material("grass") hull() { box([-9, -1.9, -0.6], [6.5, -1.8, 0.1]); box([-9, 0.1, -0.6], [6.5, 0.2, 0.34]); }
// Ivy over the top, and a bush behind
material("hedge") {
  for (i = [0 : 30]) let (r = rands(0, 1, 4, i + 7)) translate([1.5 * r[0] - 1.1, 0.05 + 0.9 * r[1], TOP + 0.02 - 0.2 * r[2] * r[2]]) scale([0.3, 0.25, 0.16]) sphere(r = 1, $fn = 6);
  for (i = [0 : 40]) let (r = rands(0, 1, 4, i + 77)) translate([1.2 + 1.7 * r[0], 1 + 1 * r[1], 0.9 + 1.6 * r[2]]) scale([0.4, 0.35, 0.3]) sphere(r = 1, $fn = 6);
}

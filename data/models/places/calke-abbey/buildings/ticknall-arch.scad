use <openheritage-1.scad>

// The bridge that carried the tramway over the road. The width, and the heights of the track and the walls beside it, are
// from the laser survey. The arch is drawn from photographs. The tramway runs along y, and the road goes through along x.
FACE = 2.45;               // from the middle to each side
DECK = [5.95, 5.25];       // height of the track at its south and north ends
ENDS = [-7.5, 9];
// The top of the walls beside the track, which rises to a hump over the arch: along, height
PARAPET = [[-7.5, 5.95], [-5.5, 6.3], [-3.8, 6.55], [-2.2, 6.75], [-0.6, 6.95], [1, 6.5], [3, 6.15], [5, 5.85], [9, 5.45]];
THICK = 0.4;
ARCH_MIDDLE = -0.35;
SPAN = 7.6;
RISE = 4.95;               // to the crown
SPRING = 1.6;              // where the curve starts

module opening_shape(more = 0) translate([ARCH_MIDDLE, 0]) union() {
  translate([0, SPRING]) intersection() {
    scale([(SPAN / 2 + more) , (RISE - SPRING + more)]) circle(1, $fn = 48);
    translate([-20, 0]) square([40, 20]);
  }
  translate([-SPAN / 2 - more, -1]) square([SPAN + 2 * more, SPRING + 1]);
}
module side_view(from, to) translate([from, 0, 0]) rotate([90, 0, 90]) linear_extrude(to - from) children();
module body() polygon([[ENDS[0], -0.8], [ENDS[1], -0.8], [ENDS[1], DECK[1]], [ENDS[0], DECK[0]]]);
module sides(up = 0) polygon(concat([[ENDS[0], -0.8], [ENDS[1], -0.8]], [for (i = [len(PARAPET) - 1 : -1 : 0]) PARAPET[i] + [0, up]]));

difference() {
  union() {
    material("warm-rubble") side_view(-FACE, FACE) body();
    for (x = [-FACE, FACE - THICK]) material("warm-rubble") side_view(x, x + THICK) sides();
  }
  material("brick") side_view(-9, 9) opening_shape();
}
// Three rings of brick round the arch
material("brick") for (x = [-FACE - 0.04, FACE - 0.1]) side_view(x, x + 0.14) difference() {
  opening_shape(0.3);
  opening_shape();
  translate([-20, -2]) square([40, 1.4]);
}
material("warm-rubble") {
  for (x = [-FACE - 0.08, FACE - THICK - 0.05]) side_view(x, x + THICK + 0.13) difference() {
    sides(0.14);
    sides(-0.01);
  }
}
// Ivy that spills over the walls, thickest at the ends
material("hedge") for (x = [-FACE, FACE], end = [0, 1], i = [0 : 54]) let (r = rands(0, 1, 4, i + 60 * end + x * 10 + 40), y = end == 0 ? -7.4 + 3 * r[0] * r[0] : 9 - 4 * r[0] * r[0])
  translate([x + 0.08 * r[3], y, 6 - end * 0.35 - (2.6 - 2 * r[0]) * r[1]]) scale([0.18, 0.42, 0.32]) sphere(r = 1, $fn = 6);
// The bank that the tramway came along, which the trees hide from the survey
material("rough-turf") hull() {
  box([-1.8, -14.5, 5], [1.8, -7.3, 5.75]);
  box([-7.5, -14.5, -0.5], [7.5, -14.3, 1.8]);
  box([-6.5, -7.5, -0.8], [6.5, -7.3, 0.3]);
}
// The bushes that cover it
material("hedge") for (side = [-1, 1], i = [0 : 47]) let (r = rands(0, 1, 4, i + 50 * side + 300), up = r[0])
  translate([side * (2.2 + 4.3 * (1 - up)), -7.4 - 6.4 * r[1], 0.6 + 4.7 * up]) rotate(90 * r[2]) scale([1, 0.8, 0.75 + 0.4 * r[3]]) sphere(r = 1, $fn = 7);
// Iron plates and ties at both sides of the arch
material("black-iron") for (x = [-FACE - 0.1, FACE + 0.02], side = [-1, 1]) box([x, ARCH_MIDDLE + side * 4.25 - 0.05, 2.2], [x + 0.08, ARCH_MIDDLE + side * 4.25 + 0.05, 3.7]);
// The sign over the arch on each side, a red triangle on a white frame
for (side = [-1, 1]) translate([side * (FACE + 0.12), ARCH_MIDDLE, RISE]) rotate(side * 90) {
  material("white-paint") { box([-1.1, -0.03, 0.42], [1.1, 0.03, 0.5]); for (x = [-1.1, 1.04]) box([x, -0.03, 0.05], [x + 0.06, 0.03, 0.7]); }
  material("red-paint") translate([0, 0, 0.3]) slab(0.02, 0.05) polygon([[-0.45, 0], [0.45, 0], [0, 0.78]]);
  material("white-paint") translate([0, 0, 0.3]) slab(0.02, 0.07) polygon([[-0.3, 0.09], [0.3, 0.09], [0, 0.6]]);
}

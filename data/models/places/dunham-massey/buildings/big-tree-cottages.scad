// Big Tree Cottages, Dunham Town: a low brick row under slate, with three tall chimneys and dark red gutters.
// Lengths are in metres. The front faces minus y, towards the road. Plan and heights are from the laser survey, and the rest
// is from a photograph.

use <openheritage-1.scad>

FROM = [-7, -4.7];
TO = [6, 4.2];
EAVES = 4.75;
RIDGE = 7.05;

module front() stand(FROM, [TO[0], FROM[1]]) children();
module casement(w, h = 1.15, kind = "flat") opening(kind, w, h, depth = 0.08, fill = "sash-window", ring = "white-paint", ring_width = 0.07, proud = 0.02, sill = "white-paint", rise = kind == "flat" ? undef : 0.16);

openings() {
  house(FROM, TO, EAVES, RIDGE, walls = "brown-brick", roof = "slate", overhang = 0.12);
  front() {
    for (x = [1.9, 6.1, 10.8]) translate([x, 0, 3.05]) casement(x > 10 ? 1.7 : 1.45);
    for (x = [1.6, 5.9]) translate([x, 0, 0.75]) casement(1.35, 1.25, "segmental");
    translate([10.8, 0, 0.6]) casement(1.9, 1.5, "segmental");
    translate([3.2, 0, 0]) opening("segmental", 0.95, 2.05, depth = 0.1, fill = "white-paint", sides = "white-paint", rise = 0.12);
    translate([8.9, 0, 0]) opening("flat", 0.95, 2.1, depth = 0.1, fill = "maroon-paint", ring = "white-paint", ring_width = 0.1, proud = 0.03);
  }
  stand(TO, [FROM[0], TO[1]]) for (x = [2, 6.4, 10.8]) { translate([x, 0, 3]) casement(1.3); translate([x, 0, 0.8]) casement(1.2, 1.2, "segmental"); }
}
front() {
  // The plaque with the estate's date and initials
  translate([8.45, 0, 3.75]) {
    material("maroon-paint") slab(0.05, 0.04) polygon([[0, -0.62], [0.56, 0], [0, 0.62], [-0.56, 0]]);
    material("white-paint") slab(0.05, 0.05) difference() { polygon([[0, -0.53], [0.48, 0], [0, 0.53], [-0.48, 0]]); polygon([[0, -0.42], [0.38, 0], [0, 0.42], [-0.38, 0]]); }
material("white-paint") slab(0.05, 0.05) { for (a = [0 : 90 : 270]) translate([0.12 * cos(a), 0.12 * sin(a)]) difference() { circle(0.1, $fn = 14); circle(0.06, $fn = 14); } for (y = [0.24, -0.27]) for (x = [-0.09, -0.03, 0.03, 0.09]) translate([x, y]) square([0.03, 0.07], center = true); }
  }
  material("maroon-paint") {
    translate([-0.1, 0, EAVES - 0.2]) slab(0.05, 0.16) square([13.2, 0.18]);
    for (x = [0.08, 12.0]) box([x, -0.1, 0], [x + 0.09, 0, EAVES - 0.1]);
  }
}
material("clay-tile") translate([0, (FROM[1] + TO[1]) / 2, RIDGE - 0.02]) box([FROM[0], -0.09, 0], [TO[0], 0.09, 0.09]);
for (x = [-6.5, -2.5]) translate([x, -0.7, RIDGE - 0.6]) chimney([0.75, 0.95], 1.85, "brown-brick", pots = 2);
// The chimney at the east end stands against the gable
translate([TO[0] + 0.1, -0.9, -0.4]) material("brown-brick") box([-0.4, -0.75, 0], [0.4, 0.75, 6.6]);
translate([TO[0] + 0.1, -0.9, 6]) chimney([0.8, 0.95], 2.7, "brown-brick", pots = 1);
// Climbing leaves: a round tuft at each of these points, which grow into one another
module leaves(points, size, seed) { r = rands(0.75, 1.3, len(points), seed); material("climbing-leaves") for (i = [0 : len(points) - 1]) translate(points[i]) rotate([90 * r[i], 0, 200 * r[i]]) scale([1, 0.85, 0.7]) sphere(size * r[i], $fn = 7); }
// The front garden: a hedge behind a low brick wall, a wooden gate, and a bush by the door
h = rands(0, 1, 2400, 22);
material("hedge") { box([-7.6, -9.2, -0.3], [0.6, -8.1, 1.25]); box([5.6, -9.6, -0.6], [8.4, -6.2, 2.5]); }
leaves(concat(
  [for (i = [0 : 299]) i % 2 == 0 ? [-7.6 + 8.2 * h[i], -9.2 + 1.1 * h[i + 300], 1.28] : [-7.6 + 8.2 * h[i], -9.22, 1.25 * h[i + 300]]],
  [for (i = [0 : 199]) i % 3 == 0 ? [5.6 + 2.8 * h[i + 600], -9.6 + 3.4 * h[i + 900], 2.55] : i % 3 == 1 ? [5.6 + 2.8 * h[i + 600], -9.62, -0.4 + 2.9 * h[i + 900]] : [5.58, -9.6 + 3.4 * h[i + 600], -0.4 + 2.9 * h[i + 900]]],
  [for (i = [0 : 109]) let (a = 360 * h[i + 1200], z = h[i + 1400]) [2.2 + 1.2 * sqrt(1 - z * z) * cos(a), -8.2 + 0.8 * sqrt(1 - z * z) * sin(a), 1.5 * z]],
  [for (i = [0 : 59]) [4.4 + 1.4 * h[i + 1600], FROM[1] - 0.1, 2.6 + 2 * pow(h[i + 1800], 0.6)]]), 0.26, 23);
material("garden-brick") { box([-7.8, -10.1, -0.8], [1.8, -9.85, 0.75]); box([4.3, -10.1, -0.8], [8.6, -9.85, 0.8]); }
material("darkened-stone") { box([-7.8, -10.14, 0.74], [1.8, -9.81, 0.82]); box([4.3, -10.14, 0.79], [8.6, -9.81, 0.87]); }
material("silvered-timber") { for (x = [2.75 : 0.22 : 4.0]) box([x, -10.02, -0.2], [x + 0.13, -9.97, 0.85 + 0.1 * abs(x - 3.4)]); for (z = [0, 0.55]) box([2.7, -9.97, z], [4.15, -9.93, z + 0.09]); for (x = [2.6, 4.2]) box([x - 0.06, -10.05, -0.6], [x + 0.06, -9.93, 1.05]); }

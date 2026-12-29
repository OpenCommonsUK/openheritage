// Barn Cottages: a long brick barn that became two cottages. The middle of its front stands forward, under a lower eave.
// Lengths are in metres. x runs along the ridge, and minus y is the front. Heights are from the laser survey, windows from a photograph.

use <openheritage-1.scad>

FROM = [-14.3, -1.6];
TO = [14.3, 7];
EAVES = 5.3;
RIDGE = 8.5;
MID = (FROM[1] + TO[1]) / 2;
FORWARD = [-3, 2.5, -2.15];   // from, to, and its front
LONG = 28.6;

module sash(z, width = 1.05, height = 1.65) translate([0, 0, z]) opening("flat", width, height, depth = 0.1, fill = "sash-window", ring = "white-paint", ring_width = 0.05, sill = "ashlar");
module door(fill = "navy-door") translate([0, 0, 0.05]) opening("flat", 1, 2.1, depth = 0.15, fill = fill, sides = "brown-brick");

openings() {
  union() {
    house(FROM, TO, EAVES, RIDGE, walls = "brown-brick", roof = "stone-slate", overhang = 0.15, base = -0.3);
    material("brown-brick") box([FORWARD[0], FORWARD[2], -0.3], [FORWARD[1], FROM[1] + 0.5, 4.85]);
    // The roof carries on down over the part that stands forward
    material("stone-slate") translate([FORWARD[0] - 0.1, 0, 0]) rotate([90, 0, 90]) linear_extrude(FORWARD[1] - FORWARD[0] + 0.2)
      polygon([[FORWARD[2] - 0.15, 4.8], [FORWARD[2] - 0.15, 4.92], [FROM[1] + 0.5, 5.85], [FROM[1] + 0.5, 5.4]]);
  }
  stand(FROM, [TO[0], FROM[1]]) {
    translate([1.3, 0, 0]) door("shadow");
    translate([3.8, 0, 0]) sash(1.35, 0.95, 1.7);
    translate([7.8, 0, 0]) { sash(3.35); sash(0.55, 1.45, 1.6); }
    translate([10.6, 0, 0]) { sash(3.35, 0.6); door(); }
    for (x = [19.5, 25.9]) translate([x, 0, 0]) { sash(3.35); sash(0.55); }
    translate([22.7, 0, 0]) { sash(3.35); door(); }
  }
  stand([FORWARD[0], FORWARD[2]], [FORWARD[1], FORWARD[2]]) translate([3.2, 0, 0]) { sash(3.05, 1.05, 1.5); sash(0.55, 1.05, 1.7); }
  stand(TO, [FROM[0], TO[1]]) for (i = [0 : 5]) translate([2.6 + 4.7 * i, 0, 0]) sash(3.35);
}
material("darkened-stone") for (x = [FROM[0] - 0.12, TO[0] - 0.2]) translate([x, 0, 0]) rotate([90, 0, 90]) linear_extrude(0.32)
  polygon([[FROM[1] - 0.2, EAVES - 0.1], [MID, RIDGE + 0.02], [TO[1] + 0.2, EAVES - 0.1], [TO[1] + 0.2, EAVES + 0.12], [MID, RIDGE + 0.24], [FROM[1] - 0.2, EAVES + 0.12]]);
for (x = [-7.3, 0.7, 4.9, 12]) translate([x, MID + 0.3, 7.9]) chimney([1.15, 0.75], 1.6, stone = "brown-brick", pots = 3);
material("black-iron") for (x = [-10.9, -3.1]) translate([x, FROM[1] - 0.07, 0]) cylinder(r = 0.05, h = EAVES, $fn = 8);
// The fence of split pales round the front garden
FENCE = -5.9;
material("silvered-timber") {
  for (x = [FROM[0] : 0.2 : TO[0]]) box([x, FENCE, -0.3], [x + 0.09, FENCE + 0.04, 0.95 + 0.06 * sin(x * 700)]);
  for (y = [FENCE : 0.2 : FROM[1]], x = [FROM[0], TO[0]]) box([x, y, -0.3], [x + 0.04, y + 0.09, 0.95 + 0.06 * sin(y * 700)]);
  for (z = [0.25, 0.7]) box([FROM[0], FENCE + 0.04, z], [TO[0], FENCE + 0.09, z + 0.08]);
  for (z = [0.25, 0.7], x = [FROM[0], TO[0]]) box([x, FENCE, z], [x + 0.05, FROM[1], z + 0.08]);
}
// Climbing leaves: a round tuft at each of these points, which grow into one another
module leaves(points, size, seed) { r = rands(0.75, 1.3, len(points), seed); material("climbing-leaves") for (i = [0 : len(points) - 1]) translate(points[i]) rotate([90 * r[i], 0, 200 * r[i]]) scale([1, 0.85, 0.7]) sphere(size * r[i], $fn = 7); }
// White gates between stone posts at the east end, and the climber over a door with the shrubs beside it
translate([TO[0] + 0.3, FENCE + 1.2, 0]) {
  for (x = [0, 2.7, 5.4, 8.1]) translate([x, 0, 0]) material("grey-sandstone") { box([-0.14, -0.14, -0.4], [0.14, 0.14, 1.55]); hull() { box([-0.14, -0.14, 1.54], [0.14, 0.14, 1.55]); box([-0.01, -0.01, 1.66], [0.01, 0.01, 1.67]); } }
  for (x = [0, 2.7, 5.4]) translate([x, 0, 0]) material("white-paint") {
    for (k = [0 : 11]) box([0.3 + 0.19 * k, -0.02, 0.15], [0.36 + 0.19 * k, 0.02, 1.4 + 0.05 * (k % 2)]);
    for (z = [0.3, 1.2]) box([0.18, -0.03, z], [2.52, 0.03, z + 0.09]);
  }
}
c = rands(0, 1, 600, 12);
leaves(concat(
  [for (i = [0 : 89]) [6 + 5.4 * c[i], FROM[1] - 0.15 - 0.3 * c[i + 100], 2.55 + 0.55 * c[i + 200] - 0.8 * pow(abs(c[i] - 0.55), 1.5)]],
  [for (i = [0 : 139]) let (k = i % 4) [[5.6, 8, 10.6, 13][k] + 1.1 * (c[i + 300] - 0.5), FROM[1] - 0.9 + 0.8 * (c[i + 150] - 0.5), 0.1 + (k == 1 ? 1.2 : 0.9) * c[i + 420]]]), 0.24, 14);

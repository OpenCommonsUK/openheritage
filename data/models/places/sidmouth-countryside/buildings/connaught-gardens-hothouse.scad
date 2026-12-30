use <openheritage-1.scad>

// The hothouse at Connaught Gardens, Sidmouth, with the wooden fence at the end of its path. Metres. x runs along the front
// (nearly east), y runs back from it (nearly north). Zero is the path at its west end. The place and the slope of the roof are from the
// laser survey of 2022, and everything finer from a photograph taken along the front.
LONG = 15; DEEP = 3.9; LOW = 1.9; HIGH = 2.75; SILL = 0.85;
BRICK = "old-red-brick";
WOOD = "red-brown-clay-tile";

material(BRICK) { box([0, 0, -0.4], [LONG, 0.24, SILL]); box([0, DEEP - 0.24, -0.4], [LONG, DEEP, HIGH - 0.02]); }
material(BRICK) for (x = [0, LONG - 0.24]) translate([x, 0, 0]) rotate([90, 0, 90]) linear_extrude(0.24) polygon([[0, -0.4], [DEEP, -0.4], [DEEP, HIGH - 0.02], [0, LOW - 0.02]]);
material("glass") box([0.2, 0.1, SILL], [LONG - 0.2, 0.13, LOW - 0.08]);
material("warm-rubble") box([0, 0.24, -0.1], [LONG, DEEP - 0.2, 0]);
material("timber") {
  box([-0.02, 0.02, SILL], [LONG + 0.02, 0.24, SILL + 0.08]);
  box([-0.02, 0.02, LOW - 0.12], [LONG + 0.02, 0.24, LOW]);
  for (i = [0 : 12]) let (x = i * (LONG - 0.08) / 12) box([x, 0.05, SILL], [x + 0.08, 0.2, LOW]);
  for (i = [0 : 11]) let (x = i * (LONG - 0.08) / 12) box([x, 0.06, SILL + 0.3 + (i % 3 == 0 ? 0.25 : 0)], [x + 1.24, 0.18, SILL + 0.35 + (i % 3 == 0 ? 0.25 : 0)]);
}
slope = atan((HIGH - LOW) / DEEP);
translate([0, -0.12, LOW - 0.03]) rotate([slope, 0, 0]) {
  long = DEEP / cos(slope) + 0.15;
  material("glass") box([-0.05, 0, 0], [LONG + 0.05, long, 0.02]);
  material("silvered-timber") { for (i = [0 : 25]) let (x = -0.05 + i * (LONG + 0.05) / 25) box([x, 0, 0.015], [x + 0.045, long, 0.05]); for (y = [0, long / 2, long - 0.08]) box([-0.05, y, 0.01], [LONG + 0.05, y + 0.07, 0.055]); }
}
material("black-iron") bar([-0.1, -0.18, LOW - 0.06], [LONG + 0.1, -0.18, LOW - 0.06], 0.1);   // the gutter
// Benches of plants inside
material("timber") box([0.4, DEEP - 1.2, 0.7], [LONG - 0.4, DEEP - 0.3, 0.76]);
for (i = [0 : 40]) let (r = rands(0, 1, 4, i)) translate([0.6 + 13.8 * r[0], DEEP - 1.1 + 0.7 * r[1], 0.76]) {
  material("clay-pot") cylinder(r1 = 0.07, r2 = 0.1, h = 0.16, $fn = 7);
  material("loose-leaves") translate([0, 0, 0.3]) scale([1, 1, 1.2]) sphere(r = 0.14 + 0.1 * r[2], $fn = 6);
  if (r[3] > 0.55) material("red-paint") translate([0, 0, 0.5]) sphere(r = 0.09, $fn = 5);
}
// The fence, with a gap where the path goes on to the cliff
module fence(from, to) stand(from, to) material("larch-boards") {
  for (x = [0 : 0.155 : norm(to - from) - 0.05]) box([x, 0, -0.1 ], [x + 0.14, 0.03, 1.6]);
  for (z = [0.3, 1.3]) box([0, 0.03, z], [norm(to - from), 0.09, z + 0.09]);
  for (x = [0 : 1.8 : norm(to - from)]) box([x, 0.03, -0.4], [x + 0.1, 0.13, 1.68]);
}
fence([20.6, 3.6], [20.6, -0.6]);
fence([20.6, -3], [20.6, -6.2]);
fence([14.95, 3.75], [20.6, 3.75]);

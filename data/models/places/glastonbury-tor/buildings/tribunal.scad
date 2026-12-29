// The Tribunal, on the High Street. Lengths are in metres. The front faces minus y, on to the street, and zero is at the foot of
// its middle, 20 m above the sea. The heights are from the laser survey, and the front from photographs.

use <openheritage-1.scad>

STONE = "pale-golden-stone";
TRIM = "weathered-stone";
GLASS = "lattice-window";
W = 3.65;
DEEP = 13.6;
TOP = 7.4;
BAY = [[-1.75, 0], [-1.35, -0.6], [1.05, -0.6], [1.45, 0]];

module light(width, height) opening("segmental", width, height, depth = 0.16, fill = GLASS, sides = TRIM, rise = 0.14);
module pair(width, height) for (s = [-1, 1]) translate([s * (width / 2 + 0.05), 0, 0]) light(width, height);
module bay_sides() for (i = [0 : 2]) stand(BAY[i], BAY[i + 1]) let ($long = norm(BAY[i + 1] - BAY[i]), $i = i) children();

openings() {
  material(STONE) {
    box([-W, 0, -0.5], [W, DEEP, 7]);
    box([-W, 0, 6.9], [W, 0.4, TOP - 0.1]);
    translate([0, 0, 4]) linear_extrude(TOP - 4.1) polygon(concat(BAY, [[1.45, 0.1], [-1.75, 0.1]]));
    hull() { translate([0, 0, 4]) linear_extrude(0.05) polygon(concat(BAY, [[1.45, 0.1], [-1.75, 0.1]])); box([-1.5, -0.05, 3.7], [1.2, 0.1, 3.75]); }
  }
  translate([-2.85, 0, 0.2]) opening("segmental", 1.15, 2.4, depth = 0.4, fill = "black-boards", sides = TRIM, ring = TRIM, ring_width = 0.16, proud = 0.06, rise = 0.4);
  for (x = [-1.35, 0, 1.35, 2.7]) translate([x, 0, 1.55]) pair(0.45, 1.6);
  for (x = [-2.75, 2.5]) translate([x, 0, 5]) pair(0.4, 1.2);
  bay_sides() if ($i == 1) for (n = [0 : 3]) translate([(n + 0.5) * $long / 4, 0, 5.1]) light(0.48, 1.25); else translate([$long / 2, 0, 5.1]) light(0.45, 1.25);
  for (x = [-1.7, 1.7], z = [1.2, 4.4]) translate([x, DEEP, z]) rotate(180) pair(0.45, 1.3);
}
material(TRIM) {
  for (z = [3.55, 6.5]) box([-W, -0.12, z], [W, 0.05, z + 0.14]);
  for (z = [4.95, 6.5]) bay_sides() box([-0.03, -0.1, z], [$long + 0.03, 0.05, z + 0.13]);
  box([-W, -0.14, TOP - 0.15], [W, 0.45, TOP]);
  bay_sides() box([-0.05, -0.14, TOP - 0.15], [$long + 0.05, 0.3, TOP]);
  // The two carved panels over the door: the royal arms and a Tudor rose.
  for (x = [-3.2, -2.45]) { translate([x, 0, 2.75]) slab(0.02, 0.05) difference() { translate([-0.33, 0]) square([0.66, 0.72]); translate([-0.27, 0.06]) square([0.54, 0.6]); } }
  translate([-3.2, -0.02, 2.85]) slab(0.02, 0.06) polygon([[-0.16, 0.5], [0.16, 0.5], [0.14, 0.15], [0, 0], [-0.14, 0.15]]);
  translate([-2.45, 0, 3.12]) rotate([90, 0, 0]) cylinder(r = 0.2, h = 0.07, $fn = 10);
  for (i = [0 : 2]) translate([-0.95 + i * 0.8, -0.6, 4.25]) slab(0.02, 0.04) difference() { square([0.68, 0.6]); translate([0.06, 0.06]) square([0.56, 0.48]); }
  box([-3.6, -0.6, -0.5], [-2.2, 0, 0.18]);
}
translate([0, 0.5, 0]) house([-W, 0], [W, DEEP - 0.5], 7.1, 9.6, STONE, "clay-tile", along = "y", hip = 2.4, overhang = 0.02, base = 6.8);
translate([3.1, 1.4, 6.9]) chimney([0.8, 0.8], 3.2, stone = "old-red-brick", pots = 2);
material("dark-blue-paint") box([-3.68, -1.2, 3.4], [-3.62, -0.5, 4.5]);

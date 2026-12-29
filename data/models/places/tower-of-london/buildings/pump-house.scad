use <openheritage-1.scad>
// x runs along the building to the north, from its south end, and y back from the Tower. Sizes are from the laser survey, and the look of
// it from two distant photographs.

module sash(wide = 1.1, high = 2, kind = "flat") {
  material("white-paint") { slab(0.02, 0.06) if (kind == "flat") translate([-wide / 2 - 0.1, -0.08]) square([wide + 0.2, high + 0.18]); else arch(kind, wide + 0.2, high + 0.1); box([-wide / 2 - 0.16, -0.14, -0.14], [wide / 2 + 0.16, 0, 0]); }
  material("sash-window") slab(0.02, 0.09) arch(kind, wide, high);
}

module gable(x, wide, high, base) translate([x, 0, 0]) { material("dark-brown-brick") rotate([90, 0, 0]) translate([0, 0, -3]) linear_extrude(3) polygon([[-wide / 2, 0], [wide / 2, 0], [wide / 2, base], [0, base + high], [-wide / 2, base]]);
  material("slate") translate([0, 3.6, 0]) rotate([90, 0, 0]) linear_extrude(4) polygon([[-wide / 2 - 0.3, base - 0.35], [0, base + high], [wide / 2 + 0.3, base - 0.35], [wide / 2 + 0.3, base - 0.1], [0, base + high + 0.28], [-wide / 2 - 0.3, base - 0.1]]); }
house([0, 0], [24.8, 7.4], 6.6, 10.4, "dark-brown-brick", "slate");
house([-5.7, 0], [0, 7.8], 8, 12, "dark-brown-brick", "slate", along = "y");
for (i = [0 : 5]) let (x = 2.1 + i * 4.12) {
  gable(x, 3.9, 3.3, 5.6);
  // white edges, coming down to a bracket on each side
  material("white-paint") { translate([x, -0.3, 0]) slab(0.3, 0.06) polygon([[-2.15, 5.25], [-1.85, 5.25], [0, 8.75], [1.85, 5.25], [2.15, 5.25], [0, 9.3]]); for (s = [-1, 1]) box([x + s * 2 - 0.1, -0.3, 4.2], [x + s * 2 + 0.1, 0, 5.3]); }
  translate([x, 0, 5.2]) { material("ashlar") slab(0.02, 0.05) arch("round", 1.4, 2.1); translate([0, 0, 0.15]) sash(0.8, 1.7, "round"); }
  translate([x, 0, 0]) { material("dark-red-brick") slab(0.02, 0.06) arch("pointed", 2.8, 3.8); material("shadow") slab(0.02, 0.1) arch("pointed", 2.1, 3.3); }
}
for (z = [0.9, 4.9], x = [-4.3, -2.7, -1.2]) translate([x, 0, z]) { material("ashlar") slab(0.02, 0.05) arch("round", 1.15, 2.2); sash(0.7, 1.9, "round"); }
translate([-5.7, 3.8, 0]) rotate(-90) for (z = [1, 5], x = [-1.8, 1.8]) translate([x, 0, z]) sash(1.2, 1.9, "round");
for (c = [[-0.2, 5.4], [12.4, 6.6]]) translate([c[0], c[1], 8]) chimney([1, 1.6], 5, "dark-brown-brick", pots = 3);
// The new shop front of glass on its west side, with a flat grey roof
material("glass") box([3.6, 7.3, 0], [24.8, 14, 5.8]);
material("lead") box([3.2, 7.2, 5.8], [25.2, 14.6, 6.4]);
// The small house by the pier, with timbered gables
translate([-10.2, 6.6, 0]) rotate(-114.4) { house([-4, -3.5], [4, 3.5], 3.6, 6.8, "dark-brown-brick", "brown-clay-tile"); material("white-paint") for (s = [0, 180]) rotate(s) translate([4, 0, 0]) rotate(90) slab(0.02, 0.03) polygon([[-3.5, 2.2], [3.5, 2.2], [3.5, 3.5], [0, 6.5], [-3.5, 3.5]]); material("dark-timber") for (s = [0, 180]) rotate(s) { translate([4, 0, 0]) rotate(90) { slab(0.02, 0.05) { polygon([[-3.5, 3.4], [-3.2, 3.4], [0, 6.1], [3.2, 3.4], [3.5, 3.4], [0, 6.4]]); translate([-3.5, 3.2]) square([7, 0.2]); translate([-3.5, 2.1]) square([7, 0.2]); for (x = [-2.6, -1.3, 0, 1.3, 2.6]) translate([x - 0.08, 2.2]) square([0.16, 3.6 - abs(x)]); } } } }

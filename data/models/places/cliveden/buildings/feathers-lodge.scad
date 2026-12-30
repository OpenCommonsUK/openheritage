use <openheritage-1.scad>

// The lodge at the main gates, of smooth stone under steep hipped roofs of grey-green slate. The road is towards plus x and
// the gates are to the south. The plan and the heights are from the laser survey. The side towards the road is from two
// photographs taken over the wall, which hides everything below the eaves, so the windows there are left out.
STONE = "stone";
EAVES = 2.9;
module dormer(x, y, wide, sill = 3.15) translate([x, y, sill]) {
  material(STONE) box([-2, -wide / 2, -0.4], [0, wide / 2, 1.25]);
  material("lead") box([-2.2, -wide / 2 - 0.14, 1.22], [0.14, wide / 2 + 0.14, 1.36]);
  material("glass") box([-0.05, -wide / 2 + 0.12, 0.12], [0.03, wide / 2 - 0.12, 1.1]);
  material(STONE) { for (i = [-1 : 1]) box([0, i * wide / 4 - 0.035, 0.1], [0.06, i * wide / 4 + 0.035, 1.12]); box([0, -wide / 2, 0.68], [0.05, wide / 2, 0.74]); }
}
module stack(size, high) { material(STONE) { box([-size[0] / 2, -size[1] / 2, -0.5], [size[0] / 2, size[1] / 2, high]); box([-size[0] / 2 - 0.12, -size[1] / 2 - 0.12, high - 0.42], [size[0] / 2 + 0.12, size[1] / 2 + 0.12, high - 0.3]); box([-size[0] / 2 - 0.16, -size[1] / 2 - 0.16, high], [size[0] / 2 + 0.16, size[1] / 2 + 0.16, high + 0.16]); } }
house([-1.6, -2.8], [5.2, 4.6], EAVES, 6, STONE, "green-slate", along = "y", hip = 3, overhang = 0.3, base = -1);
house([-1.8, 3.8], [5.8, 10.8], EAVES, 6.4, STONE, "green-slate", along = "y", hip = 3.4, overhang = 0.3, base = -1);
house([-2.1, 10], [2.7, 13.4], EAVES, 5.2, STONE, "green-slate", along = "y", overhang = 0.1, base = -1);
house([-5.8, -2.4], [-1.2, 3.9], EAVES - 0.3, 4.8, STONE, "green-slate", along = "y", hip = 2, overhang = 0.25, base = -1);
material(STONE) for (y = [[-2.86, 5.3, -1.7], [3.74, 5.9, -1.9]]) box([-1.7, y[0], EAVES - 0.25], [y[1], y[0] + 0.1, EAVES - 0.05]);
// The gable at the north end, with a parapet, scrolls at its feet and a round window.
stand([2.7, 13.4], [-2.1, 13.4]) translate([2.4, 0, 0]) {
  material(STONE) slab(0.35, 0.08) polygon([[-2.75, 2.6], [2.75, 2.6], [2.75, 3.3], [2.3, 3.4], [0.25, 5.55], [-0.25, 5.55], [-2.3, 3.4], [-2.75, 3.3]]);
  material(STONE) { translate([0, 0.1, 5.5]) box([-0.2, -0.2, 0], [0.2, 0.2, 0.3]); for (s = [-1, 1]) translate([s * 2.45, 0.1, 3.4]) sphere(r = 0.3, $fn = 10); }
  material("glass") translate([0, 0, 3.95]) rotate([90, 0, 0]) cylinder(r = 0.38, h = 0.11, $fn = 16);
}
dormer(4.6, 2.4, 1.9);
dormer(5.3, 6.6, 1.6);
stand([-1.6, -2.8], [5.2, -2.8]) for (x = [1.6, 4.6]) translate([x, 0, 0.6]) { material("glass") box([-0.6, -0.03, 0], [0.6, 0.05, 1.5]); material(STONE) for (i = [-1 : 1]) box([i * 0.6 - 0.05, -0.08, -0.05], [i * 0.6 + 0.05, 0, 1.55]); }
translate([5, 0.2, 0]) stack([1.1, 1.9], 6.6);
translate([-0.6, 7.4, 0]) stack([0.9, 1.6], 7.6);

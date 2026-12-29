use <openheritage-1.scad>

// The gabled lodgings at the south-west corner of Hampton Court Palace, beside the Lower Orangery.
//
// Metres. x runs east through the palace's gatehouses and y runs north. Zero is in the middle of the lodgings, on the level of Base Court.
// Plans, ridges and eaves are measured from the laser survey of 2017. The east side, its creeper and the chimneys are placed from a
// photograph. No photograph shows the other sides, so their windows are guesses.
// Distances along x and y are first given from the palace's own zero, near Anne Boleyn's Gateway

BRICK = "tudor-brick";
TILE = "brown-clay-tile";
STONE = "weathered-stone";

translate([71, 50, 0]) {
  // The long range, and the wings that run east from it
  range([-75.2, -57.8], [-67.9, -37.2], 5.2, 8.6, "y");
  range([-72, -56.6], [-62.8, -49.8], 5.8, 8.8, "x");
  range([-72, -49.8], [-66.3, -46.8], 5.8, 7.6, "x");
  material(BRICK) box([-70, -45.8, -0.6], [-62.9, -41, 4]);
  material(TILE) hull() {
    box([-70, -45.8, 4], [-62.9, -41, 4.1]);
    box([-71.4, -43.5, 8.4], [-69, -43.3, 8.5]);
  }
  // West and south of it
  range([-83.9, -49.9], [-80.4, -43.6], 7.3, 8.8, "y");
  range([-83.9, -49.9], [-73.5, -45], 6.4, 8.7, "x");
  translate([-78.2, -58.2]) rotate(45) range([-13, -2.6], [1, 2.6], 5.8, 8.2, "x");
  translate([-72.8, -58]) rotate(45) range([-3.9, -2.4], [1.5, 2.4], 5.2, 7.4, "x");

  // The low rooms behind the garden wall, and the wall with its stepped top
  material(BRICK) {
    box([-68, -41, -0.6], [-63.2, -38.2, 3.6]);
    box([-63.2, -50, -0.8], [-62.7, -38, 4.3]);
    for (i = [0 : 4]) box([-63.2, -49.6 + i * 2.5, 4.2], [-62.7, -48.1 + i * 2.5, 4.9]);
  }
  material("lead") box([-68, -41, 3.6], [-63.2, -38.2, 3.7]);
  material(STONE) for (i = [0 : 4]) box([-63.25, -49.65 + i * 2.5, 4.88], [-62.65, -48.05 + i * 2.5, 5]);

  // Stone copings on the gable that faces the orangery, its blocked opening, and the windows
  stand([-62.8, -56.6], [-62.8, -49.8]) {
    material(STONE) for (s = [-1, 1]) slab(0, 0.12) translate([3.4, 8.92]) rotate(s > 0 ? -41.5 : 221.5) translate([0, s > 0 ? -0.1 : -0.1]) square([4.6, 0.2]);
    material("old-brick") slab(0, 0.03) translate([2.95, 6.1]) square([0.85, 1.5]);
    material(STONE) slab(0, 0.08) translate([2.85, 5.95]) square([1.05, 0.14]);
    for (w = [[2.6, 2.9], [2.6, 0.2], [-0.05, 2.7]]) if (w[0] > 0) sash(w, 1.3, 1.9);
  }
  // A dormer in the long roof
  material(BRICK) box([-70.2, -47.1, 5.8], [-67.9, -45.4, 7.4]);
  material("cream-paint") box([-70.2, -47.2, 7.35], [-67.7, -45.3, 7.5]);
  stand([-67.9, -47.1], [-67.9, -45.4]) sash([0.2, 6.1], 1.3, 1.15);
  // Guesses: sashes on the sides that no photograph shows
  stand([-75.2, -37.2], [-75.2, -44.6]) for (i = [0 : 2], z = [0.9, 3.4]) sash([0.8 + i * 2.3, z], 1.1, 1.5);
  stand([-83.9, -49.9], [-73.5, -49.9]) for (i = [0 : 3], z = [0.9, 3.7]) sash([0.8 + i * 2.5, z], 1.1, 1.6);

  // Creeper covers the wall and the foot of the gable
  material("hedge") for (r = [0 : 2]) for (i = [0 : 9]) let (y = -56 + i * 1.93 + 0.5 * sin(r * 160), w = 1.25 + 0.2 * sin(i * 97 + r * 60))
    if (!(r == 2 && i < 3 && i > 0) || i == 1) translate([-62.65, y, 0.5 + r * 1.55 + 0.25 * sin(i * 71 + r * 40)]) rotate([i * 41, 0, 0]) scale([0.42, w, 1.15]) sphere(1, $fn = 9);

  // Chimneys: moulded brick shafts on square stacks
  stack(-71.2, -49.3, 7.6, 11.6, 1);
  stack(-71, -47.5, 7.6, 11.1, 2);
  stack(-70.6, -45.2, 7.4, 11, 1);
  stack(-71.3, -39.4, 7.8, 12.4, 3);
  stack(-65, -38.7, 0, 11.8, 2);
  stack(-65.2, -56, 6, 12.4, 1);
}
module range(from, to, eaves, ridge, along) house(from, to, eaves, ridge, BRICK, TILE, along = along, overhang = 0.05, base = -0.8);
module sash(at, w, h) {
  material("cream-paint") slab(0, 0.05) translate([at[0] - 0.1, at[1] - 0.1]) square([w + 0.2, h + 0.2]);
  material("sash-window") slab(0, 0.08) translate(at) square([w, h]);
}
// `n` shafts in a row along y, from the roof at `foot` up to `top`
module stack(x, y, foot, top, n) material("old-brick") translate([x, y, 0]) {
  neck = max(foot + 1.3, top - 3.6);
  box([-0.5, -0.45 * n - 0.1, foot - 0.6], [0.5, 0.45 * n + 0.1, neck]);
  for (i = [0 : n - 1]) translate([0, (i - (n - 1) / 2) * 0.88, neck]) rotate(22.5) {
    cylinder(r = 0.38, h = top - neck, $fn = 8);
    translate([0, 0, top - neck - 0.75]) cylinder(r1 = 0.38, r2 = 0.55, h = 0.4, $fn = 8);
    translate([0, 0, top - neck - 0.35]) cylinder(r = 0.55, h = 0.35, $fn = 8);
  }
}

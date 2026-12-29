use <openheritage-1.scad>

// A small flint church on a hill, with a bell turret at its west end, which is minus x. Zero is the ground at that end, and
// it rises two metres to the south and east. Sizes are from the laser survey. The south side, which is minus y, is from a
// photograph. The north side is drawn from the survey alone and has no windows.
FLINT = "grey-flint";
TILE = "dark-clay-tile";
NEW = "weathered-clay-tile";       // the chancel was tiled again more lately
SOUTH = 1.9;             // the ground along the south wall

openings() {
  union() {
    house([-10, -4], [1, 3.6], 5.5, 9, FLINT, TILE, overhang = 0.25);
    house([0.8, -3.2], [7.6, 3], 4.7, 8.1, "chalk-and-flint", NEW, overhang = 0.25);
    house([-7.2, -7.2], [-3.7, -3.7], 3.8, 6.1, FLINT, TILE, along = "y", overhang = 0.25);
  }
  // The nave's window of two lights.
  for (s = [-1, 1]) translate([-1.4 + s * 0.29, -4, SOUTH + 1.05]) opening("pointed", 0.46, 1.55, fill = "leaded-window", sides = "golden-stone", ring = "golden-stone", ring_width = 0.13);
  // Two narrow lights in the chancel.
  for (x = [2.1, 5.7]) translate([x, -3.2, SOUTH + 0.95]) opening("pointed", 0.34, 1.1, fill = "leaded-window", sides = "ashlar", ring = "ashlar", ring_width = 0.16);
  // The window at the end of the wing, of three lights, and the narrow one in its side.
  for (i = [-1 : 1]) translate([-5.45 + i * 0.4, -7.2, SOUTH + 0.75]) opening("pointed", 0.33, 1.2, fill = "leaded-window", sides = "ashlar", ring = "ashlar", ring_width = 0.1);
  stand([-3.7, -7.2], [-3.7, -4]) translate([1.5, 0, SOUTH + 0.45]) opening("pointed", 0.34, 1, fill = "leaded-window", sides = "golden-stone", ring = "golden-stone", ring_width = 0.14);
  // The east window is a guess.
  stand([7.6, -3.2], [7.6, 2.6]) for (i = [-1 : 1]) translate([2.9 + i * 0.5, 0, 3.4]) opening("pointed", 0.42, 1.9 + (i == 0 ? 0.35 : 0), fill = "leaded-window", sides = "ashlar", ring = "ashlar", ring_width = 0.12);
}
// The bands of brick where the nave meets the chancel, and the pale corners.
for (i = [0 : 5]) material("garden-brick") box([0.35, -4.08, SOUTH - 0.3 + i * 0.62], [1.08, -3.1, SOUTH + 0.05 + i * 0.62]);
for (p = [[-7.2, -7.2, 1, 3.5], [-3.7, -7.2, -1, 3.5], [7.6, -3.2, -1, 4.7]], i = [-1 : 5]) let (z = SOUTH + i * 0.5) if (z + 0.4 < p[3]) material("ashlar") translate([p[0], p[1], z])
  scale([p[2], 1, 1]) box([-0.04, -0.04, 0], i % 2 == 0 ? [0.4, 0.22, 0.46] : [0.22, 0.4, 0.46]);
// The low aisle, vestry and other blocks on the north side.
lean_to([-10, 3.4], [1, 6.6], 3.8, 5.9, FLINT, TILE, up = "-y");
house([1.6, 2], [4.9, 6.4], 4.6, 8, FLINT, TILE, along = "y", overhang = 0.2);
house([4.6, 2.3], [7.2, 5.4], 4.4, 5.8, FLINT, TILE, overhang = 0.15);
house([-3.2, 6.4], [-0.2, 10], 3.4, 4.2, FLINT, TILE, along = "y", overhang = 0.15);
house([-12.4, 3], [-9.9, 5.8], 3, 4.3, FLINT, TILE, overhang = 0.1);
// The turret, which is plastered, with louvres and a lead flashing at its foot, and a weathervane.
material("weathered-concrete") box([-9.6, -2.35, 5], [-6, 1.6, 9.7]);
material("lead") box([-9.7, -2.45, 7.05], [-5.9, 1.7, 7.15]);
for (k = [0 : 3]) translate([-7.8, -0.15, 0]) rotate(k * 90) translate([0, 0, 8.75]) for (s = [-1, 1]) material("dark-timber") box([s * 0.55 - 0.2, k == 0 ? -2.27 : -1.86, 0], [s * 0.55 + 0.2, -1.7, 0.7]);
material(TILE) translate([-7.8, -0.15, 0]) hull() { box([-2.2, -2.5, 9.65], [2.2, 2.15, 9.75]); box([-0.08, -0.08, 11.45], [0.08, 0.08, 11.5]); }
material("lead") for (s = [-1, 1], u = [-1, 1]) bar([-7.8 + s * 2.15, -0.15 + u * 2.1, 9.78], [-7.8, -0.15, 11.52], 0.1);
material("lead") translate([-7.8, -0.15, 11.4]) turned([[0.14, 0], [0.08, 0.3], [0.16, 0.45], [0, 0.65]], 10);
material("black-iron") translate([-7.8, -0.15, 0]) { box([-0.025, -0.025, 11.9], [0.025, 0.025, 13]); box([-0.3, -0.02, 12.25], [0.3, 0.02, 12.29]); box([-0.05, -0.015, 12.75], [0.35, 0.015, 12.95]); }

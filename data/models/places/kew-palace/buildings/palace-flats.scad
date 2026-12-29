// Kew Palace Flats, the brown brick house with pantiled roofs beside the sunken garden, and the low sheds behind it.
// Lengths are in metres, and zero is 5.1 m above sea level. The axes and the point are the same as the palace's.
// Every roof is from the points of the laser surveys of 2018 and 2021. The big window, the gable and the colours are from a
// photograph of the south-east corner. No photograph shows the other sides, so they have no windows here.

use <openheritage-1.scad>

SEA = 5.1;
BRICK = "brown-brick";  TILES = "clay-tile";

openings() {
  house([-30.4, 0.2], [-24.3, 7.4], 11.1 - SEA, 12.9 - SEA, walls = BRICK, roof = TILES, overhang = 0.12);
  // a wide window of three sashes
  translate([-27.45, 0.2, 8.45 - SEA]) opening("flat", 2.7, 2, depth = 0.15, fill = "white-paint", sides = "white-paint");
  translate([-24.3, 5.9, 7.75 - SEA]) rotate(90) opening("flat", 0.9, 1.9, fill = "sash-window", sides = "white-paint", sill = "ashlar");
}
material("white-paint") translate([-27.45, 0.2, 0]) { box([-1.45, -0.1, 8.33 - SEA], [1.45, 0.1, 8.47 - SEA]); for (x = [-1.33, -0.5, 0.5, 1.33]) box([x - 0.07, -0.03, 8.4 - SEA], [x + 0.07, 0.1, 10.5 - SEA]); box([-1.4, -0.03, 10.4 - SEA], [1.4, 0.1, 10.52 - SEA]); }
material("sash-window") for (w = [[-1.24, -0.6], [-0.4, 0.4], [0.6, 1.24]]) translate([-27.45, 0.3, 8.45 - SEA]) slab(0.02) translate([w[0], 0.05]) square([w[1] - w[0], 1.9]);
material("blue-grey-paint") box([-30.5, -0.05, 10.95 - SEA], [-24.2, 0.15, 11.1 - SEA]);
house([-34.5, 7.2], [-28, 13.4], 11 - SEA, 13.2 - SEA, walls = BRICK, roof = TILES, along = "y", overhang = 0.12);
lean_to([-36.4, 0.2], [-30.3, 7.4], 8.9 - SEA, 12.1 - SEA, walls = BRICK, roof = TILES);
translate([-30.6, 5.6, 11.8 - SEA]) chimney([0.8, 0.6], 2, BRICK, pots = 2);
// the lower range to the west, with a flat piece in the middle
lean_to([-44.4, 6.8], [-36.3, 12.4], 7.7 - SEA, 10.5 - SEA, walls = BRICK, roof = "slate", up = "-y");
lean_to([-44.4, 0.3], [-36.3, 3], 7.2 - SEA, 8.9 - SEA, walls = BRICK, roof = "slate");
material(BRICK) box([-44.4, 2.8, -0.5], [-36.3, 6.9, 8.7 - SEA]);
material("lead") box([-44.3, 2.9, 8.6 - SEA], [-36.4, 6.8, 8.75 - SEA]);
// lean-tos on the garden side, and the walled porch in front
material(BRICK) box([-28.1, 7.3, -0.5], [-24.9, 12.3, 7.65 - SEA]);
material("lead") box([-28.1, 7.3, 7.6 - SEA], [-24.8, 12.4, 7.8 - SEA]);
material(BRICK) box([-29.6, -4, -0.5], [-24.6, 0.3, 7.75 - SEA]);
material("lead") box([-29.7, -4.1, 7.7 - SEA], [-24.5, 0.3, 7.9 - SEA]);
lean_to([-38.2, 13.3], [-29.6, 35.5], 8.2 - SEA, 8.5 - SEA, walls = BRICK, roof = "lead", up = "x");
lean_to([-34.4, 35.5], [-30.4, 51.7], 7.15 - SEA, 7.35 - SEA, walls = BRICK, roof = "lead", up = "x");
lean_to([-41.3, 45.7], [-35.6, 50.8], 7.3 - SEA, 7.5 - SEA, walls = BRICK, roof = "lead", up = "y");

// The garden front of the house: a long low range with a flat roof, a clipped hedge before it, and a low red wall round the lawn
// with lavender along it. The laser gives their lines and heights, and a photograph the brick.
material(BRICK) box([-29.9, -18, -0.5], [-27.1, -4, 7.95 - SEA]);
material("brick") box([-30, -18.1, 7.93 - SEA], [-27, -4, 8.07 - SEA]);
material("hedge") box([-25.4, -17.6, -0.3], [-24.3, -6.4, 7.5 - SEA]);
module low_wall(from, to) { material("brick") box([from[0], from[1], -0.5], [to[0], to[1], 6.62 - SEA]); material("brown-brick") box([from[0] - 0.05, from[1] - 0.05, 6.6 - SEA], [to[0] + 0.05, to[1] + 0.05, 6.7 - SEA]); }
low_wall([-24.4, -5.2], [-14.3, -4.85]);  low_wall([-14.65, -11.8], [-14.3, -4.85]);
material("hedge") for (i = [0 : 21]) translate([-23.8 + i * 0.42, -5.75, 6.2 - SEA]) scale([0.3, 0.32, 0.36 + 0.05 * (i % 3)]) sphere(1, $fn = 8);

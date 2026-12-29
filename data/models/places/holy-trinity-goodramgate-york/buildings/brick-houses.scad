use <openheritage-1.scad>

// The backs of the tall houses east of the church, in the church's own x and y. Outlines, eaves and ridges are from the laser
// survey. The brick is a pale orange-brown in photographs. Its windows are mostly hidden by trees there, so they are a guess.
BRICK = "old-red-brick";

// A gabled house from a corner, `long` by `deep`, with windows on its west side, where x = 0. The ridge runs along y.
module back(at, turn, wide, long, eaves, ridge, rows, many) translate(at) rotate(turn) {
  openings() {
    material(BRICK) translate([0, long, 0]) rotate([90, 0, 0]) linear_extrude(long) polygon([[0, -1], [wide, -1], [wide, eaves], [wide / 2, ridge], [0, eaves]]);
    stand([0, long], [0, 0]) for (z = rows) for (i = [0 : many - 1]) translate([(i + 0.5) * long / many, 0, z]) opening("flat", 0.95, 1.45, depth = 0.1, fill = "sash-window", sides = BRICK, sill = "ashlar");
  }
  material("clay-tile") translate([0, long + 0.1, 0]) rotate([90, 0, 0]) linear_extrude(long + 0.2)
    polygon([[-0.2, eaves - 0.18], [wide / 2, ridge], [wide + 0.2, eaves - 0.18], [wide + 0.2, eaves - 0.04], [wide / 2, ridge + 0.14], [-0.2, eaves - 0.04]]);
  translate([wide / 2, long - 0.6, ridge - 0.8]) chimney([1.4, 0.7], 2.3, stone = BRICK, pots = 4);
}
back([23.5, -10.5, 0], 11.5, 10.2, 16.2, 10, 13.8, [1.2, 4.2, 7.2], 5);

// The Bothy, where the gardeners lived, against the outside of the walled garden's yard. Lengths are in metres. x runs across it
// and y along it, to the north. Zero is in the middle of the ridge line, at the height of the yard, 57.9 m above the sea. Its
// size, roof, chimney and three dormers are from the laser survey. The windows, the door and the look of a dormer on the east
// front are from a photograph of its northern half. No photograph shows the rest of the walls, so they have no windows.

use <openheritage-1.scad>

HALF = 2.95;
ENDS = [-9.4, 6.75];
EAVES = 2.9;
RIDGE = 4.65;
WINDOWS = [5.4, 1.8];
DOOR = 3.35;
DORMERS = [4.25, -1.5, -6.5];
PAINT = "grey-paint";            // dark grey paint on the frames

module east() translate([HALF, 0, 0]) rotate(90) children();   // x then runs to the north, and the outside faces minus y

openings() {
  house([-HALF, ENDS[0]], [HALF, ENDS[1]], EAVES, RIDGE, "orange-brick", "mossy-clay-tile", along = "y", overhang = 0.2);
  east() {
    for (x = WINDOWS) translate([x, 0, 0.84]) opening("segmental", 1.02, 1.15, rise = 0.1, depth = 0.1, fill = "sash-window", sides = "orange-brick");
    translate([DOOR, 0, 0.05]) opening("segmental", 0.95, 2.1, rise = 0.12, depth = 0.25, fill = "shadow", sides = PAINT);
  }
}
east() {
  material(PAINT) {
    for (x = WINDOWS) translate([x, 0, 0]) box([-0.6, -0.06, 0.78], [0.6, 0.05, 0.84]);
    // The gutter and the pipe.
    translate([ENDS[0], -0.26, EAVES - 0.07]) rotate([0, 90, 0]) cylinder(r = 0.055, h = ENDS[1] - ENDS[0], $fn = 10);
    translate([0.5, -0.07, 0]) cylinder(r = 0.04, h = EAVES - 0.15, $fn = 10);
    for (z = [0.15, 1.3, 2.5]) translate([0.5, -0.07, z]) cylinder(r = 0.055, h = 0.07, $fn = 10);
    slab(0.1, 0.03) translate([DOOR, 0.05]) difference() {
      arch("segmental", 1.03, 2.14, 0.13);
      translate([0, -0.1]) arch("segmental", 0.93, 2.18, 0.12);
    }
  }
  material("paving") box([DOOR - 0.6, -0.75, -0.3], [DOOR + 0.6, 0.05, 0.06]);
  // Bricks on end over the windows and the door
  material("brick") for (x = concat(WINDOWS, [DOOR]), i = [-6 : 6]) let (top = x == DOOR ? 2.2 : 2.01, wide = x == DOOR ? 0.085 : 0.09)
    translate([x + i * wide, 0, top - 0.0032 * i * i]) rotate([0, i * 1.4, 0]) box([-0.036, -0.012, 0], [0.036, 0.03, 0.22]);
  // The dormers: small windows under tiled gables.
  for (x = DORMERS) translate([x, 0.25, EAVES + 0.1]) {
    material("orange-brick") box([-0.55, 0.05, -0.3], [0.55, 1.6, 0.85]);
    material("orange-brick") translate([0, 0.05, 0]) slab(1.55) polygon([[-0.55, 0.8], [0, 1.25], [0.55, 0.8]]);
    material("sash-window") box([-0.45, 0, 0.02], [0.45, 0.06, 0.76]);
    material(PAINT) {
      for (s = [-1, 1]) box([s * 0.5 - 0.05, -0.05, -0.08], [s * 0.5 + 0.05, 0.1, 0.86]);
      box([-0.62, -0.08, -0.1], [0.62, 0.1, 0]);
      box([-0.62, -0.06, 0.76], [0.62, 0.1, 0.88]);
    }
    material("mossy-clay-tile") translate([0, -0.12, 0]) slab(2.4) for (s = [0, 1]) mirror([s, 0]) polygon([[0, 1.24], [0.8, 0.66], [0.8, 0.76], [0, 1.36]]);
  }
}
translate([0, 1.6, RIDGE - 0.35]) chimney([0.62, 0.6], 1.85, stone = "orange-brick", pots = 1);
// The end of the tall garden wall, which the north end stands against. It is 3.8 m high in the laser survey.
material("orange-brick") box([-2.2, 6.7, -0.6], [16.5, 7.15, 3.75]);
material("grey-sandstone") box([-2.2, 6.62, 3.74], [16.5, 7.23, 3.86]);

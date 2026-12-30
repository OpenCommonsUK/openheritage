use <openheritage-1.scad>

// The two brick walls along the sides of the forecourt. Zero is the middle of the house, whose axes they share.
// The lines and the heights are from the laser survey. The rest is from photographs of the west wall, and the east wall is
// drawn to match it.
WEST = [[-56.9, 80], [-57.0, 88], [-57.1, 97], [-57.6, 107], [-58.0, 117], [-58.2, 127], [-58.35, 133.2]];
EAST = [[56.4, 77], [57, 83], [57.7, 88], [58.3, 97], [58.8, 107], [59.6, 117], [59.9, 127], [60.2, 131.4]];
ENDS = [[-58.7, 141.4], [60.7, 139.4]];   // where the stone-topped length after each wall stops
DOOR = 110;              // the way through the west wall
EAVES = 3.42;
RIDGE = 4.15;
STONE = "weathered-stone";

module between(a, b) translate([a[0], a[1], 0]) rotate(atan2(b[1] - a[1], b[0] - a[0])) children();
function at(line, y) = [for (i = [0 : len(line) - 2]) if (line[i][1] <= y && y < line[i + 1][1]) line[i] + (line[i + 1] - line[i]) * (y - line[i][1]) / (line[i + 1][1] - line[i][1])][0];

module wall(line) for (i = [0 : len(line) - 2]) let (a = line[i], b = line[i + 1], long = norm(b - a) + 0.03) between(a, b) {
  material("old-brick") box([0, -0.34, -0.8], [long, 0.34, EAVES - 0.1]);
  // Rows of small bricks stand out under the sloping top.
  material("old-brick") { box([0, -0.4, EAVES - 0.42], [long, 0.4, EAVES - 0.34]); box([0, -0.46, EAVES - 0.14], [long, 0.46, EAVES - 0.02]); }
  material("old-brick") for (x = [0.1 : 0.26 : long - 0.1], s = [-1, 1]) box([x, s > 0 ? 0.34 : -0.42, EAVES - 0.33], [x + 0.12, s > 0 ? 0.42 : -0.34, EAVES - 0.12]);
  material("red-brown-clay-tile") translate([0, 0, EAVES - 0.03]) rotate([90, 0, 90]) linear_extrude(long) polygon([[-0.6, 0], [0.6, 0], [0.57, 0.1], [0.12, RIDGE - EAVES], [-0.12, RIDGE - EAVES], [-0.57, 0.1]]);
  // Shallow piers.
  material("old-brick") for (x = [2 : 4.6 : long - 0.5]) box([x, -0.41, -0.8], [x + 0.5, 0.41, EAVES - 0.3]);
}
module urn(high, wide) material(STONE) {
  box([-wide * 0.72, -wide * 0.72, 0], [wide * 0.72, wide * 0.72, high * 0.1]);
  turned([[wide * 0.6, high * 0.08], [wide * 0.3, high * 0.24], [wide * 0.2, high * 0.28], [wide * 0.24, high * 0.34], [wide * 0.6, high * 0.42], [wide * 0.62, high * 0.66], [wide * 0.84, high * 0.7], [wide * 0.8, high * 0.75], [wide * 0.5, high * 0.86], [wide * 0.2, high * 0.9], [wide * 0.28, high * 0.95], [0, high]], 14);
}
module finish(a, b) {
  long = norm(b - a);
  between(a, b) {
    // The tall pier at the end of the brick.
    material(STONE) {
      box([-0.6, -0.6, -0.8], [0.6, 0.6, 4.75]);
      box([-0.68, -0.68, -0.8], [0.68, 0.68, 0.5]);
      for (z = [1 : 0.62 : 3.6]) box([-0.65, -0.65, z], [0.65, 0.65, z + 0.5]);
      for (s = [-1, 1], x = [-0.35, 0.35]) translate([x, s * 0.6, 4.42]) rotate([90, 0, 0]) cylinder(r = 0.12, h = 0.1, center = true, $fn = 12);
      box([-0.8, -0.8, 4.72], [0.8, 0.8, 4.86]); box([-0.95, -0.95, 4.84], [0.95, 0.95, 5]);
    }
    translate([0, 0, 5]) urn(1.95, 0.52);
    // Brick below, with a deep band of stone along the top.
    material("old-brick") box([0.6, -0.3, -0.8], [long, 0.3, 3.55]);
    material(STONE) { box([0.6, -0.38, 3.5], [long, 0.38, 3.66]); box([0.6, -0.33, 3.6], [long, 0.33, 4.6]); box([0.6, -0.42, 4.56], [long, 0.42, 4.7]); box([0.6, -0.5, 4.68], [long, 0.5, 4.86]); for (x = [0.75 : 0.3 : long - 0.4], s = [-1, 1]) box([x, s > 0 ? 0.33 : -0.4, 4.42], [x + 0.14, s > 0 ? 0.4 : -0.33, 4.57]); }
    translate([long, 0, 0]) { material(STONE) { box([-0.45, -0.45, -0.8], [0.45, 0.45, 4.9]); box([-0.56, -0.56, 4.82], [0.56, 0.56, 5]); } translate([0, 0, 5]) urn(1.05, 0.42); }
  }
}
difference() {
  wall(WEST);
  material("old-brick") translate(concat(at(WEST, DOOR), 0)) box([-1, -0.62, 0], [1, 0.62, 2.35]);
}
translate(concat(at(WEST, DOOR), 0)) {
  material(STONE) for (s = [-1, 1]) scale([1, s, 1]) { box([-0.44, 0.6, -0.5], [0.44, 0.95, 2.4]); box([-0.5, 0.65, 2.1], [0.5, 1.15, 2.42]); }
  material(STONE) { box([-0.46, -0.95, 2.35], [0.46, 0.95, 2.85]); box([-0.6, -1.15, 2.8], [0.6, 1.15, 3.02]); }
  material("dark-timber") box([-0.06, -0.62, 0], [0.06, 0.62, 2.35]);
  material("old-brick") for (s = [-1, 1]) scale([1, s, 1]) box([-0.5, 1.3, -0.5], [0.5, 1.75, 3.1]);
}
wall(EAST);
finish(WEST[len(WEST) - 1] + [-0.05, 0.5], ENDS[0]);
finish(EAST[len(EAST) - 1] + [0.03, 0.5], ENDS[1]);

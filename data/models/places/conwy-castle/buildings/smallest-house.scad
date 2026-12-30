use <openheritage-1.scad>
// The Smallest House in Great Britain. Its front looks out towards minus y, over the quay, and x is to the right as you face it,
// in metres from the middle of its front. It is 1.8 m wide, 2.5 m deep and 3.1 m high inside. It leans on the town wall.

WIDE = 1.85;
DEEP = 3;

EAVES = 3.5;

module hole(x, z, w, h, fill) translate([x, 0, z]) opening("flat", w, h, depth = 0.12, fill = fill, sides = "red-paint");

openings() {
  material("red-paint") {
    box([-WIDE / 2, 0, -0.5], [WIDE / 2, DEEP, EAVES]);
    translate([-WIDE / 2, 0, 0]) rotate([90, 0, 90]) linear_extrude(WIDE) polygon([[0, EAVES], [DEEP, EAVES], [DEEP, EAVES + 1.3]]);
  }
  hole(-0.28, 0.05, 0.65, 1.7, "dark-timber");
  hole(0.47, 1.2, 0.32, 0.52, "sash-window");
  hole(0, 2.6, 0.55, 0.72, "sash-window");
}
// The sign with its name
material("white-paint") box([-0.25, -0.04, 1.88], [0.5, 0, 2.45]);
material("slate") translate([-WIDE / 2 - 0.05, 0, 0]) rotate([90, 0, 90]) linear_extrude(WIDE + 0.05)
  polygon([[-0.15, EAVES - 0.05], [-0.15, EAVES + 0.05], [DEEP, EAVES + 1.45], [DEEP, EAVES + 1.3]]);
translate([0.6, DEEP - 0.5, EAVES + 0.8]) chimney([0.55, 0.55], 1.5, stone = "brick", pots = 1);
// The wall of a cottage that used to stand next door
material("rubble") box([-WIDE / 2 - 0.5, -0.05, -0.5], [-WIDE / 2, DEEP, 4.2]);

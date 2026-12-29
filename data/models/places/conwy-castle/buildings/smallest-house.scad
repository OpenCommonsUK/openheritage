use <openheritage-1.scad>
// The Smallest House in Great Britain. Its front looks out towards minus y, over the quay, and x is to the right as you face it,
// in metres from the middle of its front. It is 1.8 m wide, 2.5 m deep and 3.1 m high inside. It leans on the town wall.

WIDE = 1.85;
DEEP = 3;

openings() {
  material("red-paint") {
    box([-WIDE / 2, 0, -0.5], [WIDE / 2, DEEP, 3.3]);
    translate([-WIDE / 2, 0, 0]) rotate([90, 0, 90]) linear_extrude(WIDE) polygon([[0, 3.2], [DEEP, 3.2], [DEEP, 4.5]]);
  }
  translate([-0.38, 0, 0.05]) opening("flat", 0.72, 1.75, depth = 0.1, fill = "red-paint", sides = "white-paint", ring = "white-paint", ring_width = 0.07);
  translate([0.48, 0, 0.75]) opening("flat", 0.6, 0.85, depth = 0.08, fill = "window-glass", sides = "white-paint", ring = "white-paint", ring_width = 0.06, sill = "white-paint");
  translate([0.05, 0, 2.25]) opening("flat", 0.85, 0.65, depth = 0.08, fill = "window-glass", sides = "white-paint", ring = "white-paint", ring_width = 0.06, sill = "white-paint");
}
material("slate") translate([-WIDE / 2 - 0.05, 0, 0]) rotate([90, 0, 90]) linear_extrude(WIDE + 0.1)
  polygon([[-0.15, 3.15], [-0.15, 3.25], [DEEP, 4.65], [DEEP, 4.5]]);
translate([0.65, DEEP - 0.5, 4]) chimney([0.55, 0.55], 1.5, stone = "brick", pots = 1);
// The wall of a cottage that used to stand next door
material("rubble") box([-WIDE / 2 - 0.5, -0.05, -0.5], [-WIDE / 2, DEEP, 3.9]);

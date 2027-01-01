// The visitor centre and museum of 2004. The villa's remains are under the big fan-shaped hall.
// x runs out of the front, to the east, and y along it, to the north. Zero is the middle of the round entrance drum,
// 29.1 m above the sea. The plan and the heights of the roofs are from the laser flights of 2021 and 2024. The front is from
// photographs of 2006 (commons-12281441) and 2010 (commons-14595918).
use <openheritage-1.scad>

BOARDS = "timber";
EDGE = "weathered-lead";      // the metal edge of every roof
THICK = 0.34;                 // of a roof, at its edge
FRONT = 0.35;                 // where the front wall stands, and below how far the roof goes
FRONT_EAVE = 1;

// The hall's two roofs are parts of cones round the drum. The inner one rises outwards, and the outer one falls
INNER = 17.1;
OUTER = 26.4;
INNER_WALL = 15.6;
OUTER_WALL = 25.3;
SOUTH = -17.5;                // where the outer roof is cut off straight, beside the link
function inner(r) = 3.49 + 0.224 * r;
function outer(r) = 8.72 - 0.188 * r;

// What is behind the front and, for the outer ring, north of the straight cut
module behind(front, south = -40) box([-40, south, -5], [front, 40, 20]);
module ring(points) rotate_extrude($fn = 96) polygon(points);

module roof(from, to, front, south, rising) {
  function top(r) = rising ? inner(r) : outer(r);
  material(EDGE) intersection() {
    ring([[from, top(from) - THICK], [to, top(to) - THICK], [to, top(to)], [from, top(from)]]);
    behind(front, south);
  }
  material("sedum") intersection() {
    ring([[from, top(from) - 0.1], [to - 0.22, top(to - 0.22) - 0.1], [to - 0.22, top(to - 0.22) + 0.05], [from, top(from) + 0.05]]);
    behind(front - 0.22, south + 0.22);
  }
}

module hall() {
  material(BOARDS) intersection() {
    ring([[0, -0.1], [INNER_WALL, -0.1], [INNER_WALL, inner(INNER_WALL) - 0.3], [0, inner(0) - 0.3]]);
    behind(FRONT);
  }
  material(BOARDS) intersection() {
    ring([[15, -0.1], [OUTER_WALL, -0.1], [OUTER_WALL, outer(OUTER_WALL) - 0.3], [15, outer(15) - 0.3]]);
    behind(FRONT, SOUTH + 0.8);
  }
  roof(0, INNER, FRONT_EAVE, -40, true);
  roof(15.5, OUTER, FRONT_EAVE, SOUTH, false);
  // The brick foot, higher to the north with the ground
  material("dark-red-brick") intersection() {
    ring([[0, -1.6], [OUTER_WALL + 0.06, -1.6], [OUTER_WALL + 0.06, 0], [0, 0]]);
    behind(FRONT + 0.06, SOUTH + 0.74);
  }
  material("dark-red-brick") box([-1, 2, -1.6], [FRONT + 0.06, 24.9, 0.45]);
  material("carved-grey-stone") box([-1, -15.6, 0], [FRONT + 0.1, -2, 0.1]);
  material("carved-grey-stone") box([-1, 2, 0.45], [FRONT + 0.1, 24.9, 0.55]);
  // Strips between the panels of boards, and the pipes beside the drum
  material("larch-boards") for (y = [-15.5, -13.1, -10.6, -8.1, -5.6]) strip(y, 0.1, inner(-y));
  material("larch-boards") for (y = [5.6, 8.1, 10.6, 13.1, 15.5]) strip(y, 0.55, inner(y));
  material("larch-boards") for (y = [18, 20.5, 23]) strip(y, 0.55, outer(y));
  material("white-paint") for (s = [-1, 1]) translate([FRONT + 0.06, s * 2.95, s < 0 ? -0.3 : 0.2]) cylinder(r = 0.05, h = 3.5, $fn = 8);
}
module strip(y, from, roof) box([0, y - 0.05, from], [FRONT + 0.04, y + 0.05, roof - 0.3]);

// The drum: upright boards, a wide rim round a flat roof, and narrow windows
module drum() {
  material("larch-boards") translate([0, 0, 0.5]) cylinder(r = 2.75, h = 5.2, $fn = 64);
  material("dark-red-brick") translate([0, 0, -1.6]) cylinder(r = 2.79, h = 2.05, $fn = 64);
  material("carved-grey-stone") translate([0, 0, 0.45]) cylinder(r = 2.84, h = 0.1, $fn = 64);
  material("larch-boards") ring([[2.4, 5.5], [2.75, 5.5], [2.82, 6.2], [3.08, 6.72], [2.4, 6.72]]);
  material(EDGE) ring([[2.4, 6.72], [3.14, 6.72], [3.14, 6.92], [2.4, 6.92]]);
  material("lead") translate([0, 0, 5.8]) cylinder(r = 2.5, h = 0.16, $fn = 64);
  material("dark-timber") for (a = [-88 : 8 : 88]) rotate(a) translate([2.74, 0, 0.55]) box([0, -0.015, 0], [0.025, 0.015, 5]);
  for (a = [-64, -32, 0, 32, 64]) rotate(a) translate([2.72, 0, 1]) rotate(90) window(0.5, 1.55);
}

// A narrow window in a dark frame, facing minus y, with its foot on zero
module window(wide, high) {
  material("dark-timber") box([-wide / 2 - 0.07, -0.08, -0.07], [wide / 2 + 0.07, 0.1, high + 0.07]);
  material("window-glass") box([-wide / 2, -0.1, 0], [wide / 2, 0, high]);
  material("dark-timber") box([-wide / 2, -0.12, high * 0.36], [wide / 2, 0, high * 0.36 + 0.05]);
}

// The long wing to the south, with the shop and cafe, under one roof that rises towards the hall
WEST = -24.4;
EAST = 6.6;
LOW = -36.7;
HIGH = -24.5;
PORCH = -26.4;                // the wall behind the posts of the open porch
function wing_roof(y) = 4.01 + 0.1505 * (y + 30.5);

// A piece of the wing between two values of x, drawn on [y, height]
module along(from, to) translate([from, 0, 0]) rotate([90, 0, 90]) linear_extrude(to - from) children();
module under(from, to, foot, gap = 0.3) polygon([[from, foot], [to, foot], [to, wing_roof(to) - gap], [from, wing_roof(from) - gap]]);

module wing() {
  material(BOARDS) along(WEST, EAST) under(LOW, PORCH, -0.1);
  material(BOARDS) along(WEST, -4.6) under(PORCH - 0.5, HIGH, -0.1);
  material("dark-red-brick") box([WEST - 0.05, LOW - 0.05, -2], [EAST + 0.05, PORCH + 0.05, -0.2]);
  material("dark-red-brick") box([WEST - 0.05, PORCH - 0.5, -2], [-4.6, HIGH + 0.05, -0.2]);
  material("carved-grey-stone") box([WEST - 0.09, LOW - 0.09, -0.2], [EAST + 0.09, PORCH + 0.05, -0.1]);
  material("paving") box([-4.6, PORCH, -2], [EAST, HIGH, -0.25]);
  material(EDGE) along(-25.05, 7.45) polygon([for (p = [[-37.8, -THICK], [-23.4, -THICK], [-23.4, 0], [-37.8, 0]]) [p[0], wing_roof(p[0]) + p[1]]]);
  material("sedum") along(-24.85, 7.25) polygon([for (p = [[-37.6, -0.1], [-23.6, -0.1], [-23.6, 0.05], [-37.6, 0.05]]) [p[0], wing_roof(p[0]) + p[1]]]);
  // The end towards the lawn: strips between the boards, and four narrow windows
  material("larch-boards") for (y = [LOW + 0.05, -32.9, -29.7, PORCH - 0.05]) along(EAST, EAST + 0.05) under(y - 0.05, y + 0.05, -0.1);
  for (y = [-35.5, -33.7, -29.2, -27.6]) translate([EAST, y, 0.75]) rotate(90) window(0.5, 1.25);
  // The porch: square posts on brick feet, glass doors and high windows
  for (x = [EAST - 0.3, 3, -0.3, -3.6]) {
    material("larch-boards") along(x - 0.17, x + 0.17) under(HIGH - 0.36, HIGH, 0);
    material("dark-red-brick") box([x - 0.25, HIGH - 0.44, -2], [x + 0.25, HIGH + 0.06, 0]);
  }
  material("window-glass") along(-4, 5.6) polygon([[PORCH, 0], [PORCH + 0.06, 0], [PORCH + 0.06, 3.9], [PORCH, 3.9]]);
  material("dark-timber") for (x = [-4 : 1.2 : 5.6]) box([x - 0.04, PORCH, 0], [x + 0.04, PORCH + 0.1, 3.9]);
  material("dark-timber") for (z = [0, 2.3, 3.85]) box([-4, PORCH, z], [5.6, PORCH + 0.1, z + 0.08]);
}

// A low flat roof at the back of the wing. What is under it isn't in any open photograph, so it stands on plain posts
module canopy() {
  material(EDGE) box([-26.9, -36.4, 1.95], [WEST, -29, 2.12]);
  material("timber") for (y = [-36.2, -32.7, -29.2]) box([-26.75, y - 0.06, -1.5], [-26.63, y + 0.06, 1.95]);
}

// The low link between them, with a flat roof and a glass front
module link() {
  material(BOARDS) box([-18.5, HIGH - 0.3, -1.6], [-5.2, SOUTH + 1, 2.9]);
  material("window-glass") box([-5.2, HIGH, 0], [-4.95, SOUTH + 0.8, 2.85]);
  material("grey-boards") for (y = [HIGH : 1.1 : SOUTH + 0.8]) box([-5, y - 0.04, 0], [-4.88, y + 0.04, 2.85]);
  material("paving") box([-5.2, HIGH, -1.6], [-4.3, SOUTH + 0.8, -0.05]);
  material(EDGE) box([-18.9, -23.6, 2.82], [-4.3, SOUTH + 0.7, 3.1]);
}

hall();
drum();
wing();
canopy();
link();

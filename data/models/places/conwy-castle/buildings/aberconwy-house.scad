use <openheritage-1.scad>
// Aberconwy House, on the corner of Castle Street and the High Street. x is along Castle Street towards the High Street, and
// minus y looks out over Castle Street, in metres from the middle of the house at the height of the pavement. The walls and
// roof are measured from the laser survey of 2021, and the windows, doors and steps are from Cadw's description.

WALL = "rubble";
FRAME = "buff-sandstone";
HALF = [7.4, 2.9];
FIRST = 2.7;   // the floor with the hall, at the top of the steps
SECOND = 4.6;  // the timbered floor, which stands out over the street
EAVES = 6.6;   // over the street
REAR = 8.7;    // at the back, where the roof stops higher up
RIDGE = 10.6;
TOP = 0.4;     // the line of the ridge, behind the middle of the house
OUT = 0.45;    // how far the timbered floor stands out

module casement(n, w, h) {
  opening("flat", w, h, depth = 0.12, fill = "lattice-window", sides = "dark-timber", ring = "dark-timber", ring_width = 0.09);
  if (!$hole) material("dark-timber") if (n > 1) for (i = [1 : n - 1]) box([-w / 2 + i * w / n - 0.04, 0, 0], [-w / 2 + i * w / n + 0.04, 0.14, h]);
}

module stone_floors() {
  openings() {
    material(WALL) box([-HALF[0], -HALF[1], -1], [HALF[0], HALF[1], SECOND]);
    translate([-5.6, -HALF[1], -0.6]) opening("segmental", 1.1, 2.1, depth = 0.25, fill = "dark-timber", sides = FRAME, ring = FRAME);
    translate([-3.6, -HALF[1], 0.5]) casement(2, 1.2, 1);
    translate([3.2, -HALF[1], 0.5]) casement(2, 1.2, 1);
    translate([5.6, -HALF[1], 0]) casement(2, 1, 1.2);
    translate([-0.6, -HALF[1], FIRST]) opening("flat", 1, 2.05, depth = 0.15, fill = "dark-timber", sides = "dark-timber", ring = "dark-timber", ring_width = 0.1);
    translate([1.6, -HALF[1], FIRST + 0.7]) opening("flat", 1, 1.4, depth = 0.1, fill = "sash-window", sides = "white-paint");
    translate([3, -HALF[1], FIRST + 0.7]) opening("flat", 1.3, 1.4, depth = 0.1, fill = "sash-window", sides = "white-paint");
    stand([HALF[0], -HALF[1]], [HALF[0], HALF[1]]) translate([2.6, 0, FIRST + 0.7]) casement(3, 1.7, 1.1);
  }
  // The window that stands out on corbels
  material("dark-timber") box([-3.9, -HALF[1] - 0.6, FIRST + 0.5], [-2.1, -HALF[1], FIRST + 1.95]);
  material("lattice-window") box([-3.8, -HALF[1] - 0.62, FIRST + 0.75], [-2.2, -HALF[1], FIRST + 1.8]);
  material(FRAME) hull() {
    box([-3.9, -HALF[1] - 0.6, FIRST + 0.4], [-2.1, -HALF[1], FIRST + 0.5]);
    box([-3.5, -HALF[1] - 0.1, FIRST - 0.1], [-2.5, -HALF[1], FIRST]);
  }
}

// Steps go up along the wall to the hall
module stair() material(WALL) {
  for (i = [0 : 14]) box([4.1 - i * 0.27, -HALF[1] - 1.3, -0.5], [4.1 - i * 0.27 + 0.27, -HALF[1], (i + 1) * FIRST / 15]);
  box([-1.3, -HALF[1] - 1.3, -0.5], [0.06, -HALF[1], FIRST]);
  translate([0, -HALF[1] - 1.3, 0]) rotate([90, 0, 0]) linear_extrude(0.25)
    polygon([[-1.3, -0.5], [4.4, -0.5], [4.4, 1], [0.2, FIRST + 0.9], [-1.3, FIRST + 0.9]]);
}

// White panels between oak posts, with curved braces
module timbered() {
  a = [-HALF[0] - 0.05, -HALF[1] - OUT];
  b = [HALF[0] + OUT, HALF[1]];
  openings() {
    material("render") {
      box([a[0], a[1], SECOND], [b[0], b[1], EAVES]);
      for (x = [a[0], b[0] - 0.3]) translate([x, 0, 0]) rotate([90, 0, 90]) linear_extrude(0.3)
        polygon([[a[1], EAVES - 0.1], [b[1], EAVES - 0.1], [b[1], REAR - 0.1], [TOP, RIDGE - 0.1], [a[1], EAVES]]);
      box([a[0], b[1] - 0.3, EAVES - 0.1], [b[0], b[1], REAR - 0.05]);
    }
    for (x = [-4.6, 0, 4.8]) translate([x, a[1], SECOND + 0.75]) casement(2, 1.1, 0.95);
    stand([b[0], a[1]], [b[0], b[1]]) translate([3.3, 0, SECOND + 0.75]) casement(2, 1.1, 0.95);
  }
  material("dark-timber") {
    for (z = [SECOND, EAVES - 0.2]) {
      box([a[0] - 0.02, a[1] - 0.05, z], [b[0] + 0.05, a[1] + 0.1, z + 0.22]);
      box([b[0] - 0.1, a[1] - 0.05, z], [b[0] + 0.05, b[1], z + 0.22]);
    }
    for (x = [a[0] + 0.1, -5.6, -3.2, -1, 1, 3.6, 6, b[0] - 0.1]) box([x - 0.12, a[1] - 0.04, SECOND], [x + 0.12, a[1] + 0.1, EAVES]);
    for (y = [a[1] + 0.12, -1.3, 0.7, b[1] - 0.12]) box([b[0] - 0.1, y - 0.12, SECOND], [b[0] + 0.04, y + 0.12, EAVES]);
    for (x = [a[0] + 0.1, 3.6]) bar([x, a[1] - 0.01, EAVES - 0.9], [x + 1, a[1] - 0.01, EAVES - 0.1], 0.14);
    for (x = [-3.2, b[0] - 0.1]) bar([x, a[1] - 0.01, EAVES - 0.9], [x - 1, a[1] - 0.01, EAVES - 0.1], 0.14);
    for (y = [-2.2, -0.2, 1.8]) box([b[0] - 0.05, y - 0.1, EAVES], [b[0] + 0.03, y + 0.1, EAVES + (y < -1 ? 1 : y > 1 ? 2.6 : 3.2)]);
    for (x = [-6.4 : 1.6 : 6.8]) hull() {
      box([x - 0.1, a[1], SECOND - 0.15], [x + 0.1, a[1] + 0.1, SECOND]);
      box([x - 0.1, -HALF[1] - 0.02, SECOND - 0.7], [x + 0.1, -HALF[1], SECOND]);
    }
  }
}

module roof() {
  material("slate") translate([-HALF[0] - 0.15, 0, 0]) rotate([90, 0, 90]) linear_extrude(2 * HALF[0] + OUT + 0.4)
    polygon([[-HALF[1] - 0.7, EAVES - 0.35], [-HALF[1] - 0.7, EAVES - 0.15], [TOP, RIDGE + 0.1], [HALF[1] + 0.2, REAR], [HALF[1] + 0.2, REAR - 0.2], [TOP, RIDGE - 0.15]]);
  translate([0.7, -1.2, RIDGE - 2.4]) chimney([1.1, 0.9], 2.9, stone = WALL, pots = 1);
  material(WALL) box([1.5, HALF[1] - 0.1, -1], [3.8, HALF[1] + 0.6, REAR]);
}

stone_floors();
stair();
timbered();
roof();

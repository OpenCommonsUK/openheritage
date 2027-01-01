use <openheritage-1.scad>

// The stone walls that hold up the churchyard of Holy Trinity. They share the zero point and the axes of the church.
//
// Where they stand and how high they are is read from the points of the 2018 laser survey. The coping, the gate piers and
// the blocked gateway are from a photograph of 2024. Only the side to the street is seen in photographs: the others are
// plain walls, and some of them may be railings.

STONE = "coursed-golden-rubble";
TRIM = "dark-sandstone";

STREET = -9.75;            // the face towards the car parks, where the ground drops by 2.5 m
THICK = 0.5;
TOP = -0.15;
FOOT = -3.6;
GATE = [17.3, 20.1];       // the middles of the piers
EAST = 27.9;               // the wall beside the lane

module wall(from, to, top, foot, stone = STONE) {
  material(stone) box([from[0], from[1], foot], [to[0], to[1], top - 0.16]);
  material(TRIM) box([from[0] - 0.06, from[1] - 0.06, top - 0.18], [to[0] + 0.06, to[1] + 0.06, top]);
}

// the street side
wall([-29, STREET], [GATE[0], STREET + THICK], TOP, FOOT);
wall([GATE[1], STREET], [EAST + 0.3, STREET + THICK], TOP, FOOT);
// the gateway, which has been walled up
material("mixed-stone") box([GATE[0], STREET + 0.1, FOOT], [GATE[1], STREET + 0.45, TOP - 0.45]);
for (x = GATE) translate([x, STREET + 0.25, 0]) {
  material(STONE) box([-0.33, -0.36, FOOT], [0.33, 0.36, 0.2]);
  material(TRIM) {
    box([-0.4, -0.43, 0.18], [0.4, 0.43, 0.34]);
    translate([0, 0, 0.33]) rotate(45) cylinder(r1 = 0.5, r2 = 0.06, h = 0.6, $fn = 4);
  }
}
// the east side, and the walls round the sunken yard behind the chancel
wall([EAST - 0.3, STREET], [EAST + 0.2, -1.2], 1.05, FOOT);
wall([EAST, -2.15], [36.7, -1.75], 0.1, FOOT);
wall([27.3, 19.6], [27.8, 26.4], 1.15, -1.2);
wall([26.2, 18.9], [31.5, 19.3], 1.4, -2.6);
wall([31.4, 13.2], [31.8, 19.3], 1.9, -2.6);

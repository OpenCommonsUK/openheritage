use <openheritage-1.scad>

// No open photograph was found. The form follows its list entry, and every size is a guess. The front faces minus y.
WIDE = 6;
DEEP = 3.4;
WALLS = 3;          // to the underside of the beam
FLOOR = 0.35;
SIDES = 0.9;        // the piece of wall at each end of the front
COLUMNS = [-1.05, 1.05];

module across(out, low, high) box([-WIDE / 2 - out, -DEEP / 2 - out, low], [WIDE / 2 + out, DEEP / 2 + out, high]);

material("ashlar") {
  across(0.35, -1, FLOOR);
  across(0.05, WALLS, 3.5);
  across(0.3, 3.49, 3.72);
  for (x = COLUMNS) translate([x, -DEEP / 2 + 0.4, 0]) {
    turned([[0.34, FLOOR - 0.01], [0.34, 0.42], [0.26, 0.5], [0.24, 0.52], [0.2, 2.7], [0.3, 2.84]], sides = 20);
    box([-0.32, -0.32, 2.83], [0.32, 0.32, WALLS + 0.01]);
  }
}
material("stone") difference() {
  across(0, 0.3, WALLS + 0.01);
  box([-WIDE / 2 + SIDES, -DEEP, FLOOR], [WIDE / 2 - SIDES, DEEP / 2 - 0.4, WALLS]);  // the open room behind the columns
}
house([-WIDE / 2 - 0.2, -DEEP / 2 - 0.2], [WIDE / 2 + 0.2, DEEP / 2 + 0.2], 3.73, 4.5, "stone", "lead", hip = 1.7, overhang = 0.05, base = 3.6);

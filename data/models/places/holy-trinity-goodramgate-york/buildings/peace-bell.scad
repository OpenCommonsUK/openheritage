use <openheritage-1.scad>

// A bell hung low in a wooden frame beside the porch. The front faces minus y. Every size is read from one photograph.
WIDE = 1.5;
HIGH = 1.35;

material("dark-timber") {
  for (s = [-1, 1]) {
    box([s * WIDE / 2 - 0.05, -0.05, -0.1], [s * WIDE / 2 + 0.05, 0.05, HIGH]);
    box([s * WIDE / 2 - 0.05, -0.4, -0.1], [s * WIDE / 2 + 0.05, 0.4, 0.08]);
  }
  box([-WIDE / 2, -0.06, HIGH - 0.18], [WIDE / 2, 0.06, HIGH]);
}
material("lead") translate([0, 0, 0.12]) turned([[0, 0.1], [0.5, 0], [0.53, 0.05], [0.42, 0.25], [0.32, 0.5], [0.28, 0.75], [0.2, 0.88], [0.06, 0.92], [0.05, 1.1], [0, 1.1]], sides = 20);

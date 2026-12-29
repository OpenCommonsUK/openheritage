use <openheritage-1.scad>

// A bell hung low in a wooden frame beside the porch. The front faces minus y. Every size is read from one photograph.
WIDE = 1.5;
HIGH = 1.35;

material("dark-timber") {
  for (s = [-1, 1]) {
    box([s * WIDE / 2 - 0.05, -0.05, -0.1], [s * WIDE / 2 + 0.05, 0.05, HIGH]);
    box([s * WIDE / 2 - 0.05, -0.4, -0.1], [s * WIDE / 2 + 0.05, 0.4, 0.08]);
  }
  box([-WIDE / 2, -0.05, -0.05], [WIDE / 2, 0.05, 0.1]);
  box([-WIDE / 2, -0.06, HIGH - 0.24], [WIDE / 2, 0.06, HIGH]);
}
material("green-bronze") translate([0, 0, 0.16]) turned([[0, 0.1], [0.5, 0], [0.53, 0.05], [0.42, 0.25], [0.32, 0.5], [0.28, 0.75], [0.2, 0.88], [0.06, 0.92], [0.05, 1.1], [0, 1.1]], sides = 40);

// The words along the top beam, in plain strokes on a grid 2 wide and 4 high
LETTERS = [
  [[[0, 0], [0, 4], [2, 4], [2, 2], [0, 2], [2, 0]]],                                   // R
  [[[1, 0], [1, 4]]],                                                                  // I
  [[[0, 0], [0, 4], [2, 0], [2, 4]]],                                                  // N
  [[[2, 4], [0, 4], [0, 0], [2, 0], [2, 2], [1, 2]]],                                  // G
  [], // a space
  [[[0, 0], [0, 4], [2, 4]], [[0, 2], [1.6, 2]]],                                      // F
  [[[0, 0], [0, 4], [2, 4], [2, 0], [0, 0]]],                                          // O
  [[[0, 0], [0, 4], [2, 4], [2, 2], [0, 2], [2, 0]]],                                  // R
  [],
  [[[0, 0], [0, 4], [2, 4], [2, 2], [0, 2]]],                                          // P
  [[[2, 4], [0, 4], [0, 0], [2, 0]], [[0, 2], [1.6, 2]]],                              // E
  [[[0, 0], [0, 3], [1, 4], [2, 3], [2, 0]], [[0, 1.7], [2, 1.7]]],                    // A
  [[[2, 4], [0, 4], [0, 0], [2, 0]]],                                                  // C
  [[[2, 4], [0, 4], [0, 0], [2, 0]], [[0, 2], [1.6, 2]]],                              // E
];
UNIT = 0.031;
material("weathered-stone") translate([-UNIT * (len(LETTERS) * 3 - 1) / 2, -0.055, HIGH - 0.185]) slab(0.005, 0.012)
  for (i = [0 : len(LETTERS) - 1]) for (stroke = LETTERS[i]) for (k = [0 : len(stroke) - 2]) hull()
    for (p = [stroke[k], stroke[k + 1]]) translate([(i * 3 + p[0]) * UNIT, p[1] * UNIT]) square(0.013, center = true);

use <openheritage-1.scad>

// Every size is a guess. It is known to be a stone cross, and nothing open shows more.
HEIGHT = 3.5;
ARMS = 1.3;       // from tip to tip
ARMS_AT = 2.7;
THICK = 0.24;

material("ashlar") {
  box([-0.9, -0.9, -0.5], [0.9, 0.9, 0.35]);
  box([-0.4, -0.4, 0.3], [0.4, 0.4, 1.2]);
  box([-THICK / 2, -THICK / 2, 1.1], [THICK / 2, THICK / 2, HEIGHT]);
  box([-ARMS / 2, -THICK / 2 + 0.02, ARMS_AT], [ARMS / 2, THICK / 2 - 0.02, ARMS_AT + 0.2]);
}

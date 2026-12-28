use <openheritage-1.scad>

// Two gateways in the garden walls, 68 m apart. The laser survey measured where the walls stop, and the piers are a guess.
WIDE = 0.9;
GATEWAYS = [  // where each pier stands, and the height of its shaft
  [[0, 0, 0], 3.6], [[5.4, 0, 0.03], 3.6],
  [[0, 67.9, 2.32], 3.5], [[5.2, 67.9, 2.18], 3.5],
];

module pier(height) {
  material("brick") box([-WIDE / 2, -WIDE / 2, -1], [WIDE / 2, WIDE / 2, height]);
  material("ashlar") {
    box([-WIDE / 2 - 0.1, -WIDE / 2 - 0.1, height - 0.01], [WIDE / 2 + 0.1, WIDE / 2 + 0.1, height + 0.2]);
    translate([0, 0, height + 0.19]) dome(0.48, 0.45, sides = 16, rings = 4);
  }
}

for (gateway = GATEWAYS) translate(gateway[0]) pier(gateway[1]);

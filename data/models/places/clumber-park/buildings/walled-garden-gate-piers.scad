use <openheritage-1.scad>

// Two gateways in the garden walls, 68 m apart. The laser survey measured where the walls stop. The pair at the north are drawn
// from a photograph: brick with bands of stone, narrower at the top, under a stone cap. The pair at the south are made to match.
WIDE = 1.06;
WIDE_ABOVE = 0.68;       // above the upper band
BANDS = [[1.95, 1.82, 0.05], [1, 0.85, 0.05], [0.44, 0.3, 0.12]];  // from the top of the shaft down to each, and how far it stands out
GATEWAYS = [             // where each pier stands, and the height of its shaft, which is as high as the wall
  [[0, 0, 0], 3.25], [[5.4, 0, 0.03], 3.25],
  [[0, 67.9, 2.32], 2.8], [[5.2, 67.9, 2.18], 2.8],
];

module block(wide, low, high) box([-wide / 2, -wide / 2, low], [wide / 2, wide / 2, high]);

module pier(height) {
  material("brick") {
    block(WIDE, -1, height - 0.4);
    block(WIDE_ABOVE, height - 0.5, height);
  }
  material("weathered-stone") {
    for (band = BANDS) block(WIDE + 2 * band[2], height - band[0], height - band[1]);
    block(WIDE_ABOVE + 0.12, height - 0.01, height + 0.07);
    block(WIDE_ABOVE + 0.24, height + 0.06, height + 0.15);
    turned([[0.42, height + 0.14], [0.37, height + 0.24], [0.29, height + 0.26], [0.27, height + 0.36], [0.2, height + 0.46], [0.09, height + 0.52], [0, height + 0.53]], sides = 16);
  }
}

for (gateway = GATEWAYS) translate(gateway[0]) pier(gateway[1]);

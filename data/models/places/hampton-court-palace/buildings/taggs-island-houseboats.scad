use <openheritage-1.scad>

// Four of the houseboats moored at Tagg's Island, as houses of two storeys on floats.
//
// Metres. x is east and y is north. Zero is on the river. Each boat's place, length, width and height are measured, from its outline
// on OpenStreetMap and the laser survey. The colours, windows and railings are guesses: no photograph shows these four.

WHITE = "white-paint";
WOOD = "cladding";
FLOAT = 0.55;
STOREY = 2.5;

// middle, turn, length, width, top, walls
BOATS = [
  [[-12.4, 36.6], 126.1, 14.1, 6.4, 5.7, WHITE],
  [[-1.8, 20.3], 118.9, 15.3, 7.1, 5.2, WOOD],
  [[9.6, 1], 120.5, 22.3, 8.2, 5.9, WHITE],
  [[7.5, -30.2], 54.7, 19.4, 6.4, 5.7, WOOD],
];

module boat(long, wide, top, walls) {
  half = [long / 2, wide / 2];
  upper = [half.x - 1.8, half.y - 0.7];
  material("dark-timber") box([-half.x, -half.y, -0.5], [half.x, half.y, FLOAT]);
  material(walls) {
    box([-half.x + 0.9, -half.y + 0.5, FLOAT], [half.x - 0.9, half.y - 0.5, FLOAT + STOREY]);
  }
  house([-upper.x, -upper.y], upper, FLOAT + 2 * STOREY - 0.6, top, walls, "slate", overhang = 0.25, base = FLOAT + STOREY - 0.1);
  for (side = [0, 180]) rotate(side) {
    stand([-half.x, -half.y + 0.5], [half.x, -half.y + 0.5])
      for (n = [1:floor(long / 2.6) - 1]) sash(n * 2.6, FLOAT + 0.8, 1.3, 1.3);
    stand([-half.x, -upper.y], [half.x, -upper.y])
      for (n = [1:floor(long / 2.6) - 1]) if (n * 2.6 > 2.6 && n * 2.6 < long - 2.6) sash(n * 2.6, FLOAT + STOREY + 0.5, 1.2, 1.1);
    // The railing round the deck
    material(WHITE) {
      box([-half.x, -half.y, FLOAT + 0.95], [half.x, -half.y + 0.05, FLOAT + 1]);
      for (n = [0:floor(long / 2)]) box([-half.x + n * 2, -half.y, FLOAT], [-half.x + n * 2 + 0.05, -half.y + 0.05, FLOAT + 0.95]);
    }
  }
}

for (b = BOATS) translate(b[0]) rotate(b[1]) boat(b[2], b[3], b[4], b[5]);

// A window, `at` its foot
module sash(x, at, wide, high) translate([x, 0, at]) {
  material("sash-window") slab(0.02, 0.03) translate([-wide / 2, 0]) square([wide, high]);
  material("white-paint") slab(0.02, 0.06) difference() {
    translate([-wide / 2, 0]) square([wide, high]);
    translate([-wide / 2 + 0.07, 0.07]) square([wide - 0.14, high - 0.14]);
  }
}

use <openheritage-1.scad>

// Bowland House, a block of 14 floors behind the church. x runs to the north and y to the west. The two halves and the
// machine room on the roof are measured from the 2018 laser survey. The fronts are from photographs of 2008 and 2019, which
// show the south and the east. The north and the west repeat them.

FLOORS = 14;
TOP = 37.9;
STOREY = 2.62;
A = [[-7.0, -10.7], [6.5, 5.6]];      // the south-eastern half, [x, y]
B = [[0.7, -1.5], [14.3, 15.3]];    // the north-western half

module block(a, b) {
  material("yellow-brick") box([a[0], a[1], -1], [b[0], b[1], TOP - 1.2]);
  material("concrete") {
    box([a[0] - 0.12, a[1] - 0.12, TOP - 1.3], [b[0] + 0.12, b[1] + 0.12, TOP]);
    for (i = [1 : FLOORS - 1]) box([a[0] - 0.05, a[1] - 0.05, i * STOREY - 0.15], [b[0] + 0.05, b[1] + 0.05, i * STOREY + 0.15]);
  }
}

// One front with windows and balconies, along x from 0. `bays` are [middle, width, balcony or not]
module balconies(bays) for (i = [0 : FLOORS - 1], b = bays) translate([b[0], 0, i * STOREY + 0.2])
  if (b[2]) {
    material("shadow") box([-b[1] / 2, -0.03, 0.9], [b[1] / 2, 0.1, 2.25]);
    material("yellow-paint") box([-b[1] / 2, -0.12, 0], [b[1] / 2, 0.1, 1.0]);
  } else material("wide-window") box([-b[1] / 2, -0.05, 0.85], [b[1] / 2, 0.1, 2.2]);

// One dark end, with four narrow windows on each floor
module dark_end(long) {
  material("black-boards") for (i = [0 : FLOORS - 1]) box([0, -0.04, i * STOREY + 0.15], [long, 0.1, (i + 1) * STOREY - 0.15]);
  for (i = [0 : FLOORS - 1], x = [0.27, 0.45, 0.62, 0.79]) material("window-glass")
    translate([x * long, 0, i * STOREY + 0.95]) box([-0.4, -0.09, 0], [0.4, 0.1, 1.25]);
}

block(A[0], A[1]);
block(B[0], B[1]);
material("brick") {
  box([-0.2, -0.4, TOP - 0.1], [5.4, 6, 41.2]);
  box([1.6, 5, TOP - 0.1], [8.8, 9.6, 41.2]);
}

SIX = [[1.8, 3.1, false], [4.7, 2.1, true], [7.4, 2.8, false], [10.5, 3.0, true], [14.2, 3.3, false]];
stand([A[0][0], A[1][1]], [A[0][0], A[0][1]]) mirror([1, 0, 0]) translate([-16.3, 0, 0]) balconies(SIX);
stand([B[0][0], B[1][1]], [B[0][0], A[1][1]]) balconies([[3.2, 3.4, false], [7.6, 2.4, true]]);
stand([B[1][0], B[0][1]], [B[1][0], B[1][1]]) balconies(SIX);
stand([A[1][0], A[0][1]], [A[1][0], B[0][1]]) balconies([[3.2, 3.4, false], [7.6, 2.4, true]]);
// the short returns where the halves step past each other
stand([A[0][0] + 7.7, A[1][1]], [A[0][0], A[1][1]]) dark_sheet(7.7);
stand([B[0][0] + 5.8, B[0][1]], [B[1][0], B[0][1]]) dark_sheet(7.8);
stand(A[0], [A[1][0], A[0][1]]) dark_end(13.5);
stand([B[1][0], B[1][1]], [B[0][0], B[1][1]]) dark_end(13.6);
module dark_sheet(long) material("black-boards") for (i = [0 : FLOORS - 1]) box([0, -0.04, i * STOREY + 0.15], [long, 0.1, (i + 1) * STOREY - 0.15]);

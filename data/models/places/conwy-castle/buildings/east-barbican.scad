use <openheritage-1.scad>
// The east barbican of Conwy Castle, a terrace above the river that has been a garden, behind a low wall with three small
// round turrets. x is east and y north, in metres from 278432, 377463 on the National Grid. Heights are metres above sea
// level, and the last line takes 21 from them. Positions and heights are measured from the laser survey of 2021.

STONE = "rubble";

LINE = [[-1.6, -13.4], [3.4, -10.8], [7.4, -8.8], [8.2, -4], [6.9, 3], [5.5, 6], [1.6, 8.3], [-1, 12], [-4, 14.6], [-6.8, 13]];
TURRETS = [[8.6, -6.6], [5, 5.6], [-3.8, 14.2]];

function ring(at, r, n = 24) = [for (i = [0 : n - 1]) at + r * [cos(i * 360 / n), sin(i * 360 / n)]];

translate([0, 0, -21]) material(STONE) {
  difference() {
    union() {
      battlements(LINE, 0.8, 7, 21.8, 22, 200, 0.5, cap = 0.1);
      for (t = TURRETS) translate([0, 0, 7]) linear_extrude(15.9) polygon(ring(t, 2.5));
    }
    for (t = TURRETS) translate([0, 0, 22.5]) linear_extrude(9) polygon(ring(t, 1.8));
  }
}

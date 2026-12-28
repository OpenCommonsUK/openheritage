use <openheritage-1.scad>
// x runs along the chapel, towards the east, and y towards the north. Heights are above 100 m. The ground is at 4.5 at the
// west end and 0.8 at the east end.

W = -16.4;
E = 17.9;
S = -5.4;
N = 6.9;
EAVES = 9.1;
RIDGE = 15.9;
MIDDLE = 0.75;

module along_x(from, to) translate([from, 0, 0]) rotate([90, 0, 90]) linear_extrude(to - from) children();

material("ashlar") {
  box([W, S, -1], [E, N, EAVES]);
  for (x = [W, E - 0.7]) along_x(x, x + 0.7)
    polygon([[S, EAVES - 0.1], [S, EAVES + 0.6], [MIDDLE - 0.4, RIDGE + 0.6], [MIDDLE + 0.4, RIDGE + 0.6], [N, EAVES + 0.6], [N, EAVES - 0.1]]);
  box([W - 0.1, S - 0.25, EAVES - 0.45], [E + 0.1, S + 0.1, EAVES]);
}
material("slate") along_x(W + 0.7, E - 0.7) polygon([[S - 0.2, EAVES], [S - 0.2, EAVES + 0.15], [MIDDLE, RIDGE + 0.1], [N + 0.2, EAVES + 0.15],
  [N + 0.2, EAVES]]);

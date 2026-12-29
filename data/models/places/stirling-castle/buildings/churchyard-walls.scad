use <openheritage-1.scad>
// The walls that hold up the churchyard, whose ground is up to 5 m higher than the paths outside it. x is east and y north, from
// 279160, 693725 on the National Grid, and heights are above 67.5 m. Where they run, their feet and the ground behind them are from
// the laser survey. Each point is east, north, foot and top.
CEMETERY = [[-22, -20, 3.2, 8.8], [-17, -26, 1.8, 9.2], [-15.5, -33.5, 0.8, 8.3], [-10, -33, 1.4, 8.6],
  [-6, -37, 2.1, 8.4], [-3, -39.3, 2.6, 7.9], [0, -40.5, 3.2, 7.9], [1.2, -38, 3.5, 7.9],
  [4, -35, 4.3, 7.9], [8, -32.8, 4.5, 7.5], [10, -27, 4.8, 7.2]];
NORTH = [[20, -6, 3.5, 6.1], [20, 1, 3.3, 6.7], [36, 0.5, 2.9, 5.4], [44, 3, 3.0, 5.1]];
THICK = 0.6;
module wall(line) for (i = [0 : len(line) - 2]) {
  material("whinstone") hull() for (p = [line[i], line[i + 1]]) translate([p[0], p[1], p[2] - 1]) cylinder(r = THICK / 2, h = p[3] - p[2] + 1, $fn = 8);
  material("dark-stone") hull() for (p = [line[i], line[i + 1]]) translate([p[0], p[1], p[3] - 0.05]) cylinder(r = THICK / 2 + 0.07, h = 0.16, $fn = 8);
}
wall(CEMETERY);
wall(NORTH);

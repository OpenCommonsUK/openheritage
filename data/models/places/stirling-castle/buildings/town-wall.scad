use <openheritage-1.scad>
// The town wall from Cowane's Hospital to the south-east. x is east and y is north, from 279200, 693620 on the National Grid, and
// heights are above 66 m. Every point has its place, the ground outside it less 0.8 m, and the top of the wall, all read off
// the laser survey. The ground inside is nearly as high as the wall.

WALL = [[-26.0, 48.5, 3.3, 8.0], [-25.7, 44.0, 1.4, 8.0], [-24.5, 41.0, 1.1, 8.1], [-23.6, 39.4, 1.1, 8.2], [-19.8, 33.1, 1.0, 6.6], [-15.7, 27.3, 0.9, 6.6], [-12.3, 20.9, 0.8, 6.2], [-8.5, 14.8, 0.7, 6.3], [-6.5, 11.1, 0.5, 6.6], [-2.6, 4.9, 0.4, 6.4], [0.7, -1.4, -0.0, 6.4], [4.3, -7.9, -0.5, 6.5], [8.2, -13.6, -1.1, 6.5], [11.7, -19.6, -1.9, 6.6], [15.1, -25.7, -2.9, 6.5], [18.5, -31.8, -4.0, 6.6], [22.8, -37.4, -4.7, 6.5], [26.2, -43.6, -5.4, 6.6], [29.7, -49.7, -6.2, 6.3], [32.5, -53.8, -6.5, 2.5], [34.2, -54.9, -6.6, 1.6], [40.2, -58.6, -7.0, 1.4], [43.7, -59.4, -7.2, 0.0], [45.1, -60.9, -7.4, -0.9], [51.7, -63.5, -8.0, -1.7], [57.0, -66.3, -8.5, -2.0]];
THICK = 0.9;  // as the survey shows it at the top. The official record says that it is about 1.8 m thick

module post(p, wide, from, to) translate([p[0], p[1], from]) cylinder(d = wide, h = to - from, $fn = 8);
for (i = [0 : len(WALL) - 2]) {
  material("whinstone") hull() for (p = [WALL[i], WALL[i + 1]]) post(p, THICK, p[2], p[3] - 0.15);
  material("dark-stone") hull() for (p = [WALL[i], WALL[i + 1]]) post(p, THICK + 0.12, p[3] - 0.15, p[3]);
}

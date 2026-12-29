use <openheritage-1.scad>
// The wall along the south side of the esplanade, which holds its ground up. x is east and y north, from 279134, 693892 on the
// National Grid, and heights are above 80 m. A point is [x, y, top], and the top is 0.75 m above the esplanade, as in the laser survey.
LINE = [[-52.42, 54.46, 9.36], [-36.46, 47.57, 7.25], [-33.78, 44.56, 6.97], [-31.31, 41.72, 6.72], [-28.84, 38.89, 6.47], [-26.38, 36.06, 6.25], [-23.91, 33.23, 6.02], [-21.45, 30.4, 5.81], [-18.98, 27.57, 5.6], [-16.52, 24.74, 5.4], [-14.05, 21.91, 5.2], [-11.53, 19.01, 4.92], [-5.26, 9.58, 4.47], [1.01, 0.16, 3.97], [7.26, -9.25, 3.48], [13.44, -18.56, 2.91], [28.65, -32.97, 2.25], [33.68, -35.49, 1.81], [38.89, -38.12, 1.55], [44.09, -40.75, 1.27], [48.89, -44.18, 0.97]];
DEEP = 5.5;

material("whinstone") for (i = [0 : len(LINE) - 2]) {
  a = LINE[i];
  b = LINE[i + 1];
  // The first length goes up to meet the outer defences
  top = i == 0 ? [a[2], a[2]] : [a[2], b[2]];
  long = norm([b[0] - a[0], b[1] - a[1]]);
  stand([a[0], a[1]], [b[0], b[1]]) slab(0.45)
    polygon([[-0.05, top[0] - DEEP], [long + 0.05, top[1] - DEEP], [long + 0.05, top[1]], [-0.05, top[0]]]);
}

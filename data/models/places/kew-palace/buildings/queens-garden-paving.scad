// The paving of the Queen's Garden. Lengths are in metres. Zero is the Venetian well head in the middle of the parterre, 5.0 m above
// sea level, and y runs away from the palace. The edges of the beds and the line of the walks are OpenStreetMap's, and the heights
// are from the laser survey of 2021. Which stone lies where is from photographs. The size and place of single stones is not.

use <openheritage-1.scad>

LEVEL = 0.1;       // the top of the parterre's paving, just above the highest ground in it
SUNKEN = 0.02;     // and of the sunken garden's
BEDS = [
  [[-7.61, -12.37], [-7.62, -17.83], [-1.32, -17.86], [-1.31, -14.97], [-6.1, -14.95], [-6.08, -12.37]],
  [[7.37, -12.43], [7.36, -17.89], [1.05, -17.86], [1.06, -14.98], [5.84, -15], [5.85, -12.42]],
  [[-3.88, -9.48], [3.53, -9.5], [3.53, -12.65], [-3.88, -12.62]],
  [[-7.5, -1.05], [-7.61, -9.81], [-5.78, -9.84], [-5.74, -7.35], [-0.82, -7.42], [-0.76, -3.74], [-2.5, -2.88], [-3.48, -1.11]],
  [[7.74, -1.23], [7.62, -9.99], [5.78, -9.96], [5.81, -7.47], [0.89, -7.39], [0.94, -3.71], [2.7, -2.91], [3.72, -1.17]],
  [[7.86, 1.18], [7.98, 9.93], [6.14, 9.96], [6.1, 7.47], [1.18, 7.55], [1.13, 3.87], [2.87, 3.01], [3.84, 1.24]],
  [[-7.6, 1.4], [-7.49, 10.17], [-5.64, 10.14], [-5.68, 7.64], [-0.76, 7.56], [-0.8, 3.88], [-2.56, 3.08], [-3.59, 1.34]],
  [[-7.56, 12.3], [-7.59, 16.1], [-6.1, 19.36], [-3.26, 21.72], [-0.16, 22.76], [2.91, 22.27], [6.12, 20.05], [7.48, 17.72], [7.94, 15.26], [7.93, 12.32], [5.91, 12.29], [5.94, 14.86], [3.73, 14.97], [3.5, 16.44], [2.53, 17.67], [1.19, 18.49], [-0.33, 18.51], [-1.35, 18.16], [-2.45, 17.37], [-3.27, 15.98], [-3.43, 15.11], [-5.62, 15.09], [-5.76, 12.33]]
];
ROUND = [[-12.05, 12.53], [-11.7, 17.62], [-10.27, 20.65], [-8.08, 23.35], [-5.26, 25.67], [-2.18, 26.82], [1.13, 27.15], [5.19, 26.12], [8.61, 23.49], [10.87, 20.66], [12.13, 17], [12.14, 12.36]];
// The walk up the mount: [x, y, height]
WALK = [[16.2, 11.2, -0.05], [16.09, 11.98, -0.01], [15.99, 12.75, 0.07], [15.93, 13.53, 0.15], [16.1, 14.29, 0.24], [16.28, 15.05, 0.41], [16.58, 15.73, 0.69], [17.22, 16.18, 0.84], [17.86, 16.63, 0.97], [18.51, 17.06, 1.26], [19.2, 17.43, 1.13], [19.56, 17.87, 1.11], [19.06, 18.47, 1.26], [18.5, 19.0, 1.41], [17.8, 19.35, 1.52], [17.1, 19.7, 1.6], [16.4, 20.05, 1.68], [15.84, 20.59, 1.91], [15.31, 21.17, 2.01], [14.78, 21.74, 2.01], [14.24, 22.31, 1.94], [13.71, 22.89, 1.96], [13.57, 23.66, 2.13], [13.44, 24.43, 2.24], [13.3, 25.2, 2.23], [13.25, 25.97, 2.2], [13.48, 26.71, 2.3], [13.71, 27.46, 2.34], [13.99, 28.17, 2.35], [14.61, 28.66, 2.5], [15.22, 29.14, 2.37], [15.85, 29.6, 2.26], [16.63, 29.6, 2.37], [17.41, 29.6, 2.45], [18.16, 29.41, 2.52], [18.88, 29.1, 2.59], [19.6, 28.8, 2.66]];

module ground() difference() {
  polygon(concat([[12, -25], [-12.2, -25]], ROUND));
  for (b = BEDS) offset(delta = -0.1) polygon(b);
}
// Flags lie round the pool and across the walks beside it, and pebbles everywhere else
module flags() {
  translate([-6.4, 8.1]) square([12.5, 6.8]);
  translate([-12, 10.3]) square([24, 1.9]);
  translate([-2, -21]) square([4, 3]);
}
part("parterre") {
  material("pebbles") translate([0, 0, LEVEL - 0.25]) linear_extrude(0.25) difference() { ground(); flags(); translate([-3.9, 9.9]) square([7.5, 3.2]); }
  material("worn-flags") translate([0, 0, LEVEL - 0.25]) linear_extrude(0.255) difference() { intersection() { ground(); flags(); } translate([-3.9, 9.9]) square([7.5, 3.2]); }
}
// The pebbles rise to the foot of the tall west hedge and round behind the pool, as the ground does
module post(p, z) translate([p[0], p[1], LEVEL - 0.05]) cylinder(d = 0.02, h = z, $fn = 4);
part("parterre") material("pebbles") {
  hull() for (y = [-24.5, 12.5]) { post([-9.9, y], 0.05); post([-10.7, y], 0.3); post([-12.1, y], 0.6); }
  for (i = [0 : 3]) hull() for (p = [ROUND[i], ROUND[i + 1]]) { post([p[0] * 0.86, 12 + (p[1] - 12) * 0.88], 0.05); post(p, 0.5); }
}
// Brick steps up through the west hedge to the walk beside the sunken garden
part("parterre") for (i = [0 : 3]) material("brown-brick") box([-13, 10.5, -0.3], [-10.9 - i * 0.36, 12, LEVEL + (i + 1) * 0.145]);

// The sunken garden has a path along each side, one at each end and one across the middle
part("sunken-garden") translate([-1.3, -34.55, SUNKEN - 0.2]) material("worn-flags") {
  box([-22.9, 17.2, -0.1], [-21.3, 43.5, 0.16]);
  box([-18.1, 17.2, 0], [-16.65, 43.5, 0.2]);
  for (y = [[17.2, 18.7], [29.7, 31.2], [42, 43.5]]) box([-22.9, y[0], 0], [-16.65, y[1], 0.2]);
}
part("statue-walks") material("worn-flags") {
  // the end of the hornbeam walk, round the satyr
  translate([0, 0, -0.2]) linear_extrude(0.27) polygon([[13.4, 5.5], [22.1, 5.5], [22.1, 12.8], [17.1, 12.8], [17.1, 11.5], [13.4, 11.5]]);
  box([15.2, -20.8, -0.2], [16.9, 9, 0.12]);
  // through the archway to the armillary sphere
  box([14.5, -23.5, -0.2], [25.8, -19.9, 0.27]);
  translate([29.1, -21.85, -0.2]) cylinder(r = 3.7, h = 0.36, $fn = 40);
}
// The path at the foot of the palace's entrance front, and the walk to its door between the box beds
part("front-walk") material("worn-flags") {
  hull() { box([-11.2, -46.3, 0.9], [11, -46.2, 1.17]); box([-11.2, -42.9, 0.9], [11, -42.8, 1.44]); }
  box([-1.65, -58.4, 0.9], [1.45, -46.2, 1.18]);
}
part("mount-walk") material("brown-setts") for (i = [0 : len(WALK) - 2]) hull() for (p = [WALK[i], WALK[i + 1]]) translate([p[0], p[1], p[2] - 0.3]) cylinder(r = 0.6, h = 0.3, $fn = 12);
// The top of the mount is laid with setts round the gazebo, and the walk under the laburnum arch is gravel
part("mount-walk") material("brown-setts") translate([0, 0, 2.3]) linear_extrude(0.38) polygon([[20.8, 28.7], [19, 28.4], [17.2, 27.9], [16.1, 26.4], [15.9, 25.1], [16.3, 23.9], [17.7, 23], [19.3, 22.7], [22.2, 22.8], [25.4, 24.6], [25, 26.6], [23.4, 28.2]]);
part("sunken-garden") material("buff-gravel") translate([-1.3, -34.55, 0.3]) { box([-28, 12.1, 0], [-14.2, 15.1, 0.42]); box([-28, 12.1, 0], [-24.9, 47.4, 0.42]); box([-28, 44.6, 0], [-13.5, 47.4, 0.42]); }

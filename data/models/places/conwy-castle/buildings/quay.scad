use <openheritage-1.scad>
// The quay wall. x is east and y is north, in metres from the middle of the quay, and zero is the top of the quay. The line is
// from OpenStreetMap and the height from the laser survey of 2021. It goes down below the mud, to 1.8 m below sea level.

WALL = [[-77.4, 79.3], [-60.0, 62.0], [-59.8, 58.5], [-62.4, 53.6], [-54.1, 45.9], [-47.0, 52.5], [46.7, -52.8], [60.0, -57.1], [57.5, -64.7], [42.2, -59.7], [-47.5, 41.1], [-54.1, 35.0], [-72.3, 51.9], [-68.5, 59.2], [-83.0, 73.6]];
EDGE = [[-77.4, 79.3], [-60.0, 62.0], [-59.8, 58.5], [-62.4, 53.6], [-54.1, 45.9], [-47.0, 52.5], [46.7, -52.8], [60.0, -57.1], [59.8, -57.8], [46.3, -53.4], [-47.0, 51.5], [-54.1, 44.9], [-63.3, 53.5], [-60.5, 58.7], [-60.7, 61.7], [-77.9, 78.8]];
BACK = [[56.2, -69.0], [39.6, -63.6], [-47.8, 34.6], [-54.1, 28.8], [-77.9, 51.0], [-74.0, 58.3], [-86.2, 70.4], [-77.4, 79.3], [-83.0, 73.6], [-68.5, 59.2], [-72.3, 51.9], [-54.1, 35.0], [-47.5, 41.1], [42.2, -59.7], [57.5, -64.7], [60.0, -57.1]];

material("rubble") translate([0, 0, -6.8]) linear_extrude(6.78) polygon(WALL);
material("worn-tarmac") translate([0, 0, -0.03]) linear_extrude(0.07) polygon(WALL);
// The quay rises a little towards the street
material("worn-tarmac") translate([0, 0, -0.4]) linear_extrude(0.52) polygon(BACK);
material("weathered-sandstone") translate([0, 0, -0.35]) linear_extrude(0.45) polygon(EDGE);
// A low wall of pale blocks between the walk along the edge and the road
material("concrete") for (l = [[[46, -61], [10, -20]], [[10, -20], [-15, 9]], [[-15, 9], [-46, 45]]]) hull() for (p = l) translate([p[0], p[1], -0.2]) cylinder(r = 0.24, h = 0.85, $fn = 8);
material("paving") for (l = [[[46, -61], [10, -20]], [[10, -20], [-15, 9]], [[-15, 9], [-46, 45]]]) hull() for (p = l) translate([p[0], p[1], 0.65]) cylinder(r = 0.28, h = 0.08, $fn = 8);
// Old iron posts for ropes, about where they are
material("black-iron") for (p = [[-7, 5.5], [8, -11.4], [22, -27.2], [36, -43]]) translate([p[0], p[1], 0]) {
  cylinder(r = 0.16, h = 0.6, $fn = 14);
  translate([0, 0, 0.6]) sphere(r = 0.2, $fn = 14);
}

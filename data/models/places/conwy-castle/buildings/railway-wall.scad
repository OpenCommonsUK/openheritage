use <openheritage-1.scad>
// The wall that holds the railway up above the shore, south of Conwy Castle. x is east and y north, in metres from 278370, 377405
// on the National Grid. Heights are metres above sea level, and the last line takes 7 from them. The line, the heights and the
// two round turrets are measured from the laser survey of 2021, and the turrets are in a photograph from the air.

WEST = [[-59.8, -11.7], [-42, -8.9], [-30, -7.2], [-18, -5.3], [-6, -3.4], [6, -1.8]];
EAST = [[6, -1.8], [18, 0.2], [29, 4], [40, 9], [51.4, 14.4], [57, 18], [64, 21.6]];

// `track` is the height of the ground behind the wall, and `top` that of its parapet
module wall(line, track, top) material("granite") {
  battlements(line, 3.2, 0, track, track + 0.05, 200, 0.5, cap = 0);
  battlements(line, 0.6, track - 0.1, top - 0.05, top, 200, 0.5, cap = 0.1);
}

module turret(at, top) material("granite") translate([at[0], at[1], 0]) {
  cylinder(r = 1.4, h = top - 1, $fn = 20);
  translate([0, 0, top - 1.5]) cylinder(r1 = 1.4, r2 = 1.7, h = 0.4, $fn = 20);
  translate([0, 0, top - 1.1]) cylinder(r = 1.7, h = 1.1, $fn = 20);
}

translate([0, 0, -7]) {
  wall(WEST, 11.3, 12.6);
  wall(EAST, 10.7, 11.5);
  turret([52.6, 12.8], 12);
  turret([24.8, 0.6], 14.4);
}

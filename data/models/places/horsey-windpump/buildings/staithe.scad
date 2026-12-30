// Staithe: the timber edging of the water and its white posts. x is east, y north, zero as for the windpump (ele 0.8).

use <openheritage-1.scad>

WATER = -1.14;
TOP = -0.18;  // just over the bank, so that the edging shows above the ground as the map draws it
// the water's edge (OpenStreetMap), each bank from the mill northwards
EAST = [[-4.6, 7.9], [-9.6, 31.4], [-13.7, 49.6], [-17, 66], [-21.7, 80.3], [-27, 89.9], [-41.3, 99], [-93, 93.4]];
WEST = [[-10.7, 6], [-29.6, 75.2], [-31, 79.9], [-34.1, 84.3], [-37.6, 87.8], [-41.8, 90], [-45.5, 89.9]];

// a number from 0 to 1 that is always the same for the same k, so that posts and pales are uneven
function odd(k) = let(v = sin(k * 7919.3) * 437.5) v - floor(v);

module bank(line, inland) for (i = [0 : len(line) - 2]) {
  a = line[i];
  b = line[i + 1];
  d = b - a;
  length = norm(d);
  turn = atan2(d[1], d[0]);
  translate([a[0], a[1], 0]) rotate([0, 0, turn]) {
    material("dark-timber") translate([-0.05, -0.08, -2.2]) cube([length + 0.1, 0.16, TOP + 2.14]);
    material("silvered-timber") translate([-0.07, -0.09, TOP - 0.09]) cube([length + 0.14, 0.18, 0.1]);
    for (j = [0 : floor((length - 2) / 4)]) {
      k = i * 37 + j + inland * 11 + 50;
      translate([1.5 + j * 4 + odd(k) - 0.5, inland * 0.5, -1.3]) rotate([odd(k + 1) * 10 - 5, odd(k + 2) * 10 - 5, odd(k) * 90])
        material("fresh-white-paint") translate([-0.06, -0.06, 0]) cube([0.12, 0.13, 1.55 + odd(k + 3) * 0.14]);
    }
  }
}

// An upright fence of split palings on two wires, its posts driven in unevenly. `foot` is below the ground.
module paling(line, ground = -0.25, high = 1.2, space = 0.19, foot = -0.9) for (i = [0 : len(line) - 2]) {
  a = line[i];
  d = line[i + 1] - a;
  length = norm(d);
  translate([a[0], a[1], 0]) rotate(atan2(d[1], d[0])) material("silvered-timber") {
    for (j = [0 : floor(length / space) - 1]) let(k = i * 500 + j)
      translate([j * space, odd(k) * 0.03, foot]) rotate([0, odd(k + 1) * 4 - 2, odd(k + 2) * 40 - 20])
        cube([0.06, 0.025, ground + high - foot + odd(k + 3) * 0.16 - 0.08]);
    for (z = [0.35, 0.95]) translate([0, -0.02, ground + z]) cube([length, 0.02, 0.025]);
  }
}

bank(EAST, -1);
bank(WEST, 1);
bank([WEST[0], EAST[0]], -1);
// about 3.5 m from the water, on the far side of the west bank's path (photograph commons-193687226)
paling([[-14.3, 6], [-20.9, 30], [-27.2, 53], [-33.2, 75]]);

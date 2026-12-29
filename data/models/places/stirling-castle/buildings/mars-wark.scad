use <openheritage-1.scad>
// What stands of the front of the Earl of Mar's house. x points out to the street, y runs along the front, towards the
// north. Heights are above 65 m. The street is at 1.2 to 2 and the ground behind at 5.4. Walls are from the laser survey, and
// openings and carving from commons-73263529, seen from the street, and commons-140492012, from behind.

STREET = 1.4;  // at the towers
function street(y) = 1.35 + 0.045 * max(0, y + 1);  // the street climbs to the north
BACK = 5.4;
TOP = 10.8;
TOWERS = [[9, 1.1], [8.8, -5.6]];
GATE = -2.25;
STONE = "mixed-stone";
DOORS = [-13.2, -9.7, 4.3, 7.4, 10.7];      // along the street
BARRED = [-12, -8.4, 5.5, 8.6, 12];
UPPER = [5.3, 8.3, 11.4];                    // windows open to the sky

// The broken top of a wall, stone by stone
function ragged(from, to, top) = [for (i = [0 : floor((to - from) / 0.55)], s = [0, 1]) [min(to, from + (i + s) * 0.55), top + 0.17 * sin(i * 137) + 0.12 * sin(i * 61)]];

// Here x is the place along the street, and minus y points out to it
module front() stand([8.4, 0], [8.4, 1]) children();
module tower(t) translate([t[0], t[1], 0]) children();
module face(t) stand([t[0] + 1.75, t[1]], [t[0] + 1.75, t[1] + 1]) children();

material(STONE) {
  difference() {
    union() {
      // The vaults, whose tops are the ground behind
      box([-1, 3.5, -1], [7, 14.6, BACK]);
      box([2.8, -1, -1], [7, 3.6, BACK]);
      box([2, -14.8, -1], [8.2, -6, BACK]);
      box([6.9, -7.4, -1], [8.4, 14.6, TOP - 0.4]);
      // The broken wall that steps down to the south, and the uneven top of the rest
      translate([8.4, 0, 0]) rotate([90, 0, 90]) translate([0, 0, -1.2]) linear_extrude(1.2) polygon([[-11.2, 5], [-11.2, 6], [-10.6, 6.1], [-10.5, 6.8],
        [-10, 6.9], [-9.9, 7.6], [-9.3, 7.7], [-9.2, 9], [-8.4, 9.1], [-8.3, 9.7], [-7, 9.8], [-7, 5]]);
      translate([8.4, 0, 0]) rotate([90, 0, 90]) translate([0, 0, -1.2]) linear_extrude(1.2) polygon(concat([[2.6, 10]], ragged(2.6, 14.5, TOP), [[14.5, 10]]));
      translate([8.4, 0, 0]) rotate([90, 0, 90]) translate([0, 0, -1.2]) linear_extrude(1.2) polygon(concat([[-7, 10]], ragged(-7, 2.6, TOP - 0.35), [[2.6, 10]]));
      for (t = TOWERS) tower(t) difference() {
        translate([0, 0, -1]) rotate(22.5) cylinder(r = 1.88, h = TOP + 1, $fn = 8);
        // Stones that have fallen from the top
        for (a = [10, 95, 170, 250, 310]) rotate(a) translate([1.75, 0, TOP]) cube([0.9, 0.8 + a % 7 * 0.12, 0.4 + a % 3 * 0.3], center = true);
      }
    }
    // The way through between the towers
    front() translate([GATE, 7, STREET - 0.4]) slab(8, 9) arch("round", 2.1, 3.9);
    front() for (y = DOORS) translate([y, 0, street(y) - 0.1]) slab(0.4, 1) arch("flat", 0.95, 1.9);
    front() for (y = BARRED) translate([y, 0, street(y) + 0.95]) slab(0.4, 1) arch("flat", 0.8, 0.95);
    front() for (y = concat(UPPER, [GATE])) {
      translate([y, 0.1, 6.35]) slab(3, 1) arch("flat", 1.05, 1.6);
      translate([y, 3, 6]) slab(1, 2.2) arch("round", 1.9, 2.6);  // wider on the inside
    }
    front() translate([-8.6, 0, 6.3]) slab(3, 1) arch("flat", 0.75, 1.5);
    // Openings in the towers
    for (t = TOWERS) {
      face(t) translate([0, 0, STREET - 0.1]) slab(0.35, 1) arch("flat", 1.1, 2.1);
      face(t) translate([0, 0, 7.4]) slab(0.15, 1) arch("flat", 0.8, 1);
    }
    face(TOWERS[1]) for (z = [5.95, 8.75]) translate([0, 0, z]) slab(0.6, 1) arch("flat", 0.85, z > 7 ? 0.7 : 1);
    face(TOWERS[0]) translate([0, 0, 4.4]) rotate([90, 0, 0]) cylinder(r = 0.27, h = 1.4, center = true, $fn = 14);
  }
  // String-courses
  for (z = [5.55, 8.6, TOP - 0.5]) {
    if (z < 8) box([8.3, -11.2, z], [8.56, 14.65, z + 0.2]);
    else box([8.3, 2.5, z], [8.5, 14.6, z + 0.14]);
    for (t = TOWERS) tower(t) translate([0, 0, z]) rotate(22.5) cylinder(r = 2, h = 0.18, $fn = 8);
  }
  // Mouldings over the doors, and frames round the windows
  front() {
    for (y = DOORS) translate([y, 0, street(y)]) {
      box([-0.68, -0.2, 1.85], [0.68, 0.1, 2.03]);
      for (s = [-1, 1]) box([s * 0.56 - 0.08, -0.07, -0.5], [s * 0.56 + 0.08, 0.1, 1.9]);
    }
    for (y = BARRED) translate([y, 0, street(y)]) {
      box([-0.6, -0.13, 0.8], [0.6, 0.1, 0.95]);
      box([-0.6, -0.1, 1.9], [0.6, 0.1, 2.02]);
      for (s = [-1, 1]) translate([s * 0.5, 0, 0.95]) cylinder(r = 0.09, h = 0.95, $fn = 8);
    }
    for (y = concat(UPPER, [GATE])) translate([y, 0, 0]) {
      for (s = [-1, 1]) translate([s * 0.64, 0, 6.3]) cylinder(r = 0.1, h = 1.75, $fn = 8);
      box([-0.85, -0.18, 8], [0.85, 0.1, 8.2]);
      box([-0.8, -0.15, 6.15], [0.8, 0.1, 6.33]);
    }
    // Stubs that once carried statues, and empty places for carving between the windows
    for (y = [3.4, 6.8, 9.9, 13]) translate([y, 0, 0]) {
      box([-0.15, -0.6, 6.9], [0.15, 0.1, 7.2]);
      slab(0.05, 0.14) difference() {
        translate([0, 7.4]) arch("flat", 0.95, 1.1);
        translate([0, 7.55]) arch("flat", 0.7, 0.8);
      }
    }
    // The gate, with a pointed moulding over its arch
    translate([GATE, 0, 0]) {
      slab(0.1, 0.2) difference() {
        translate([0, STREET - 0.3]) arch("round", 2.9, 4.2);
        translate([0, STREET - 0.5]) arch("round", 2.1, 4);
      }
      slab(0.1, 0.24) polygon([[-1.45, 4.55], [0, 5.55], [1.45, 4.55], [1.45, 4.75], [0, 5.8], [-1.45, 4.75]]);
    }
  }
  for (t = TOWERS) face(t) {
    box([-0.75, -0.16, STREET + 2.05], [0.75, 0.2, STREET + 2.5]);
    box([-0.82, -0.24, STREET + 2.45], [0.82, 0.2, STREET + 2.58]);
    slab(0.1, 0.12) difference() {
      translate([0, 7.25]) arch("flat", 1.1, 1.3);
      translate([0, 7.4]) arch("flat", 0.85, 1);
    }
    slab(0.1, 0.03) translate([0, 7.55]) polygon([[-0.25, 0.7], [0.25, 0.7], [0.25, 0.25], [0, 0], [-0.25, 0.25]]);
    for (s = [-1, 1]) translate([s * 0.95, 0.15, 0]) box([-0.13, -0.6, 9.55], [0.13, 0.1, 9.8]);
  }
}
// The way in, and the ground in front of the walls
material("setts") {
  hull() {
    box([8.3, -6, -1], [8.4, -1, 1.45]);
    box([1.5, -6, -1], [1.6, -1, 1.95]);
  }
}
// Grass has grown over the vaults
material("rough-turf") {
  box([-0.7, 3.7, BACK - 0.05], [6.9, 14.4, BACK + 0.1]);
  box([2.9, -0.7, BACK - 0.05], [6.9, 3.8, BACK + 0.1]);
  box([2.2, -14.4, BACK - 0.05], [7.2, -6.3, BACK + 0.1]);
}
material("timber") {
  front() for (y = DOORS) translate([y, 0.3, street(y) - 0.1]) slab(0.06) arch("flat", 0.95, 1.9);
  for (t = TOWERS) face(t) translate([0, 0.25, STREET - 0.1]) slab(0.06) arch("flat", 1.1, 2.1);
}
material("shadow") {
  front() for (y = BARRED) translate([y, 0.3, street(y) + 0.95]) slab(0.06) arch("flat", 0.8, 0.95);
  face(TOWERS[1]) for (z = [5.95, 8.75]) translate([0, 0.5, z]) slab(0.06) arch("flat", 0.85, z > 7 ? 0.7 : 1);
  face(TOWERS[0]) translate([0, 0.5, 4.4]) rotate([90, 0, 0]) cylinder(r = 0.27, h = 0.05, $fn = 14);
}
material("black-iron") {
  front() for (y = BARRED) translate([y, 0.1, street(y)]) for (i = [-2 : 2]) box([i * 0.15 - 0.012, 0, 0.95], [i * 0.15 + 0.012, 0.024, 1.9]);
  // The gate, from commons-178178712: bars below and a ring of scrolls above
  front() translate([GATE, 0.25, STREET - 0.2]) {
    for (i = [-4 : 4]) box([i * 0.25 - 0.015, 0, 0], [i * 0.25 + 0.015, 0.03, 1.1]);
    for (z = [0.1, 1.1]) box([-1.04, -0.01, z], [1.04, 0.04, z + 0.05]);
    for (s = [-1, 1]) box([s * 1.02 - 0.025, 0, 0], [s * 1.02 + 0.025, 0.04, 2]);
    translate([0, 0.03, 1.75]) rotate([90, 0, 0]) for (r = [0.8, 0.45]) difference() {
      cylinder(r = r, h = 0.03, $fn = 28);
      translate([0, 0, -1]) cylinder(r = r - 0.045, h = 3, $fn = 28);
    }
    box([-0.02, 0, 1.1], [0.02, 0.03, 2.9]);
    for (a = [-60, -30, 30, 60]) translate([0, 0.015, 1.15]) rotate([0, a, 0]) box([-0.012, -0.01, 0], [0.012, 0.01, a * a > 1000 ? 0.85 : 1.25]);
  }
  // The railing round the opening behind the front
  for (r = [[[2.8, -6.2], [6.6, -6.2]], [[2, -14.6], [8, -14.6]], [[8, -14.6], [8, -11.3]], [[2.9, -0.8], [6.8, -0.8]]]) {
    long = norm(r[1] - r[0]);
    stand(r[0], r[1]) {
      box([0, 0, BACK + 0.95], [long, 0.04, BACK + 1]);
      for (i = [0 : round(long / 0.25)]) box([i * 0.25 - 0.01, 0, BACK - 0.05], [i * 0.25 + 0.01, 0.02, BACK + 1.05]);
    }
  }
}

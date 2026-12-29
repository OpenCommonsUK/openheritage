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
function ragged(from, to, top) = [for (i = [0 : floor((to - from) / 0.55)], s = [0, 1]) [min(to, from + (i + s) * 0.55), top + 0.2 * sin(i * 17) + 0.1 * sin(i * 43 + 50) + 0.04 * sin(i * 137)]];

// Here x is the place along the street, and minus y points out to it
module front() stand([8.4, 0], [8.4, 1]) children();
module tower(t) translate([t[0], t[1], 0]) children();
module face(t) stand([t[0] + 1.75, t[1]], [t[0] + 1.75, t[1] + 1]) children();

material(STONE) {
  difference() {
    union() {
      // The vaults, whose tops are the floor behind the front. Two deep openings are left between them.
      box([-1.4, 10.6, -1], [7, 14.8, BACK]);
      box([3, 3.4, -1], [7, 10.7, BACK]);
      box([-0.6, -1.1, -1], [7, 3.5, BACK]);
      box([5.4, -7.4, -1], [7, -3.4, BACK - 0.2]);
      box([-0.4, -14.6, -1], [8.2, -7.2, BACK]);
      // The way through has a high wall on each side, and what is left of a wall with an arch at its far end
      box([-0.4, -3.6, -1], [7, -3.05, BACK]);
      difference() {
        translate([-0.75, 0, 0]) rotate([90, 0, 90]) linear_extrude(1) polygon(concat([[-4.1, -1], [-4.1, 4.6]], ragged(-3.8, 0.2, 6.7), [[1.6, 6.4], [1.8, 5.4], [1.8, -1]]));
        translate([-0.3, -2.1, 1]) rotate(90) slab(3, 2) arch("round", 1.7, 3.6);
      }
      // Low broken walls along the back, and the end wall, which rises towards the front
      translate([-1.5, 0, 0]) rotate([90, 0, 90]) linear_extrude(0.8) polygon(concat([[1.7, -1]], ragged(1.7, 14.8, 5.85), [[14.8, -1]]));
      translate([0, 15.6, 0]) rotate([90, 0, 0]) linear_extrude(0.9) polygon(concat([[-1.4, -1], [-1.4, 5.8]], ragged(-0.8, 2.2, 5.9), ragged(2.2, 3.4, 7.2), ragged(3.4, 6.2, 8.1), ragged(6.2, 8.3, 9.5), [[8.3, -1]]));
      for (w = [[3.2, 11.9, 2.1], [4.6, 9.2, 0.9], [2.6, 13.2, 0.7], [5.6, 12.6, 0.5]]) box([w[0], w[1], BACK], [w[0] + 0.45, w[1] + w[2], BACK + 0.38]);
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
    front() translate([GATE, 1, STREET - 0.4]) slab(2, 2) arch("round", 2.1, 3.9);
    front() for (y = DOORS) translate([y, 0, street(y) - 0.1]) slab(0.4, 1) arch("flat", 0.95, 1.9);
    front() for (y = BARRED) translate([y, 0, street(y) + 0.95]) slab(0.4, 1) arch("flat", 0.8, 0.95);
    front() for (y = concat(UPPER, [GATE])) {
      translate([y, 0.1, 6.35]) slab(3, 1) arch("flat", 1.05, 1.6);
      // Wider on the inside, where the one at the north end has a flat stone over it
      translate([y, 3, y == GATE ? 6 : BACK]) slab(1, 2.2) arch(y > 11 ? "flat" : "segmental", y > 11 ? 2.4 : 1.8, y > 11 ? 3.7 : 3.4);
    }
    front() for (y = [6.8, 9.9]) translate([y, 1.6, BACK]) slab(1, 0.8) arch("segmental", 0.75, 2.6);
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
      stub(6.7);
      stub(9.1, 0.7);
    }
    // The gate, with a pointed moulding over its arch
    translate([GATE, 0, 0]) {
      slab(0.1, 0.24) polygon([[-1.45, 4.55], [0, 5.55], [1.45, 4.55], [1.45, 4.75], [0, 5.8], [-1.45, 4.75]]);
    }
  }
  for (t = TOWERS) face(t) {
    box([-0.75, -0.16, STREET + 2.05], [0.75, 0.2, STREET + 2.5]);
    box([-0.82, -0.24, STREET + 2.45], [0.82, 0.2, STREET + 2.58]);
    for (s = [-1, 1]) translate([s * 0.95, 0.15, 0]) box([-0.13, -0.6, 9.55], [0.13, 0.1, 9.8]);
  }
}
// The way in, and the ground in front of the walls
material("setts") {
  hull() {
    box([8.3, -3.1, -1], [8.4, -1, 1.45]);
    box([-1.5, -3.1, -1], [-1.4, -1, 2.3]);
  }
  box([0, -7.3, -1], [5.5, -3.5, 1.6]);
  box([-0.8, 3.4, -1], [3.1, 10.7, 2.1]);
}
// A coat of arms carved on a square stone, between small columns: a shield with a lion on each side, a helmet and a crest
module line2(points, r) for (i = [0 : len(points) - 2]) hull() for (p = [points[i], points[i + 1]]) translate(p) circle(r = r, $fn = 6);
module supporter() {
  line2([[0.62, 0.1], [0.72, 0.3], [0.62, 0.5]], 0.07);
  line2([[0.62, 0.5], [0.56, 0.78]], 0.1);
  line2([[0.56, 0.7], [0.36, 0.76]], 0.045);
  line2([[0.58, 0.58], [0.38, 0.56]], 0.045);
  line2([[0.66, 0.4], [0.84, 0.5], [0.8, 0.72], [0.9, 0.82]], 0.03);
  translate([0.52, 0.95]) circle(r = 0.11, $fn = 8);
}
module arms_back(w, h) slab(0.1, 0.04) arch("flat", w, h);
module arms(w, h) {
  scale([w / 2, 1, h / 1.65]) {
    slab(0.1, 0.13) {
      for (s = [0, 1]) mirror([s, 0]) supporter();
      // the edge of the shield, and a cross of four fields on it
      difference() {
        polygon([[-0.34, 0.95], [0.34, 0.95], [0.34, 0.45], [0, 0.12], [-0.34, 0.45]]);
        polygon([[-0.27, 0.88], [0.27, 0.88], [0.27, 0.48], [0, 0.21], [-0.27, 0.48]]);
      }
      translate([-0.03, 0.2]) square([0.06, 0.7]);
      translate([-0.3, 0.58]) square([0.6, 0.06]);
      translate([0, 1.15]) circle(r = 0.13, $fn = 8);
      line2([[-0.32, 1.02], [-0.2, 1.22], [-0.34, 1.34]], 0.04);
      line2([[0.32, 1.02], [0.2, 1.22], [0.34, 1.34]], 0.04);
      line2([[-0.1, 1.3], [0, 1.46], [0.1, 1.3]], 0.05);
      translate([-0.85, 0.02]) square([1.7, 0.07]);
    }
    for (s = [-1, 1]) translate([s * 0.98, -0.06, 0]) cylinder(r = 0.07, h = 1.65, $fn = 8);
    for (z = [-0.06, 1.62]) box([-1.1, -0.2, z], [1.1, 0.1, z + 0.1]);
  }
}
// What is left of a carved bracket or a statue
module stub(z, big = 1) translate([0, 0, z]) scale(big) hull() {
  translate([0, 0.05, 0]) sphere(r = 0.16, $fn = 7);
  translate([0, -0.42, 0.18]) sphere(r = 0.15, $fn = 7);
}
material("darkened-stone") {
  for (t = TOWERS) face(t) translate([0, -0.02, 7.3]) arms(0.95, 1.15);
  front() translate([GATE, 0, 8.45]) arms(1.5, 1.6);
}
material("carved-dark-stone") {
  for (t = TOWERS) face(t) translate([0, -0.02, 7.3]) arms_back(0.95, 1.15);
  front() translate([GATE, 0, 8.45]) arms_back(1.5, 1.6);
  for (t = TOWERS) tower(t) for (a = [-45, 45]) rotate(a + 90) translate([0, -1.75, 0]) for (z = [6.2, 7.9, 9.8]) stub(z, 0.9);
}
// Paving over the vaults
material("darkened-stone") {
  box([-0.7, 10.7, BACK - 0.05], [6.9, 14.7, BACK + 0.05]);
  box([3.1, 3.4, BACK - 0.05], [6.9, 10.7, BACK + 0.05]);
  box([0.2, -1, BACK - 0.05], [6.9, 3.4, BACK + 0.05]);
  box([-0.3, -14.5, BACK - 0.05], [7.1, -7.3, BACK + 0.05]);
}
material("silvered-timber") {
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
  // The gate, from commons-178178712: bars below, a ring of scrolls and leaves above, and a tall point in the middle
  front() translate([GATE, 0.25, STREET - 0.2]) {
    for (i = [-3 : 3]) box([i * 0.29 - 0.018, 0, 0], [i * 0.29 + 0.018, 0.035, i == 0 ? 3.1 : 0.95]);
    for (z = [0.08, 1.05]) box([-1.04, -0.01, z], [1.04, 0.045, z + 0.06]);
    for (s = [-1, 1]) {
      box([s * 1.01 - 0.035, -0.015, 0], [s * 1.01 + 0.035, 0.055, 2.1]);
      translate([s * 1.01, 0.02, 2.1]) cylinder(r1 = 0.07, r2 = 0.005, h = 0.3, $fn = 6);
      translate([s * 0.82, 0.03, 1.3]) hoop(0.17);
      translate([s * 0.85, 0.03, 0.8]) hoop(0.13);
      translate([s * 0.42, 0.03, 1.55]) hoop(0.36);
      translate([s * 0.32, 0.03, 2.2]) hoop(0.27);
      // Leaves that bend out from the middle bar
      for (l = [[1.2, 35], [1.55, 50], [1.95, 40], [2.3, 30]]) translate([0, 0.03, l[0]]) rotate([0, s * l[1], 0]) scale([1, 0.35, 1]) translate([0, 0, 0.22]) sphere(r = 0.07 + 0.1 * (l[1] > 45 ? 0.3 : 0), $fn = 6);
      for (l = [[1.2, 35], [1.55, 50], [1.95, 40], [2.3, 30]]) translate([0, 0.015, l[0]]) rotate([0, s * l[1], 0]) box([-0.012, 0, 0], [0.012, 0.03, 0.5]);
    }
    translate([0, 0.03, 1.85]) hoop(0.82, 0.055);
    translate([0, 0.02, 2.72]) sphere(r = 0.07, $fn = 8);
    translate([0, 0.02, 3.08]) cylinder(r1 = 0.06, r2 = 0.005, h = 0.4, $fn = 6);
  }
  // The railing round the opening behind the front
  for (r = [[[0, -7.3], [5.4, -7.3]], [[5.5, -7.2], [5.5, -3.3]], [[-0.3, -14.5], [8, -14.5]], [[8, -14.5], [8, -11.3]], [[0.4, -1], [6.8, -1]],
    [[3.1, 3.3], [3.1, 10.7]], [[3.1, 10.8], [-0.7, 10.8]], [[-0.7, 3.3], [3.1, 3.3]]]) {
    long = norm(r[1] - r[0]);
    stand(r[0], r[1]) {
      box([0, 0, BACK + 0.95], [long, 0.04, BACK + 1]);
      for (i = [0 : round(long / 0.25)]) box([i * 0.25 - 0.01, 0, BACK - 0.05], [i * 0.25 + 0.01, 0.02, BACK + 1.05]);
    }
  }
}

module hoop(r, thick = 0.03) rotate([90, 0, 0]) difference() {
  cylinder(r = r, h = 0.03, $fn = 28);
  translate([0, 0, -1]) cylinder(r = r - thick, h = 3, $fn = 28);
}
// The arch of the gate, of paler stone cut in three steps, with its joints
front() translate([GATE, 0, STREET - 0.3]) {
  material("carved-dark-stone") for (k = [0 : 2]) slab(0.3, 0.05 + k * 0.07) difference() {
    arch("round", 2.45 + k * 0.32, 3.95 + k * 0.16);
    translate([0, -0.2]) arch("round", 2.1 + k * 0.32, 4 + k * 0.16);
  }
  material("carved-dark-stone") {
    for (a = [-80 : 16 : 80]) translate([0, 0, 2.75]) rotate([0, a, 0]) box([-0.02, -0.21, 1.1], [0.02, 0, 1.56]);
    for (s = [-1, 1]) for (z = [0.5 : 0.5 : 2.6]) box([s * 1.32 - 0.24, -0.205, z], [s * 1.32 + 0.24, 0, z + 0.025]);
  }
}

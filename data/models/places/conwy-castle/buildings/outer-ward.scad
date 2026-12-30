use <openheritage-1.scad>
// The outer ward of Conwy Castle: four of its eight towers, the walls between them and the shell of the great hall. x is
// east and y north, in metres from 278380, 377455 on the National Grid. Heights are metres above sea level, and the last
// line takes 25 from them. Positions and heights are measured from the laser surveys of 2013 and 2021.

STONE = "rubble";
DRESSED = "weathered-sandstone";
TOWER = 6.05;  // outside of a tower
ROOM = 2.9;    // the round room inside it
SILL = 1.5;    // from the walk on a tower to the bottom of the gaps in its battlements
NORTH_WEST = [-48.4, 10.75];
SOUTH_WEST = [-43.4, -13.7];
KITCHEN = [-19.45, 12.9];
PRISON = [-15.5, -25.3];

// A ring of points round `at`, anticlockwise from east
function ring(at, r, n = 40) = [for (i = [0 : n - 1]) at + r * [cos(i * 360 / n), sin(i * 360 / n)]];

// Something on the outside of a round tower, looking out at the angle `a` from east, at the height `z`
module on_tower(at, a, z, r = TOWER) translate([at[0], at[1], z]) rotate(a + 90) translate([0, -r, 0]) children();

// To cut out: the slit that archers shot through, and a window or doorway
module slit(h = 1.6, w = 0.16, deep = 0.8) material("shadow") slab(deep, 0.4) translate([-w / 2, 0]) square([w, h]);
// with a frame of red sandstone. One that goes less than 2 m into a wall is dark inside.
module hole(kind, w, h, deep = 1.2) {
  material(DRESSED) slab(0.35, 0.6) arch(kind, w, h);
  material(deep < 2 ? "shadow" : STONE) slab(deep, 0.1) translate([0, 0.1]) arch(kind, w - 0.3, h - 0.25);
}

// A round tower that is open to the sky: its wall, the walk round the top, and battlements. Children are cut out of it.
module round_tower(at, foot, walk, top, floor_, r = TOWER, room = ROOM) {
  count = round(2 * PI * r / 2.5);
  difference() {
    material(STONE) {
      translate([0, 0, foot]) linear_extrude(walk - foot) polygon(ring(at, r));
      hull() {
        translate([0, 0, foot]) linear_extrude(0.1) polygon(ring(at, r + 0.45));
        translate([0, 0, foot + 6]) linear_extrude(0.1) polygon(ring(at, r));
      }
      battlements(ring(at, r), 0.7, walk - 0.05, walk + SILL, top, 2.1, 1.05, closed = true, cap = 0.3);
    }
    material(STONE) translate([0, 0, floor_]) linear_extrude(60) polygon(ring(at, room, 28));
    for (i = [0 : count - 1]) on_tower(at, (i + 0.35) * 360 / count, walk + SILL + 0.1, r) slit(1.1, 0.14, 0.9);
    children();
  }
}

// A length of wall from its outline on the ground. Children are cut out of it.
module mass(outline, foot, top) difference() {
  material(STONE) translate([0, 0, foot]) linear_extrude(top - foot) polygon(outline);
  children();
}

// Battlements on a wall, with the outside on the right of the way along
module crest(path, walk, top, sill = 0.9, thick = 0.6) material(STONE)
  battlements(path, thick, walk - 0.05, walk + sill, top, 1.7, 0.75, cap = 0.25);

module towers() {
  round_tower(NORTH_WEST, 14, 38.5, 41.9, 24.8) {
    on_tower(NORTH_WEST, -50, 25) hole("pointed", 1.3, 2.5, 4);
    for (z = [29, 34]) on_tower(NORTH_WEST, -50, z) hole("flat", 1.3, 1.8, 4);
    for (a = [80, 180], z = [28.6, 34]) on_tower(NORTH_WEST, a, z) hole("flat", 1, 1.6, 4);
    for (a = [130, 215], z = [25.5, 30.5]) on_tower(NORTH_WEST, a, z) slit(2);
  }
  round_tower(SOUTH_WEST, 12, 38.8, 41.7, 27.4) {
    on_tower(SOUTH_WEST, 40, 27.6) hole("pointed", 1.3, 2.4, 4);
    for (z = [31, 35]) on_tower(SOUTH_WEST, 40, z) hole("flat", 1.3, 1.8, 4);
    for (a = [180, 270], z = [30.4, 34.6]) on_tower(SOUTH_WEST, a, z) hole("flat", 1, 1.6, 4);
    for (a = [150, 225], z = [22, 27.5]) on_tower(SOUTH_WEST, a, z) slit(2);
  }
  round_tower(KITCHEN, 12, 37.7, 40.7, 22.4) {
    on_tower(KITCHEN, -90, 25.6) hole("pointed", 1.3, 2.4, 4);
    for (z = [29.5, 33.8]) on_tower(KITCHEN, -90, z) hole("flat", 1.4, 1.8, 4);
    for (a = [60, 115], z = [28.5, 33.6]) on_tower(KITCHEN, a, z) hole("flat", 1, 1.6, 4);
    for (a = [90], z = [20, 25]) on_tower(KITCHEN, a, z) slit(2);
  }
  round_tower(PRISON, 10, 37.4, 39.6, 33.8) {
    on_tower(PRISON, 90, 34) hole("flat", 1.4, 1.8, 4);
    for (a = [240, 300], z = [29.2, 34.2]) on_tower(PRISON, a, z) hole("flat", 1, 1.6, 1.4);
    on_tower(PRISON, 270, 22) slit(2);
  }
}

module walls() {
  // North, in two lengths. The first has a shaft for latrines that stands out from it.
  mass([[-43, 8.2], [-24, 8.4], [-24, 12.2], [-31, 12.2], [-31, 11.6], [-43, 11.4]], 13, 33.2) {
    for (x = [-39, -34]) translate([x, 11.6, 28]) rotate(180) slit(2);
    for (x = [-39, -34]) translate([x, 8.3, 26.5]) hole("segmental", 1.6, 2.6, 2);
  }
  crest([[-24, 12.2], [-31, 12.2], [-31, 11.6], [-43, 11.4]], 33.2, 35);
  mass([[-14, 10.8], [4, 11.4], [4, 16], [-14, 14.3]], 13, 32.8)
    for (x = [-10, -2]) stand([x + 2, 15.1 + x * 0.09], [x - 2, 14.7 + x * 0.09]) translate([2, 0, 27.6]) slit(2);
  crest([[4, 16], [-14, 14.3]], 32.8, 34.7);
  // West, over the gate. The corbels held out a platform for dropping things on attackers.
  mass([[-46.8, 6], [-46.8, -9], [-40.6, -9], [-41, -3], [-42.2, 3], [-42.2, 6]], 18, 34)
    stand([-46.8, 6], [-46.8, -9]) translate([6.6, 0, 25.8]) hole("pointed", 2.6, 3.8, 9);
  // Pale stones round the arch of the gate
  stand([-46.8, 6], [-46.8, -9]) translate([6.6, 0, 25.8]) material("weathered-stone") slab(0.3, 0.06) difference() {
    arch("pointed", 3.5, 4.3);
    translate([0, -0.01]) arch("pointed", 2.5, 3.75);
  }
  crest([[-46.95, 5], [-46.95, -8]], 34, 35.6);
  mass([[-46.95, 5], [-46.95, -8], [-46.2, -8], [-46.2, 5]], 33.3, 34);
  material(STONE) for (y = [-7.4 : 1.3 : 4.4]) for (i = [0 : 2])
    box([-46.8 - 0.05 * i, y - 0.2, 32.1 + 0.4 * i], [-46.7, y + 0.2, 32.52 + 0.4 * i]);
  material(STONE) mass([[-41.2, -7.6], [-41.4, -3], [-42.6, 3], [-42.6, 5], [-42.2, 5], [-42.2, 3], [-41, -3], [-40.8, -7.6]], 33.9, 34.8);
  // South, in two lengths, with the windows of the halls
  mass([[-39, -20], [-21, -22.9], [-21, -18.4], [-38, -16.2]], 11, 33.2) {
    for (d = [4.5, 12.5]) stand([-39, -20], [-21, -22.9]) translate([d, 0, 27.6]) hole("pointed", 1.7, 3.2, 7);
    for (d = [8.5, 15]) stand([-39, -20], [-21, -22.9]) translate([d, 0, 22.6]) slit(1.8);
  }
  crest([[-39, -20], [-21, -22.9]], 33.2, 34.6);
  mass([[-10, -22.9], [8.5, -17], [8.5, -12.5], [1, -15], [-4, -16.8], [-10, -19.4]], 10, 32.6) {
    for (d = [4, 13]) stand([-10, -22.9], [8.5, -17]) translate([d, 0, 27.6]) hole("pointed", 1.7, 3.2, 8);
    stand([-10, -22.9], [8.5, -17]) translate([8.5, 0, 22.6]) slit(1.8);
  }
  crest([[-10, -22.9], [8.5, -17]], 32.6, 33.9);
}

// The great hall, the lesser hall and the chapel stand in one bent row against the south wall. They have lost their roofs.
module hall_wall(a, b) stand(a, b) translate([0, -1, 0]) children();
HALL = [[-36.5, -6.3], [-28, -6.3], [-24, -7.6], [-9.5, -8], [-6, -6.4], [-1, -4.4], [3.5, -4.4]];

module halls() {
  difference() {
    material(STONE) {
      for (i = [0 : len(HALL) - 2]) hull() for (p = [HALL[i], HALL[i + 1]])
        translate([p[0], p[1], 20]) cylinder(r = 0.95, h = 13, $fn = 16);
      translate([0, 0, 20]) linear_extrude(13) polygon([[-35, -5.5], [-33, -5.5], [-34.2, -17.5], [-36.6, -17.5]]);
      translate([1.8, -14, 20]) cube([1.6, 10, 12.8]);
    }
    for (w = [[-31.5, -6.3, 0], [-17, -7.8, -1.6], [-12.5, -7.9, -1.6]]) translate([w[0], w[1] + 1.4, 27.4]) rotate(180 + w[2])
      hole("pointed", 1.9, 3.6, 3);
    translate([-3.6, -5.4, 27.4]) rotate(180 + 22) translate([0, -1.4, 0]) hole("pointed", 1.7, 3.4, 3);
    translate([-7.7, -7.2, 26]) rotate(180 + 25) translate([0, -1.4, 0]) hole("pointed", 1.6, 2.9, 3);
    translate([-21, -7.7, 25.9]) rotate(180) translate([0, -1.4, 0]) hole("pointed", 1.5, 2.8, 3);
    translate([3.6, -9, 27.6]) rotate(90) hole("pointed", 2.6, 4, 3);
  }
  // The one arch of eight that still carries across the hall, put in about 1346 to hold up the roof
  translate([-6.4, 0, 0]) material(STONE) ruined_wall([0, -17], [0, -7], 1.1, [[0, 33.7], [10, 33.7]], 21)
    translate([5, 21]) arch("segmental", 8.2, 11.2, 3);
  // What is left of the others: their feet, on both walls
  material(STONE) for (x = [-32.4, -28, -24, -20, -14, -10.4, -2]) {
    south = x < -21 ? -16.4 - (x + 38) * 0.08 : x < -9 ? -17 : -16.6 + (x + 10) * 0.22;
    translate([x, south, 0]) rotate([90, 0, 90]) linear_extrude(0.9) polygon([[-0.3, 26], [0.5, 27], [0.8, 29.4], [1.7, 31.6], [-0.3, 32.4]]);
  }
}

// The front of the kitchen tower towards the ward is square, up to a parapet on corbels
module kitchen_front() {
  front = [[-23.8, 8], [-22.2, 5.4], [-14.9, 5.2], [-14, 6.4], [-14, 10.8], [-23.8, 9]];
  difference() {
    material(STONE) {
      translate([0, 0, 20]) linear_extrude(11.6) polygon(front);
      for (x = [-21.8 : 0.95 : -15.2]) for (i = [0 : 2]) box([x - 0.17, 5.25 - 0.17 * i, 30.2 + 0.4 * i], [x + 0.17, 5.6, 30.62 + 0.4 * i]);
      box([-22.4, 4.75, 31.4], [-14.7, 5.35, 32.9]);
      box([-22.4, 5.3, 31.5], [-14.7, 6.5, 31.7]);
    }
    translate([-16.6, 5.2, 25.4]) hole("segmental", 1.2, 2.2, 1.4);
    translate([-20.4, 5.3, 28.2]) slit(1.3);
  }
}

// The ground falls evenly from the gate to the well
function low(x) = 25.02 - 0.0315 * x;

// Low walls of the kitchen and stables along the north side, and the well in its pit cut into the rock. Where they are is
// worked out from a photograph taken from the bakehouse tower.
module footings() {
  material(STONE) {
    for (w = [[[-26.5, 2.5], [-15.3, 2.2]], [[-15.3, 2.2], [-6.2, 3.4]], [[-6.2, 3.4], [0.2, 3.2]], [[-27.8, 2.6], [-27.6, 8.6]], [[-15.6, 2.3], [-15.7, 5.4]],
        [[-32.6, 2.7], [-33.6, 6]], [[-0.1, 3.2], [-0.1, 6.2]], [[-21, 1], [-19, 0.8]]])
      hull() for (p = w) translate([p[0], p[1], 23]) cylinder(r = 0.4, h = low(p[0]) - 22.65, $fn = 8);
  }
  difference() {
    material(STONE) translate([4.3, 3.3, 17]) linear_extrude(8.1) polygon(ring([0, 0], 2.75, 20));
    material(STONE) translate([4.3, 3.3, 18.5]) linear_extrude(9) polygon(ring([0, 0], 2.3, 20));
  }
  material("shadow") translate([4.3, 3.3, 18.4]) cylinder(r = 2.3, h = 0.15, $fn = 20);
  // The railing round the well
  material("dark-green-paint") for (i = [0 : 39]) let (p = ring([4.3, 3.3], 2.6, 40)) {
    bar([p[i][0], p[i][1], 25], [p[i][0], p[i][1], 26.1], 0.02);
    bar([p[i][0], p[i][1], 26.1], [p[(i + 1) % 40][0], p[(i + 1) % 40][1], 26.1], 0.035);
  }
}

translate([0, 0, -25]) {
  towers();
  walls();
  halls();
  kitchen_front();
  footings();
}

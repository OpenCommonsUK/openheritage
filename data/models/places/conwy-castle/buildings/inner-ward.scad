use <openheritage-1.scad>
// The inner ward of Conwy Castle: four towers with stair turrets, the walls between them and the shell of the royal
// apartments. x is east and y north, in metres from 278380, 377455 on the National Grid. Heights are metres above sea
// level, and the last line takes 23.5 from them. Positions and heights are measured from the laser surveys of 2013 and 2021.

STONE = "rubble";
DRESSED = "weathered-sandstone";
TOWER = 6.05;  // outside of a tower
ROOM = 2.9;    // the round room inside it
SILL = 1.3;    // from the walk on a tower to the bottom of the gaps in its battlements
STOCKHOUSE = [9.3, 16.2];
BAKEHOUSE = [13.1, -13.5];
CHAPEL = [37.9, 20.4];
KINGS = [43.35, -6.6];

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

// The turret with the stairs that rises above the top of a tower. A ring of small corbels holds up its parapet, which is worn
// at the top but was never cut into battlements like those of the towers.
module turret(at, from, walk, top, r = 2.35) material(STONE) {
  translate([0, 0, from]) linear_extrude(walk - from) polygon(ring(at, r, 28));
  for (a = [0 : 15 : 345]) translate([at[0], at[1], 0]) rotate(a) {
    box([r - 0.2, -0.12, walk - 0.75], [r + 0.13, 0.12, walk - 0.45]);
    box([r - 0.2, -0.12, walk - 0.45], [r + 0.27, 0.12, walk - 0.14]);
  }
  battlements(ring(at, r + 0.3, 28), 0.5, walk - 0.15, top - 0.35, top, 2.3, 0.7, closed = true, cap = 0.05);
}

module towers() {
  round_tower(STOCKHOUSE, 12, 37.2, 40.1, 22.7) {
    on_tower(STOCKHOUSE, -35, 23.6) hole("pointed", 1.2, 2.3, 4);
    for (z = [28.4, 33.2]) on_tower(STOCKHOUSE, -30, z) hole("flat", 1.2, 1.7, 4);
    for (a = [60, 110], z = [28, 33]) on_tower(STOCKHOUSE, a, z) hole("flat", 1, 1.6, 4);
    for (z = [19, 24]) on_tower(STOCKHOUSE, 85, z) slit(2);
  }
  turret([10.5, 12.25], 30, 44.6, 45.8);
  round_tower(BAKEHOUSE, 10, 37.2, 39.5, 25.3) {
    on_tower(BAKEHOUSE, 45, 25.4) hole("pointed", 1.2, 2.3, 4);
    for (z = [29, 33.2]) on_tower(BAKEHOUSE, 45, z) hole("flat", 1.2, 1.7, 4);
    for (a = [235, 300], z = [28, 33]) on_tower(BAKEHOUSE, a, z) hole("flat", 1, 1.6, 4);
    for (z = [18, 23]) on_tower(BAKEHOUSE, 270, z) slit(2);
  }
  turret([15.7, -10], 30, 44.6, 45.8);
  // The chapel tower alone has a roof, a low cone inside its battlements
  round_tower(CHAPEL, 9, 36.6, 39.5, 30.5) {
    for (a = [-10, 20, 50]) on_tower(CHAPEL, a, 27.6) hole("pointed", 0.9, 2.6, 1);
    on_tower(CHAPEL, 110, 32.8) hole("flat", 1, 1.6, 4);
    on_tower(CHAPEL, -130, 23.8) hole("pointed", 1.2, 2.3, 2);
    for (a = [0, 70], z = [17, 22]) on_tower(CHAPEL, a, z) slit(2);
  }
  material("slate") translate([CHAPEL[0], CHAPEL[1], 36.4]) cylinder(r1 = TOWER - 0.8, r2 = 0.1, h = 2.4, $fn = 40);
  turret([36.65, 16.4], 30, 44.6, 45.8);
  round_tower(KINGS, 9, 36.9, 40, 26.7) {
    on_tower(KINGS, 145, 27) hole("flat", 1.1, 2.2, 4);
    on_tower(KINGS, 145, 32.6) hole("flat", 1.2, 1.7, 4);
    for (a = [-70, -15], z = [28, 32.6]) on_tower(KINGS, a, z) hole("flat", 1, 1.6, 4);
    for (z = [17, 22.5]) on_tower(KINGS, -45, z) slit(2);
  }
  turret([41.1, -3.2], 30, 44.6, 45.8);
}

module walls() {
  // North
  mass([[15, 14.4], [33, 14.4], [33, 19.6], [15, 17.5]], 11, 32.2) {
    for (d = [6, 12]) stand([33, 19.6], [15, 17.5]) translate([d, 0, 26.5]) slit(2);
    for (x = [20, 26]) translate([x, 14.4, 24.2]) hole("segmental", 1.7, 2.6, 2.5);
  }
  crest([[33, 19.6], [15, 17.5]], 32.2, 33.5);
  // South, with the windows of the king's hall and chamber on the upper floor
  mass([[18, -9.8], [38.5, -7.3], [38.5, -5], [28.5, -4.8], [27.5, -6], [22, -7.2], [18, -7.6]], 10, 32.3) {
    for (d = [5, 10.5, 15.5]) stand([18, -9.8], [38.5, -7.3]) translate([d, 0, 27.6]) hole("flat", 1.5, 2.6, 7);
    stand([18, -9.8], [38.5, -7.3]) translate([3, 0, 23.6]) hole("flat", 1.2, 2.1, 0.8);
  }
  crest([[18, -9.8], [38.5, -7.3]], 32.3, 33.8);
  // East, over the way in from the water. Its parapet has gone, but the corbels under it are left.
  mass([[37.9, -2], [41.6, -2], [41.6, 15], [36.8, 15], [36.8, 9.5], [37.6, 9.5]], 12, 32.2) {
    translate([41.6, 2.4, 23.4]) rotate(90) hole("flat", 1.6, 2.6, 6);
    for (y = [0.4, 5, 8.2, 11.4]) translate([41.6, y + 0.6, 27.8]) rotate(90) hole("flat", 1.4, 2.3, 6);
  }
  material(STONE) for (y = [0 : 1.3 : 13.5]) for (i = [0 : 2])
    box([41.5, y - 0.2, 31 + 0.4 * i], [41.85 + 0.25 * i, y + 0.2, 31.42 + 0.4 * i]);
  // Between the two wards, with the small gatehouse that guarded the middle gate
  mass([[8.6, 11], [9.2, -2.5], [10.1, -3], [10.1, -8.5], [13, -8.5], [12.2, 11]], 21, 32.3)
    translate([8.6, -0.4, 23.8]) rotate(-90) hole("flat", 1.5, 2.5, 6);
  crest([[8.6, 10.6], [9.2, -2.5]], 32.3, 33.5);
  mass([[4.8, -6], [8.9, -6], [8.9, 2], [4.8, 2]], 21, 25.8) {
    material(STONE) translate([5.8, -5, 23.8]) cube([5, 6, 9]);
    translate([4.8, -2, 24.6]) rotate(-90) slit(1.6);
  }
}

// The apartments of the king on the south and east sides. The halls were on the upper floor, and the roofs have gone.
module apartments() {
  mass([[13, -0.4], [31, -0.4], [31, 1.3], [13, 1.3]], 21, 32.2) {
    translate([15.4, 1.3, 23.6]) rotate(180) hole("segmental", 1.9, 2.8, 3);
    translate([15.4, 1.3, 28.3]) rotate(180) hole("flat", 1.1, 2.1, 3);
    for (x = [18, 24]) translate([x, 1.3, 24.4]) rotate(180) hole("flat", 1.4, 1.8, 3);
    translate([20.8, 1.3, 23.6]) rotate(180) hole("segmental", 1.3, 2.4, 3);
    for (x = [19, 24.4, 29]) translate([x, 1.3, 28.2]) rotate(180) hole("flat", 1.9, 2.8, 3);
  }
  for (x = [16.4, 28]) mass([[x, -5], [x + 1.2, -5], [x + 1.2, 0], [x, 0]], 21, 32)
    translate([x, -2.2, 27.8]) rotate(-90) hole("segmental", 1.2, 2.3, 3);
  // The arch that still crosses the king's hall
  translate([21.6, 0, 0]) material(STONE) ruined_wall([0, -5.5], [0, 0.4], 1, [[0, 32.4], [5.9, 32.4]], 21)
    translate([2.9, 20]) arch("segmental", 4.4, 11.4, 1.6);
  mass([[28.6, 1.2], [30.3, 1.2], [30.3, 14.6], [28.6, 14.6]], 21, 32) {
    translate([28.6, 3, 23.6]) rotate(-90) hole("segmental", 1.7, 2.6, 3);
    translate([28.6, 6.6, 24.6]) rotate(-90) hole("segmental", 1.4, 1.8, 3);
    translate([28.6, 10.6, 24.8]) rotate(-90) hole("flat", 0.7, 1.3, 3);
    translate([28.6, 8.2, 28.2]) rotate(-90) hole("flat", 2.3, 2.9, 3);
  }
  mass([[29.5, 1.6], [37, 1.6], [37, 3], [29.5, 3]], 21, 31.4)
    translate([33.5, 1.6, 23.6]) hole("segmental", 1.5, 2.4, 3);
}

translate([0, 0, -23.5]) {
  towers();
  walls();
  apartments();
}

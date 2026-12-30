// Dunham Massey Hall: four ranges round a main court, and lower ranges round a kitchen court to the west.
// Lengths are in metres. x runs along the south front and y towards the garden, and zero is the ground in the main court.
// Plan, eaves and ridges are from the laser survey. The number of windows in each front is from its listing.

use <openheritage-1.scad>

EAVES = 10.7;
FLAT = 12.8;            // the flat lead top of the south range
SOUTH = [-25.4, 16.9];  // ends of the south front
FACE = -19.1;           // the south front
WEST = -28;             // the wall towards the kitchen court
EAST = 17.5;
NORTH = 27.6;           // the middle of the north front, between its wings
COURT = [[-17.7, -7.2], [9, 10.6]];
LOW = 8.1;              // eaves of the four bays that were cut down in 1905
CUT = [[-17.1, -9.05], [0.6, 8.7]];
MIDDLE = -4.2;          // the axis of the south front and its door
GROUND = [1.25, 2.55];  // sill above the ground and height of the windows on each floor
FIRST = [5.05, 2.3];
SECOND = [8.55, 1.45];
// The garden and east fronts have two tall floors, not three. Measured from a photograph taken across the moat.
TALL_GROUND = [1.45, 2.6];
TALL_FIRST = [5.65, 3.1];
FULL_GROUND = [0.55, 3.5];  // windows down to the floor

function between(from, to, count) = [for (i = [0 : count - 1]) from + (to - from) * (i + 0.5) / count];

// With `panes`, a window has real bars. Those that nobody comes close to, or that no photograph shows, are pictures of one,
// because the whole house can't have more than 60,000 triangles.
module sash(width, floor, ring = 0.2, fill = "sash-window", panes = undef) translate([0, 0, floor[0]])
  if (is_undef(panes)) opening("flat", width, floor[1], depth = 0.14, fill = fill, ring = "ashlar", ring_width = ring, sill = "ashlar");
  else sash_window(width, floor[1], panes, depth = 0.14, ring = "ashlar", ring_width = ring, proud = 0.05, sill = "ashlar");
SIX = [3, 2];    // panes in each half, counted in a photograph of the front
THREE = [3, 1];  // on the top floor
module keystone(top) material("ashlar") slab(0.05, 0.11) polygon([[-0.13, top - 0.02], [0.13, top - 0.02], [0.2, top + 0.36], [-0.2, top + 0.36]]);
module at(places) for (x = places) translate([x, 0, 0]) children();
module little_pediment(half, z) material("ashlar") {
  slab(0.05, 0.2) translate([-half, z]) square([2 * half, 0.12]);
  slab(0.05, 0.16) polygon([[-half, z + 0.1], [half, z + 0.1], [0, z + 0.62]]);
  slab(0.05, 0.24) polygon([[-half, z + 0.1], [0, z + 0.62], [half, z + 0.1], [half + 0.06, z + 0.2], [0, z + 0.76], [-half - 0.06, z + 0.2]]);
}
// A band of stone along a straight wall
module band(from, to, low, high, proud, of = "ashlar") material(of)
  stand(from, to) translate([-proud, 0, 0]) slab(0.1, proud) translate([0, low]) square([norm(to - from) + 2 * proud, high - low]);
module front(from, to) stand(from, to) children();

// ---------- walls and roofs

module ridge_roof(from, to, eaves, ridge, along, hip) house(from, to, eaves, ridge, walls = "brick", roof = "slate", along = along, hip = hip, overhang = 0.05);

module south_roof() material("slate") difference() {
  translate([SOUTH[0] + 0.05, 0, 0]) rotate([90, 0, 90]) linear_extrude(SOUTH[1] - SOUTH[0] - 0.1)
    polygon([[FACE + 0.1, EAVES - 0.1], [-14.7, FLAT], [-11.2, FLAT], [COURT[0][1] - 0.1, EAVES - 0.1]]);
  // Both ends slope down too
  for (end = [[SOUTH[0], 1], [SOUTH[1], -1]]) translate([end[0], -8, 0]) rotate([90, 0, 0]) linear_extrude(12)
    polygon([[end[1] * -1, EAVES - 0.7], [end[1] * 0.1, EAVES - 0.05], [end[1] * 3.4, FLAT + 0.01], [end[1] * 3.4, FLAT + 2], [end[1] * -1, FLAT + 2]]);
  // The steeper roof where the third floor was taken off
  for (bay = CUT) translate([bay[0], 0, 0]) rotate([90, 0, 90]) linear_extrude(bay[1] - bay[0])
    polygon([[FACE - 1, LOW - 1], [FACE + 0.3, LOW], [-14.7, FLAT + 0.02], [-16, FLAT + 2], [FACE - 1, FLAT + 2]]);
}
module cut_roofs() material("slate") for (bay = CUT) translate([bay[0], 0, 0]) rotate([90, 0, 90]) linear_extrude(bay[1] - bay[0])
  polygon([[FACE + 0.25, LOW - 0.1], [-14.7, FLAT], [-14, FLAT - 0.1], [-14, LOW - 0.1]]);

// A window in the roof, with a curved lead top
module dormer() {
  openings() {
    material("basalt") translate([0, 4, 0]) rotate([90, 0, 0]) linear_extrude(3.25) dormer_front(0);
    translate([0, 0.75, LOW + 0.75]) casement_window(1.25, 1.1, panes = [1, 1], depth = 0.06, frame = "basalt", glass = "leaded-panes", ring = "basalt", ring_width = 0.1);
  }
  material("basalt") translate([0, 4, 0]) rotate([90, 0, 0]) linear_extrude(3.4) difference() { dormer_front(0.14); translate([0, -0.14]) dormer_front(0); translate([-3, 0]) square([6, 10.2]); }
}
module dormer_front(more) {
  translate([-0.85 - more, LOW]) square([1.7 + 2 * more, 2.1]);
  translate([0, 10.15]) scale([0.85 + more, 0.45 + more]) circle(1, $fn = 32);
}

module south_walls() difference() {
  material("brick") {
    box([SOUTH[0], FACE, -0.6], [SOUTH[1], -8, LOW]);
    box([SOUTH[0], FACE, -0.6], [CUT[0][0], -8, EAVES]);
    box([CUT[0][1], FACE, -0.6], [CUT[1][0], -8, EAVES]);
    box([CUT[1][1], FACE, -0.6], [SOUTH[1], -8, EAVES]);
    box([SOUTH[0], -17, -0.6], [SOUTH[1], COURT[0][1], EAVES - 0.1]);
  }
  material("slate") for (bay = CUT) translate([bay[0], 0, 0]) rotate([90, 0, 90]) linear_extrude(bay[1] - bay[0])
    polygon([[FACE - 1, LOW], [FACE + 0.3, LOW], [-14.7, FLAT], [-14.7, FLAT + 3], [FACE - 1, FLAT + 3]]);
}

// ---------- the south front

module south_front() front([SOUTH[0], FACE], [SOUTH[1], FACE]) translate([-SOUTH[0], 0, 0]) children();
OUTER = concat(between(SOUTH[0] + 0.3, CUT[0][0], 2), between(CUT[1][1], SOUTH[1] - 0.3, 2));
INNER = concat(between(CUT[0][0], CUT[0][1], 2), between(CUT[1][0], CUT[1][1], 2));
STONE = [MIDDLE - 4.9, MIDDLE + 4.9];
SIDES = [MIDDLE - 3.35, MIDDLE + 3.35];

module centrepiece() openings() {
  material("dark-stone") {
    box([STONE[0], FACE - 0.35, -0.6], [STONE[1], FACE + 1, EAVES]);
    translate([0, FACE - 0.35, 0]) slab(5) polygon([[STONE[0], EAVES - 0.05], [STONE[1], EAVES - 0.05], [MIDDLE, 12.65]]);
  }
  translate([0, FACE - 0.35, 0]) {
    at(SIDES) { sash(1.25, GROUND, panes = SIX); sash(1.25, FIRST, panes = SIX); sash(1.25, SECOND, panes = THREE); }
    translate([MIDDLE, 0, 0]) {
      translate([0, 0, 0.45]) opening("round", 1.5, 3.3, depth = 0.3, fill = "shadow", ring = "darkened-stone");
      sash(1.4, FIRST, panes = SIX);
      sash(1.4, SECOND, panes = THREE);
    }
  }
}
// Pairs of columns on each side of the door, one set on top of another up to the pediment
// A carved column: fluted, with a leafy band round it at a third of its height
module fluted(foot, top, r) {
  turned([[r * 1.35, foot], [r * 1.35, foot + 0.12], [r * 1.1, foot + 0.22]], sides = 12);
  translate([0, 0, foot + 0.2]) linear_extrude(top - foot - 0.45, scale = 0.86) difference() { circle(r, $fn = 16); for (a = [0 : 45 : 315]) rotate(a + 22.5) translate([r * 1.02, 0]) circle(r * 0.2, $fn = 4); }
  translate([0, 0, foot + (top - foot) * 0.3]) turned([[r * 0.95, 0], [r * 1.16, 0.05], [r * 1.1, 0.2], [r * 1.16, 0.35], [r * 0.95, 0.4]], sides = 10);
  turned([[r * 0.85, top - 0.3], [r * 1.05, top - 0.2], [r * 1.4, top - 0.05], [r * 1.4, top]], sides = 8);
}
module columns() translate([0, FACE - 0.35, 0]) material("sooty-stone") {
  for (x = SIDES) translate([x, 0, 0]) {
    slab(0.05, 0.2) translate([-0.95, FIRST[0] + FIRST[1] + 0.22]) square([1.9, 0.1]);
    slab(0.05, 0.22) polygon([[-0.98, 7.66], [0, 8.12], [0.98, 7.66], [0.98, 7.78], [0, 8.24], [-0.98, 7.78]]);
  }
  // The curved pediment over the middle window, and the iron doors
  translate([MIDDLE, 0, 0]) slab(0.05, 0.22) difference() { translate([0, 7.55]) scale([0.95, 0.62]) circle(1, $fn = 32); translate([0, 7.55]) scale([0.82, 0.5]) circle(1, $fn = 32); translate([-2, 5]) square([4, 2.7]); }
  for (i = [1 : 27]) translate([STONE[0] + 0.35 * i, 0, 0]) box([-0.08, -0.26, EAVES - 0.16], [0.08, 0.1, EAVES - 0.04]);
  for (side = [-1, 1], x = [1.3, 1.95]) translate([MIDDLE + side * x, -0.32, 0]) {
    box([-0.3, -0.3, -0.5], [0.3, 0.35, 0.75]);
    fluted(0.74, 4.25, 0.26);
    fluted(4.94, 7.73, 0.24);
    fluted(8.39, 10.26, 0.2);
  }
  for (side = [-1, 1]) {
    box([MIDDLE + side * 1.62 - 0.72, -0.72, 4.24], [MIDDLE + side * 1.62 + 0.72, 0.1, 4.95]);
    box([MIDDLE + side * 1.62 - 0.7, -0.68, 7.72], [MIDDLE + side * 1.62 + 0.7, 0.1, 8.4]);
    box([MIDDLE + side * 1.62 - 0.66, -0.6, 10.25], [MIDDLE + side * 1.62 + 0.66, 0.1, 10.7]);
  }
  box([MIDDLE - 1.7, -0.5, 4.24], [MIDDLE + 1.7, 0.1, 4.8]);
  // Carved blocks between the columns
  for (side = [-1, 1], k = [0 : 2]) translate([MIDDLE + side * 1.62, -0.5, 4.5 + 3.55 * k]) for (q = [-0.45, -0.15, 0.15, 0.45]) translate([q, -0.2, 0]) sphere(0.11, $fn = 6);
  // The coat of arms: a crowned shield between two standing beasts, under a curved pediment inside the great one
  translate([MIDDLE, 0, 10.95]) {
    slab(0.05, 0.3) difference() { arc(2.45, 1.5); arc(2.2, 1.3); }
    slab(0.05, 0.3) translate([-2.5, -0.16]) square([5, 0.16]);
    slab(0.05, 0.26) polygon([for (p = [[-0.4, 0.95], [0.4, 0.95], [0.42, 0.45], [0.27, 0.18], [0, 0.02], [-0.27, 0.18], [-0.42, 0.45]]) p]);
    for (k = [0 : 3]) translate([[-0.2, 0.2, -0.17, 0.17][k], -0.27, [0.75, 0.75, 0.38, 0.38][k]]) scale([1, 0.5, 1]) sphere(0.13, $fn = 6);
    // Helmet and crown
    translate([0, -0.16, 1.12]) scale([1, 0.8, 1]) sphere(0.21, $fn = 10);
    for (k = [-2 : 2]) translate([0.11 * k, -0.16, 1.36 - 0.015 * k * k]) cylinder(r1 = 0.07, r2 = 0.03, h = 0.2, $fn = 6);
    for (side = [-1, 1]) {
      // A beast on its hind legs, with a paw on the shield
      limb([side * 0.95, 0.05], [side * 0.88, 0.45], 0.13, 0.15);
      limb([side * 0.88, 0.4], [side * 0.72, 0.85], 0.17, 0.16);
      limb([side * 0.72, 0.9], [side * 0.62, 1.13], 0.12, 0.13);
      limb([side * 0.74, 0.8], [side * 0.45, 0.85], 0.08, 0.06);
      limb([side * 0.8, 0.6], [side * 0.45, 0.5], 0.08, 0.06);
      limb([side * 0.95, 0.35], [side * 1.25, 0.25], 0.05, 0.04);
      limb([side * 1.25, 0.25], [side * 1.2, 0.65], 0.04, 0.07);
      // Leafy scrolls that fill the corners
      for (k = [0 : 4]) limb([side * (1.35 + 0.17 * k), 0.12 + 0.09 * (k % 2)], [side * (1.45 + 0.17 * k), 0.5 - 0.09 * k], 0.09, 0.05);
    }
  }
}
module arc(wide, high) polygon([for (t = [0 : 7.5 : 180]) [wide * cos(t), high * sin(t)]]);
module limb(a, b, r1, r2) hull() { translate([a[0], -0.14, a[1]]) scale([1, 0.9, 1]) sphere(r1, $fn = 8); translate([b[0], -0.17, b[1]]) scale([1, 0.9, 1]) sphere(r2, $fn = 8); }

module eaves_cornice(from, to, z, half = 0.42) {
  band(from, to, z - 0.35, z - 0.2, 0.12, "darkened-stone");
  band(from, to, z - 0.02, z + 0.14, half, "darkened-stone");
  material("darkened-stone") stand(from, to) for (x = [0.25 : 0.62 : norm(to - from) - 0.1]) translate([x, 0, 0]) box([-0.09, -half + 0.08, z - 0.2], [0.09, 0.05, z]);
}

module south() {
  openings() {
    south_walls();
    south_front() {
      at(OUTER) { sash(1.25, GROUND, panes = SIX); sash(1.25, FIRST, panes = SIX); sash(1.25, SECOND, panes = THREE); }
      at(INNER) { sash(1.25, GROUND, panes = SIX); sash(1.25, FIRST, panes = SIX); }
    }
  }
  south_front() {
    at(concat(OUTER, INNER)) keystone(GROUND[0] + GROUND[1] + 0.18);
    at(INNER) keystone(FIRST[0] + FIRST[1] + 0.18);
    at(OUTER) little_pediment(0.92, FIRST[0] + FIRST[1] + 0.22);
  }
  centrepiece();
  columns();
  south_roof();
  cut_roofs();
  translate([0, FACE, 0]) at(INNER) dormer();
  band([SOUTH[0], FACE], [STONE[0], FACE], -0.5, 0.75, 0.08);
  band([STONE[1], FACE], [SOUTH[1], FACE], -0.5, 0.75, 0.08);
  for (end = [[SOUTH[0], CUT[0][0]], [CUT[1][1], SOUTH[1]]]) eaves_cornice([end[0], FACE], [end[1], FACE], EAVES);
  for (bay = CUT) eaves_cornice([bay[0], FACE], [bay[1], FACE], LOW);
  // The pediment's edges
  translate([0, FACE - 0.35, 0]) material("sooty-stone") {
    slab(0.1, 0.35) translate([STONE[0] - 0.3, EAVES - 0.05]) square([STONE[1] - STONE[0] + 0.6, 0.18]);
    slab(0.1, 0.38) polygon([[STONE[0] - 0.35, EAVES + 0.1], [MIDDLE, 12.62], [STONE[1] + 0.35, EAVES + 0.1], [STONE[1] + 0.35, EAVES + 0.3], [MIDDLE, 12.86], [STONE[0] - 0.35, EAVES + 0.3]]);
  }
  material("white-paint") translate([MIDDLE, -13, FLAT - 0.1]) turned([[0.09, 0], [0.07, 5], [0.05, 8.6], [0.1, 8.65], [0.1, 8.8], [0.01, 8.85]], sides = 8);
  // Steps up to the door
  material("ashlar") for (i = [0 : 2]) box([MIDDLE - 2.4 + 0.1 * i, FACE - 2.2 + 0.35 * i, -0.5], [MIDDLE + 2.4 - 0.1 * i, FACE, 0.15 * (i + 1)]);
}

// ---------- the other three ranges

EAST_BAYS = concat(between(-18.6, -10.8, 2), between(-10.8, 0.6, 3), [2.8, 6.2, 9.6], between(12, 20.8, 2));
module plain_front(places, floors = [TALL_GROUND, TALL_FIRST]) for (floor = floors) at(places) sash(1.25, floor);

module east() {
  openings() {
    ridge_roof([9, -18.6], [EAST, 30], EAVES, 13, "y", 4.2);
    front([EAST, -19.05], [EAST, 30]) translate([19.05, 0, 0]) {
      plain_front([for (y = EAST_BAYS) if (y < 1 || y > 11.7) y]);
      at([2.8, 6.2, 9.6]) sash(1.25, [7.15, 2.3]);
    }
    front([COURT[1][0], 10.6], [COURT[1][0], -7.2]) plain_front(between(0, 17.8, 4));
  }
  band([EAST, -19.05], [EAST, 21.5], -0.5, 0.75, 0.08);
  parapet([EAST, -19.05], [EAST, 21.5]);
  bow();
}
// The plain cornice with a low wall over it, which hides the edge of the roof
module parapet(from, to) {
  band(from, to, EAVES - 0.35, EAVES - 0.1, 0.22);
  material("brick") stand(from, to) box([0, 0, EAVES - 0.2], [norm(to - from), 0.3, EAVES + 0.3]);
  material("ashlar") stand(from, to) box([-0.05, -0.05, EAVES + 0.28], [norm(to - from) + 0.05, 0.36, EAVES + 0.4]);
}
BOW = [[EAST - 0.1, 1], [19.4, 1.7], [20.6, 3.9], [20.6, 8.6], [19.4, 10.8], [EAST - 0.1, 11.5]];
module bow() {
  openings() {
    material("ashlar") translate([0, 0, -0.6]) linear_extrude(6.8) polygon(BOW);
    for (i = [1 : 3]) stand(BOW[i], BOW[i + 1]) translate([norm(BOW[i + 1] - BOW[i]) / 2, 0, 0.75])
      opening("flat", 1.3, 3.5, depth = 0.15, fill = "sash-window", ring = "ashlar");
  }
  material("ashlar") for (edge = [[0.3, 5.1, 5.35], [0.12, 6.15, 6.35]]) translate([0, 0, edge[1]]) linear_extrude(edge[2] - edge[1]) offset(edge[0]) polygon(BOW);
  material("lead") translate([0, 0, 6.3]) linear_extrude(0.08) offset(-0.1) polygon(BOW);
  material("ashlar") for (i = [0 : 2]) box([20.4, 4.9, -0.5], [22 - 0.35 * i, 7.6, 0.17 * (i + 1)]);
}

NORTH_BAYS = between(-18, 9, 7);
module north() {
  openings() {
    union() {
      ridge_roof([-18, 19], [9.2, NORTH], EAVES, 12.8, "x", 0);
      ridge_roof([-4.6, 14.6], [-1.6, 23.2], EAVES, 12.8, "y", 0);
      ridge_roof([9, 21.5], [20.6, 30.5], EAVES, 12.9, "x", 4.2);
      ridge_roof([WEST, 20], [-18, 30.2], EAVES, 13.05, "y", 4.6);
    }
    front([9, NORTH], [-18, NORTH]) translate([9, 0, 0]) {
      at([for (x = NORTH_BAYS) if (abs(x + 4.5) > 1) -x]) sash(1.35, TALL_FIRST);
      at([for (x = NORTH_BAYS) if (abs(x + 4.5) > 1 && x > -13) -x]) sash(1.35, TALL_GROUND);
      at([for (x = NORTH_BAYS) if (x < -13) -x]) sash(1.35, FULL_GROUND);
      translate([4.5, 0, 0]) {
        translate([0, 0, 1.35]) opening("flat", 1.4, 2.8, depth = 0.3, fill = "door", ring = "ashlar", ring_width = 0.3);
        sash(1.3, TALL_FIRST, ring = 0.34);
      }
    }
    front([20.6, 30.5], [9, 30.5]) plain_front(between(0.2, 11.4, 3));
    front([-18, 30.2], [WEST, 30.2]) { at([2.2, 6.2, 8.4]) sash(1.2, TALL_FIRST); garden_room(); }
    front([-18, NORTH], [-18, 30.2]) translate([1.35, 0, 0]) sash(1.1, FULL_GROUND, fill = "sash-window");
    front([20.6, 21.5], [20.6, 30.5]) plain_front(between(0.4, 8.6, 2));
  }
  front([9, NORTH], [-18, NORTH]) translate([13.5, 0, 0]) little_pediment(1.15, TALL_FIRST[0] + TALL_FIRST[1] + 0.34);
  for (wall = [[[9, NORTH], [-18, NORTH]], [[20.6, 30.5], [9, 30.5]], [[-18, 30.2], [WEST, 30.2]], [[20.6, 21.5], [20.6, 30.5]], [[WEST, 30.2], [WEST, 21]]]) {
    band(wall[0], wall[1], -0.5, 0.75, 0.08);
    parapet(wall[0], wall[1]);
  }
  garden_room_stone();
  // The terrace in front of the garden door, with steps down on both sides
  material("ashlar") {
    box([-6.7, NORTH - 0.1, -0.6], [-2.3, 30.6, 1.35]);
    for (side = [-1, 1], i = [0 : 6]) box([-4.5 + side * (2.2 + 0.32 * i) - 0.2, 28.6, -0.6], [-4.5 + side * (2.2 + 0.32 * i) + 0.2, 30.6, 1.35 - 0.19 * (i + 1)]);
    for (x = [-6.6 : 0.3 : -2.4]) translate([x, 30.5, 1.35]) cylinder(r = 0.07, h = 0.75, $fn = 6);
    box([-6.75, 30.38, 2.08], [-2.25, 30.62, 2.22]);
  }
  material("darkened-stone") for (x = [-6.6, -2.4]) translate([x, 30.5, 1.3]) { box([-0.2, -0.2, 0], [0.2, 0.2, 1]); translate([0, 0, 1.2]) sphere(0.22, $fn = 12); }
}

// The ground floor of the north-west wing was faced in stone in 1905, round its corner, with a balustrade over it
STONE_TO = 5.9;
module garden_room() {
  at([1.7, 4.3]) sash(1.3, FULL_GROUND);
  translate([8.4, 0, FULL_GROUND[0]]) opening("flat", 1.05, 3.7, depth = 0.14, fill = "lattice-window", ring = "ashlar", ring_width = 0.16, sill = "ashlar");
  translate([6.75, 0, 3]) opening("flat", 0.5, 1.2, depth = 0.14, fill = "sash-window", ring = "ashlar", ring_width = 0.12);
}
module stone_wall(from, to, holes) stand(from, to) {
  long = norm(to - from);
  material("weathered-stone") slab(0.02, 0.22) difference() { translate([0, -0.6]) square([long, 5.6]); for (x = holes) translate([x[0] - x[1] / 2, FULL_GROUND[0]]) square([x[1], FULL_GROUND[1]]); }
  material("ashlar") {
    slab(0.02, 0.42) translate([-0.4, 4.85]) square([long + 0.4, 0.22]);
    slab(0.02, 0.3) translate([-0.28, 5.8]) square([long + 0.28, 0.14]);
    for (x = [0 : 0.24 : long]) translate([x, -0.16, 5.05]) cylinder(r = 0.06, h = 0.78, $fn = 6);
  }
}
module garden_room_stone() {
  stone_wall([-18, NORTH], [-18, 30.2], [[1.35, 1.1]]);
  stone_wall([-18, 30.2], [-18 - STONE_TO, 30.2], [[1.7, 1.3], [4.3, 1.3]]);
}

module west() {
  openings() {
    union() {
      ridge_roof([WEST, -11], [-18, 22], EAVES, 13.1, "y", 0);
      ridge_roof([SOUTH[0], -18.6], [-17.7, -9], EAVES, 13.0, "y", 4.2);
    }
    front([COURT[0][0] - 0.3, -7.2], [COURT[0][0] - 0.3, 10.6]) at(between(0, 17.8, 4)) {
      translate([0, 0, 1.6]) mullioned_window(1.2, 1.8, transoms = [1], depth = 0.14, stone = "ashlar", glass = "lattice-window", bar = 0.08, ring = "ashlar", sill = "ashlar");
      sash(1.3, [5.4, 2.6], panes = [4, 3]);
    }
    front([WEST, 20], [WEST, -11]) at(between(0, 31, 8)) { sash(1.5, [1.5, 2.3], fill = "lattice-window"); sash(1.5, [4.9, 3], fill = "lattice-window"); sash(1.15, SECOND); }
  }
}

module middle() {
  openings() {
    ridge_roof([-18, 10.6], [9.1, 18.5], EAVES, 12.8, "x", 0);
    front([-17.7, 10.6], [9, 10.6]) {
      at([for (x = between(0, 26.7, 7)) if (abs(x - 13.35) > 1) x]) translate([0, 0, 1.5])
        mullioned_window(1.45, 7.4, transoms = [2.05, 4.05, 6.05], depth = 0.14, stone = "ashlar", glass = "lattice-window", bar = 0.1, ring = "ashlar", sill = "ashlar");
      great_door();
    }
  }
  front([-17.7, 10.6], [9, 10.6]) great_frontispiece();
}
// The door into the Great Hall, up some steps, in a stone front of two storeys with a pediment above the wall
module great_door() translate([13.35, 0, 0]) {
  // Two glazed doors, each with a solid panel at its foot
  translate([0, 0, 1.3]) {
    casement_window(1.5, 2.9, panes = [1, 1], transom = 0.65, top = [2, 6], depth = 0.3, frame = "white-paint", ring = "weathered-stone", ring_width = 0.3);
    if (!$hole) material("white-paint") box([-0.72, 0.26, 0.02], [0.72, 0.32, 0.65]);
  }
  translate([0, 0, 5.6]) mullioned_window(1.55, 2.9, transoms = [1.75], depth = 0.2, stone = "weathered-stone", glass = "lattice-window", bar = 0.08, ring = "weathered-stone", ring_width = 0.25);
}
module great_frontispiece() translate([13.35, 0, 0]) {
  material("weathered-stone") {
    for (side = [-1, 1]) slab(0.1, 0.12) translate([side < 0 ? -2 : 1.05, -0.4]) square([0.95, EAVES + 0.6]);
    slab(0.1, 0.12) translate([-1.1, 8.75]) square([2.2, EAVES - 8.55]);
    slab(0.1, 0.12) translate([-1.1, 4.5]) square([2.2, 1.12]);
    slab(0.4, 0.12) polygon([[-2, EAVES + 0.2], [2, EAVES + 0.2], [0, EAVES + 1.2]]);
  }
  material("darkened-stone") {
    slab(0.1, 0.4) translate([-1.6, 4.85]) square([3.2, 0.25]);
    slab(0.1, 0.3) translate([-2.15, EAVES + 0.1]) square([4.3, 0.15]);
    slab(0.4, 0.3) polygon([[-2.2, EAVES + 0.25], [0, EAVES + 1.2], [2.2, EAVES + 0.25], [2.2, EAVES + 0.4], [0, EAVES + 1.38], [-2.2, EAVES + 0.4]]);
    slab(0.05, 0.25) difference() { translate([0, 8.75]) scale([1.25, 0.65]) circle(1, $fn = 32); translate([0, 8.75]) scale([1.05, 0.5]) circle(1, $fn = 32); translate([-2, 7]) square([4, 1.75]); }
  }
  // Steps down on both sides of a landing, with railings
  material("darkened-stone") {
    box([-1.2, -1.6, -0.4], [1.2, 0, 1.3]);
    for (side = [-1, 1], i = [0 : 6]) box([side * (1.2 + 0.3 * i) - 0.31, -1.6, -0.4], [side * (1.2 + 0.3 * i) + 0.31, -0.2, 1.3 - 0.18 * (i + 1)]);
  }
  material("black-iron") { box([-1.2, -1.58, 2.15], [1.2, -1.54, 2.19]); for (i = [-6 : 6]) translate([0.2 * i, -1.56, 1.3]) cylinder(r = 0.015, h = 0.87, $fn = 5); for (side = [-1, 1]) bar([side * 1.2, -1.56, 2.17], [side * 3.2, -1.56, 0.95], 0.04); }
}
module court_door() translate([13.35, 0, 0]) {
  translate([0, 0, 0.3]) opening("flat", 1.5, 2.9, depth = 0.3, fill = "door", ring = "ashlar", ring_width = 0.3);
  sash(1.5, FIRST, fill = "lattice-window");
  sash(1.2, SECOND);
}
module court_frontispiece() translate([13.35, 0, 0]) material("ashlar") {
  for (side = [-1, 1]) slab(0.05, 0.16) translate([side * 1.75 - 0.26, 0]) square([0.52, 3.75]);
  slab(0.05, 0.24) translate([-2.15, 3.7]) square([4.3, 0.6]);
  slab(0.05, 0.2) polygon([[-2.2, 4.28], [2.2, 4.28], [0, 5.0]]);
}
module south_court_side() {
  openings() {
    material("brick") box([-17.7, -8.2, -0.5], [9, -7.2, EAVES]);
    front([9, -7.2], [-17.7, -7.2]) {
      at([for (x = between(0, 26.7, 7)) if (abs(x - 13.35) > 1) x]) { sash(1.3, GROUND, fill = "lattice-window"); sash(1.3, FIRST, fill = "lattice-window"); sash(1.2, SECOND); }
      court_door();
    }
  }
  front([9, -7.2], [-17.7, -7.2]) court_frontispiece();
}

CHIMNEYS = [[-23.5, 26.5, 15.6], [-21, 15.5, 15.6], [-14.5, 15.5, 15.6], [-22.7, 11, 15.6], [-23.5, 0.7, 15.8], [-21, -10.3, 15.6], [-11, -11.7, 14.8],
  [3.3, -11.8, 14.8], [13.3, -11.5, 15], [-11, 22.4, 15.2], [0, 19.3, 15.4], [10, 14, 15.6], [15.7, 21.8, 15.6]];

// Plain brick, with one thin stone at the top and a row of short pots
module stack(size, height, pots) {
  chimney_stack(size, height, cap = "slab", trim = "darkened-stone", pots = 0);
  long = max(size);
  material("clay-pot") for (i = [0 : pots - 1]) rotate(size[0] < size[1] ? 90 : 0) translate([((i + 0.5) / pots - 0.5) * long * 0.9, 0, height - 0.02]) cylinder(d1 = 0.28, d2 = 0.22, h = 0.42, $fn = 8);
}

part("main-house") {
  south();
  east();
  north();
  west();
  middle();
  south_court_side();
  for (c = CHIMNEYS) translate([c[0], c[1], EAVES + 0.4]) stack(c[1] < -11.6 ? [3, 0.9] : [1.8, 0.9], c[2] - EAVES - 0.7, 4);
}

// ---------- the kitchen court

LOW_EAVES = 5.8;
K_GROUND = [1.0, 1.7];
K_FIRST = [3.75, 1.65];
module upper(bars = false) translate([0, 0, K_FIRST[0]])
  if (bars) sash_window(1.05, K_FIRST[1], [4, 2], kind = "segmental", rise = 0.16, ring = "ashlar", ring_width = 0.2, proud = 0.05, sill = "ashlar");
  else opening("segmental", 1.05, K_FIRST[1], depth = 0.12, fill = "sash-window", ring = "ashlar", ring_width = 0.2, sill = "ashlar", rise = 0.16);
module kitchen_door(of) translate([0, 0, 0.1]) opening("flat", 1.15, 2.35, depth = 0.25, fill = of, ring = "ashlar", ring_width = 0.26);
// A little gable over a window at the edge of the roof
module gablet() { material("brick") slab(1.2, 0.03) polygon([[-0.95, LOW_EAVES - 0.1], [0.95, LOW_EAVES - 0.1], [0, LOW_EAVES + 0.5]]); material("ashlar") slab(0.9, 0.18) polygon([[-1.1, LOW_EAVES - 0.05], [0, LOW_EAVES + 0.5], [1.1, LOW_EAVES - 0.05], [1.1, LOW_EAVES + 0.07], [0, LOW_EAVES + 0.64], [-1.1, LOW_EAVES + 0.07]]); }
module mullioned() translate([0, 0, K_GROUND[0]]) mullioned_window(1.6, K_GROUND[1], depth = 0.16, stone = "ashlar", glass = "lattice-window", ring = "ashlar", ring_width = 0.16, sill = "ashlar");
module pair() translate([0, 0, 0.75]) opening("flat", 1.15, 1.75, depth = 0.14, fill = "sash-window", ring = "ashlar", ring_width = 0.14, sill = "ashlar");
part("kitchen-court") {
  openings() {
    union() {
      ridge_roof([-52.7, -8], [-45.5, 26], LOW_EAVES, 7.9, "y", 0);
      ridge_roof([-52.7, 20.5], [-27.9, 27.5], LOW_EAVES, 8.0, "x", 0);
      ridge_roof([-54.5, 27.5], [-27.5, 34.7], LOW_EAVES, 8.1, "x", 2);
      ridge_roof([-54.5, -11.5], [-38.5, -3.5], LOW_EAVES, 8.3, "x", 2);
      ridge_roof([-39, -10.5], [-34, -6], LOW_EAVES - 0.6, 7.2, "x", 0);
      ridge_roof([-38.7, -17.6], [-24, -10.5], LOW_EAVES, 8, "x", 1.6);
      // The low lobby in the corner beside the arch
      lean_to([-40.9, -15.6], [-38.6, -11.4], 3.2, 3.45, walls = "brick", roof = "slate", up = "x");
    }
    // Round the court
    // The distances are measured from a photograph taken in the court
    front([-45.5, 20.5], [-45.5, -3.5]) {
      at([1.4, 4.9, 9.6, 13.5, 17.3, 21.5]) upper();
      at([4.9, 9.6, 17.3, 21.5]) mullioned();
      at([1.4, 13.5]) kitchen_door("shadow");
      translate([7.2, 0, 1.5]) opening("round", 0.9, 0.9, depth = 0.12, fill = "lattice-window", ring = "ashlar", ring_width = 0.18);
    }
    front([-45.5, 20.5], [-28, 20.5]) {
      at([2.1, 4.4, 8, 11, 14.2, 16.3]) upper();
      at([2.1, 8, 11, 16.3]) mullioned();
      translate([4.4, 0, 0]) kitchen_door("shadow");
      translate([14.2, 0, 0]) kitchen_door("timber");
    }
    // Outside
    front([-54.5, -11.5], [-38.5, -11.5]) {
      at([2.6, 5.3, 7.9, 13.8]) upper(bars = true);
      at([2.6, 5.3, 7.9]) mullioned();
      translate([14, 0, K_GROUND[0]]) opening("flat", 0.75, 1.5, depth = 0.16, fill = "lattice-window", ring = "ashlar", ring_width = 0.16, sill = "ashlar");
      translate([11.2, 0, 0]) opening("round", 2.5, 3.6, depth = 5, fill = "shadow", ring = "ashlar", ring_width = 0.36, sides = "ashlar");
    }
    front([-40.9, -11.4], [-40.9, -15.6]) translate([2.1, 0, 1.2]) opening("flat", 0.7, 1.3, depth = 0.16, fill = "lattice-window", ring = "ashlar", ring_width = 0.16, sill = "ashlar");
    front([-38.5, -17.6], [-25.4, -17.6]) { at(between(0, 13.1, 4)) { upper(); mullioned(); } }
    front([-27.5, 34.7], [-54.5, 34.7]) at([2, 7.8, 11, 16.3, 21.3]) { upper(); pair(); }
    front([-27.5, 30.2], [-27.5, 34.7]) translate([2.3, 0, 0]) { upper(); pair(); }
    front([-52.7, 20.5], [-52.7, -3.5]) { at(between(0, 24, 6)) { upper(); mullioned(); } }
  }
  openings() {
    house([-60.5, -10.5], [-54.4, -3], 2.9, 4.7, walls = "brick", roof = "slate", overhang = 0.1);
    front([-60.5, -10.5], [-54.4, -10.5]) at([1.6, 4.4]) translate([0, 0, -0.1]) mullioned();
  }
  front([-45.5, 20.5], [-45.5, -3.5]) translate([13.5, 0, 0]) gablet();
  front([-45.5, 20.5], [-28, 20.5]) at([4.4, 14.2]) gablet();
  // The gable and the oval window over the arch, and the grille in it
  front([-54.5, -11.5], [-38.5, -11.5]) translate([11.2, 0, 0]) {
    material("brick") slab(1.2, 0.03) polygon([[-1.35, LOW_EAVES - 0.1], [1.35, LOW_EAVES - 0.1], [0, LOW_EAVES + 0.75]]);
    material("darkened-stone") slab(0.6, 0.2) polygon([[-1.5, LOW_EAVES - 0.05], [0, LOW_EAVES + 0.75], [1.5, LOW_EAVES - 0.05], [1.5, LOW_EAVES + 0.08], [0, LOW_EAVES + 0.9], [-1.5, LOW_EAVES + 0.08]]);
    translate([0, 0, 4.6]) {
      material("ashlar") slab(0.05, 0.07) scale([0.72, 0.6]) circle(1, $fn = 24);
      material("lattice-window") slab(0.05, 0.09) scale([0.53, 0.42]) circle(1, $fn = 24);
    }
    material("black-iron") { for (i = [-6 : 6]) translate([0.19 * i, 0.4, 0]) cylinder(r = 0.02, h = 2.35 + sqrt(1.5 - 0.036 * i * i) - 0.05, $fn = 6); for (z = [0.15, 1.2, 2.35]) box([-1.24, 0.38, z], [1.24, 0.42, z + 0.05]); }
  }
  // Tall narrow stacks
  for (c = [[-38.1, -9, 1.7, 10.7], [-38.2, -13.7, 1.7, 10.7]]) translate([c[0], c[1], 6.2]) {
    stack([0.95, c[2]], c[3] - 6.2, 4);
  }
  // The two very tall stacks on the north side. The survey found only the shoulder of one, so their heights are worked out
  // from photographs taken from the north and from the west
  translate([-47.9, 24.1, 6.2]) { material("brick") box([-0.5, -1, 0], [0.5, 1, 5]); translate([0, 0.35, 0]) stack([1.05, 1.3], 7.7, 2); }
  translate([-38.4, 24, 6.2]) stack([2.6, 1], 8.3, 5);
  translate([-51.7, 0.7, 5.5]) stack([1.1, 1.1], 5.2, 1);
  translate([-54.6, -10.7, 0]) stack([1.1, 1.1], 10.7, 1);
}

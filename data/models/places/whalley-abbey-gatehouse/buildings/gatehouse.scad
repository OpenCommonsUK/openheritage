use <openheritage-1.scad>
// The north-west gatehouse of Whalley Abbey. x runs along the road through it, towards the village in the east, and y
// north. Zero is the middle of the building, at 43.4 m above sea level, where the road is at the west end.
// "Laser" is the survey of 2018, "VCH" the Victoria County History of Lancashire, volume 6 (1911), and "photograph"
// commons-122563482 and commons-104343501, which show the east front.

STONE = "pink-rubble";
DRESSED = "pale-golden-stone";  // round the arches and windows
CORNER = "grinshill-stone";      // the large stones of the buttresses

// The plan, all from the laser. VCH says 75 by 33 feet, which is 22.9 by 10.1 m
X = 11.35;      // half its length, without the buttresses
Y = 5.6;        // half its width
THICK = 1.6;    // walls of the upper room
FLOOR = 7.35;   // floor of the upper room
STRING = 8.2;   // the band of stone below the windows
EAST = 0.3;     // the road is this much higher at the east end

// The tops of the walls, each [distance along, height], from the laser
NORTH = [[0, 12.55], [2.4, 12.6], [4.1, 12.45], [6.8, 12.55], [9.5, 12.4], [12, 12.5], [15.2, 12.35], [18.4, 12.5], [22.7, 12.4]];
SOUTH = [[0, 12.5], [2.2, 12.65], [5.2, 12.7], [8.4, 12.75], [10.5, 12.6], [13, 12.75], [17.6, 12.7], [22.7, 12.8]];
GABLE = [[0, 12.8], [1.5, 12.8], [2.6, 13.05], [3.6, 13.25], [5, 13.6], [6.2, 13.67], [7.1, 13.5], [8.1, 13.2], [9, 12.9], [9.7, 12.55], [11.2, 12.55]];
WEST = [[0, 12.4], [3, 12.5], [6, 12.55], [8.5, 12.65], [11.2, 12.5]];

// The passage. Its wall across is about a third of the way from the east end, with five bays of vault west of it and three
// east (VCH). Sizes are from the photograph, and are less sure than those above.
PASSAGE = 3.2;  // half its width
SPRING = 2.9;   // where the vault begins
CROWN = 6.6;    // its highest point
ACROSS = [3.1, 4.1];
BAYS_WEST = 5;
BAYS_EAST = 3;

WINDOW = [2.5, 3.6, 1.7];  // windows at the sides: width, height and how much of that is the curve
SIDES = [-6.53, 0, 6.53];  // where they are along the walls. The laser found three of their sills

// A point of the vault: `s` goes from -1 at the south wall to 1 at the north
function vault(s) = let (a = PASSAGE, h = CROWN - SPRING, r = (a * a + h * h) / (2 * a), top = atan2(h, r - a), t = top * (1 - abs(s)))
  [sign(s) * (a - r + r * cos(t)), SPRING + r * sin(t)];

// What follows goes on the outside of a wall, seen from outside with 0 in its middle
module on_east() stand([X, -Y], [X, Y]) translate([Y, 0, 0]) children();
module on_west() stand([-X, Y], [-X, -Y]) translate([Y, 0, 0]) children();
module on_south(x) stand([-X, -Y], [X, -Y]) translate([X + x, 0, 0]) children();
module on_north(x) stand([X, Y], [-X, Y]) translate([X - x, 0, 0]) children();

// The great arch at each end, in two orders. `up` is how high the road is
module arch_hole(up) material(DRESSED) {
  slab(THICK + 0.1, 0.1) translate([0, -1]) arch("pointed", 5.06, 6.8 + up, 3.45);
  slab(0.4, 0.5) translate([0, -1]) arch("pointed", 5.66, 7.15 + up, 3.8);
}
module arch_trim(up) {
  material(DRESSED) slab(0.02, 0.1) difference() {
    translate([0, 2.3 + up]) intersection() {
      offset(delta = 0.26) arch("pointed", 5.66, 3.85, 3.8);
      translate([-4, 0]) square([8, 6]);
    }
    translate([0, 2.2 + up]) arch("pointed", 5.66, 3.95, 3.8);
  }
  for (side = [-1, 1]) translate([side * 2.68, 0.2, 0]) {
    material(DRESSED) translate([0, 0, -0.5]) cylinder(r = 0.14, h = 2.7 + up, $fn = 12);
    material(DRESSED) translate([0, 0, 2.12 + up]) cylinder(r1 = 0.15, r2 = 0.25, h = 0.2, $fn = 12);
    material(DRESSED) translate([side * 0.02, 0.05, 2.32 + up]) box([-0.28, -0.3, 0], [0.28, 0.3, 0.1]);
  }
}

// A side window of three lights, whose tracery has gone if `empty`
module side_hole() translate([0, 0, STRING + 0.15]) material(DRESSED) {
  slab(THICK + 0.1, 0.1) arch("pointed", WINDOW[0], WINDOW[1], WINDOW[2]);
  slab(0.18, 0.1) offset(delta = 0.14) arch("pointed", WINDOW[0], WINDOW[1], WINDOW[2]);
}
module side_trim(empty) translate([0, 0.5, STRING + 0.15]) if (!empty) material(DRESSED) slab(0.2) difference() {
  arch("pointed", WINDOW[0], WINDOW[1], WINDOW[2]);
  intersection() {
    offset(delta = -0.08) arch("pointed", WINDOW[0], WINDOW[1], WINDOW[2]);
    _tracery(WINDOW[0], WINDOW[1], 3, "reticulated", "pointed", WINDOW[2], 0.13);
  }
}

module doorway(w, h, deep) material(DRESSED) slab(deep, 0.1) translate([0, -0.5]) arch("pointed", w, h + 0.5, w * 0.8);

// The stone that is left when the passage and the openings are taken away
difference() {
  union() {
    material(STONE) box([-X, -Y, -0.7], [X, Y, FLOOR]);
    material(STONE) {
      ruined_wall([X, Y], [-X, Y], THICK, NORTH, base = FLOOR - 0.1);
      ruined_wall([-X, -Y], [X, -Y], THICK, SOUTH, base = FLOOR - 0.1);
      ruined_wall([X, -Y], [X, Y], THICK, GABLE, base = FLOOR - 0.1);
      ruined_wall([-X, Y], [-X, -Y], THICK, WEST, base = FLOOR - 0.1);
    }
  }
  // the vault over each half
  for (half = [[-X + THICK, ACROSS[0]], [ACROSS[1], X - THICK]]) material(STONE) translate([half[0], 0, 0]) rotate([90, 0, 90])
    linear_extrude(half[1] - half[0]) polygon(concat([[PASSAGE, -1], [PASSAGE, SPRING]],
      [for (i = [8 : -1 : -8]) i == 0 ? [0, CROWN] : vault(i / 8)], [[-PASSAGE, SPRING], [-PASSAGE, -1]]));
  // the wall across: a wide arch for carts on the north, and a small one for people on foot
  translate([ACROSS[1], 0, 0]) rotate(90) {
    material(DRESSED) slab(1.1, 0.05) translate([1.4, -1]) arch("segmental", 3.55, 5.9, 1.2);
    material(DRESSED) slab(1.1, 0.05) translate([-2.2, -1]) arch("pointed", 1.25, 3.5, 1.0);
  }
  on_east() arch_hole(EAST);
  on_west() arch_hole(0);
  on_east() translate([0, 0, 8.95]) material(DRESSED) {
    slab(THICK + 0.1, 0.1) arch("pointed", 2.3, 3.5, 1.6);
    slab(0.3, 0.1) offset(delta = 0.18) arch("pointed", 2.3, 3.5, 1.6);
  }
  on_west() translate([0, 0, 8.95]) material(DRESSED) slab(THICK + 0.1, 0.1) arch("pointed", 1.0, 2.6, 0.8);
  for (x = SIDES) { on_north(x) side_hole(); on_south(x) side_hole(); }
  // doorways in the passage: one that is open, and two that are blocked
  on_north(2.3) doorway(1.05, 2.1, 2.6);
  translate([6.6, PASSAGE, EAST]) doorway(1.05, 2.1, 0.3);
  translate([6.6, -PASSAGE, EAST]) rotate(180) doorway(1.05, 2.1, 0.3);
  // the doorway at the top of the stair, in the north wall of the upper room
  translate([3.27, Y - THICK, FLOOR]) doorway(0.8, 1.9, 0.5);
}

// The floor of the upper room, which is open to the sky
material("worn-flagstone") box([-X + 1, -Y + 1, FLOOR - 0.05], [X - 1, Y - 1, FLOOR + 0.03]);

on_east() arch_trim(EAST);
on_west() arch_trim(0);
for (x = SIDES) {
  on_north(x) side_trim(x == SIDES[0]);  // VCH: the westernmost on the north has lost its tracery
  on_south(x) side_trim(x == SIDES[1]);  // and so has the middle one on the south
}

// Ribs of the vault: an arch between each bay and the next, two that cross in each, and one along each wall
module rib(from, to, n = 12) for (i = [0 : n - 1]) let (
  p = [for (k = [i, i + 1]) let (s = -1 + 2 * k / n, v = k == n / 2 ? [0, CROWN] : vault(s)) [from + (to - from) * k / n, v[0], v[1]]])
  bar(p[0], p[1], 0.26);
module ribs(from, to, bays) {
  long = (to - from) / bays;
  for (i = [0 : bays]) translate([from + i * long + (i == 0 ? 0.1 : i == bays ? -0.1 : 0), 0, 0]) {
    rib(0, 0);
    for (side = [-1, 1]) translate([0, side * (PASSAGE - 0.08), SPRING - 0.32]) cylinder(r1 = 0.08, r2 = 0.22, h = 0.34, $fn = 8);
  }
  for (i = [0 : bays - 1]) let (a = from + i * long, b = a + long) {
    rib(a, b, 8);
    rib(b, a, 8);
  }
}
material(DRESSED) {
  ribs(-X + THICK, ACROSS[0], BAYS_WEST);
  ribs(ACROSS[1], X - THICK, BAYS_EAST);
}

// Buttresses at the corners. The laser found their slopes: those on the east go to the top, and the others stop below it
for (side = [-1, 1]) {
  material(CORNER) on_east() translate([side * (Y - 0.65), 0, 0]) buttress(1.3, [[1.05, 4.7], [0.9, 8.15], [0.78, 11.75]], slope = 1, base = -0.7);
  material(CORNER) on_west() translate([side * (Y - 0.65), 0, 0]) buttress(1.3, [[1.2, 1.3], [0.75, 3.6], [0.5, 5.6]], slope = 1.2, base = -0.7);
}

// The band below the windows
cornice([[-X, -Y], [X, -Y]], STRING + 0.12, out = 0.1, high = 0.18, stone = DRESSED, kind = "plain");
cornice([[X, Y], [-X, Y]], STRING + 0.12, out = 0.1, high = 0.18, stone = DRESSED, kind = "plain");

// The road through the passage, which climbs a little to the east
material("tarmac") hull() {
  translate([-X - 0.2, -PASSAGE, -0.5]) cube([0.1, 2 * PASSAGE, 0.8]);
  translate([X + 0.1, -PASSAGE, -0.5]) cube([0.1, 2 * PASSAGE, 1.0]);
}

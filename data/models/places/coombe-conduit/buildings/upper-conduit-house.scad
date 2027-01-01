use <openheritage-1.scad>

// What is left of the upper conduit house. Zero is in the middle of it, at the height of the grass to its north.
// x runs to about 22 degrees north of east. Every size is from the points of the laser surveys of 2018 to 2023,
// unless it says that it is a guess.
WEST = -1.6;
EAST = 2.55;
NORTH = 2.15;
SOUTH = -2.1;
COVER = 0.17;       // the top of the modern cover over the chamber
DEEP = -1.1;        // the ground falls half a metre from the north-east to the south-west
BRICK = "brick";

part("walls") material(BRICK) {
  // Each wall is drawn from its outside, with how high it stands at each distance along it
  ruined_wall([WEST, NORTH], [WEST, SOUTH], 0.65, [[0, 1.4], [0.6, 1.3], [1.3, 1.25], [2.1, 1.2], [2.6, 1.1], [3.1, 1.3], [3.6, 1.45], [4.25, 1.5]], base = DEEP);
  ruined_wall([EAST, NORTH], [WEST, NORTH], 0.7, [[0, 1.9], [0.45, 1.9], [0.9, 1.8], [1.05, 1.45], [1.6, 1.25], [2.3, 1.2], [2.8, 1], [3.2, 1.15], [3.6, 1.35], [4.15, 1.4]], base = DEEP);
  ruined_wall([EAST, SOUTH], [EAST, NORTH], 0.85, [[0, 2.25], [0.75, 2.05], [1.05, 1.95], [1.1, 1.6], [1.5, 1.3], [2.1, 1.1], [2.45, 1.25], [2.5, 1.6], [3.1, 1.85], [3.5, 2.1], [4.25, 1.9]], base = DEEP);
  ruined_wall([WEST, SOUTH], [EAST, SOUTH], 0.7, [[0, 1.45], [0.5, 1.5], [0.7, 2.1], [1.3, 2.05], [1.4, 1.2], [2.3, 1.2], [2.6, 1.55], [2.9, 1.75], [3, 2.2], [4.15, 2.25]], base = DEEP);
}

// The cover that was put over the chamber. Its height is measured, and the rest is a guess
part("cover") {
  material("weathered-lead") difference() {
    box([WEST + 0.3, SOUTH + 0.3, DEEP], [EAST - 0.4, NORTH - 0.3, COVER]);
    translate([0.4, 0, COVER - 0.02]) cube([1.1, 0.8, 0.1], center = true);
  }
  material("weathered-lead") translate([0.4, 0, COVER]) difference() { cube([1.3, 1, 0.16], center = true); cube([1.1, 0.8, 1], center = true); }
  material("window-glass") translate([-0.15, -0.4, COVER - 0.04]) cube([1.1, 0.8, 0.07]);
}

// The room under it, and the smaller ones to each side. How deep they are is a guess
part("chamber") {
  FLOOR = -2.1;
  difference() {
    union() {
      material("old-plaster") box([WEST + 0.65, -1.4, FLOOR], [1.6, 1.45, COVER - 0.25]);
      material("old-plaster") stand([1.9, -1.4], [1.9, 1.45]) for (y = [0.75, 2.1]) translate([y, 0, FLOOR + 0.75]) slab(0.5) arch("four-centred", 0.75, 1.15);
      material("worn-brick") for (y = [[1.9, 3.5], [-3.5, -1.85]]) box([-0.5, y[0], FLOOR], [1.1, y[1], FLOOR + 1.8]);
      material("worn-brick") box([0, 1.4, FLOOR], [0.65, 1.95, FLOOR + 1.6]);
      material("worn-brick") box([0, -1.95, FLOOR], [0.65, -1.35, FLOOR + 1.6]);
    }
    material("stone") translate([0.35, 0, FLOOR - 0.05]) difference() { scale([0.6, 1, 1]) cylinder(r = 0.9, h = 0.13, $fn = 32); translate([0, 0, 0.02]) scale([0.55, 1, 1]) cylinder(r = 0.76, h = 0.3, $fn = 32); }
  }
}

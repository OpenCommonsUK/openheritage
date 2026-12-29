// The Prince's House Hotel, white with black edges, beside the road. The front looks to minus x. The size of the plan is from
// OpenStreetMap, and the front is from two photographs taken from the road, at the end where y is least. The back is a guess.

use <openheritage-1.scad>

FOOT = -2.6;
module white() material("white-paint") children();
module black() material("black-iron") children();
module sash(wide, high, lights = 1) {
  black() box([-wide / 2 - 0.12, -0.03, -0.12], [wide / 2 + 0.12, 0.02, high + 0.12]);
  material("shadow") box([-wide / 2, -0.05, 0], [wide / 2, 0.02, high]);
  material("white-paint") {
    for (i = [0 : lights]) let (at = -wide / 2 + i * wide / lights) box([at - 0.05, -0.09, 0], [at + 0.05, 0.02, high]);
    for (z = [0, high / 2, high - 0.07]) box([-wide / 2, -0.08, z], [wide / 2, 0.02, z + 0.07]);
  }
}
module front(x, y, z) translate([x, y, z]) rotate(-90) children();
// A gable that faces the road, with its roof running back into the house: `half` its width
module front_gable(x, y, half, eaves, ridge, back) {
  white() box([x, y - half, FOOT], [back, y + half, eaves]);
  translate([x, y, 0]) rotate(-90) {
    white() rotate([90, 0, 0]) translate([0, 0, x - back]) linear_extrude(back - x) polygon([[-half, eaves - 0.02], [half, eaves - 0.02], [0, ridge]]);
    for (s = [-1, 1]) let (fall = (ridge - eaves) / half * 0.3) {
      material("slate") rotate([90, 0, 0]) translate([0, 0, x - back]) linear_extrude(back - x + 0.25) polygon([[0, ridge + 0.02], [0, ridge + 0.2], [s * (half + 0.3), eaves - fall + 0.2], [s * (half + 0.3), eaves - fall + 0.02]]);
      black() rotate([90, 0, 0]) translate([0, 0, 0.25]) linear_extrude(0.07) polygon([[0, ridge - 0.22], [0, ridge + 0.24], [s * (half + 0.34), eaves - fall + 0.2], [s * (half + 0.34), eaves - fall - 0.24]]);
    }
  }
}

MAIN = 2.6;               // where the front of the main house stands
WING = 1.8;

// the main house, with two steep gables to the road, and the range behind it
house([MAIN + 0.4, 0.2], [9.8, 14.1], 4.7, 7.9, walls = "white-paint", roof = "slate", along = "y", base = FOOT);
house([9, 2], [22, 14], 4.4, 7.4, walls = "white-paint", roof = "slate", along = "x", base = FOOT);
front_gable(MAIN, 3, 2.7, 4.6, 8.3, 6.3);
front_gable(MAIN, 10.9, 2.6, 4.6, 7.9, 6.3);
front(MAIN, 5, 3.5) sash(0.6, 1.3);
front(MAIN, 10.9, 4.3) sash(0.8, 1.4);

// the bay of two storeys on the nearer gable, with a small gable of its own and windows on both sides
front_gable(0.9, 2.6, 1.5, 5, 6.7, MAIN + 0.6);
for (z = [0.7, 3.4]) {
  front(0.9, 2.6, z) sash(1.9, z < 1 ? 1.9 : 1.5, 2);
  translate([1.75, 1.1, z]) sash(0.95, z < 1 ? 1.9 : 1.5);
  translate([1.75, 4.1, z]) rotate(180) sash(0.95, z < 1 ? 1.9 : 1.5);
}

// the lower wing at the near end, with the way in under a small gable
house([WING, -8.4], [8.2, 0.4], 4, 6.9, walls = "white-paint", roof = "slate", along = "y", base = FOOT);
front_gable(WING - 0.05, -3.2, 0.95, 4.5, 5.9, 4);
front(WING - 0.05, -3.2, 3) sash(0.95, 1.4);
front(WING, -3.2, 0) { black() box([-0.62, -0.03, -0.1], [0.62, 0.02, 2.3]); material("dark-timber") box([-0.5, -0.05, 0], [0.5, 0, 2.15]); }
material("weathered-stone") box([WING - 1.2, -4.2, FOOT], [WING, -2.2, -0.05]);

// the glazed room against the front, under a roof that slopes down to the road
GLASS = [-0.9, 5.5];
white() box([GLASS[0], GLASS[1], FOOT], [MAIN, 14.1, 0.6]);
material("shadow") box([GLASS[0] + 0.06, GLASS[1] + 0.06, 0.6], [MAIN, 14.04, 2.3]);
white() {
  for (y = [GLASS[1] : 0.86 : 14.1]) box([GLASS[0], y, 0.6], [GLASS[0] + 0.1, y + 0.1, 2.35]);
  for (x = [GLASS[0] : 0.85 : MAIN]) box([x, GLASS[1], 0.6], [x + 0.1, GLASS[1] + 0.1, 2.35]);
  for (z = [0.6, 1.75, 2.27]) { box([GLASS[0] - 0.02, GLASS[1], z], [GLASS[0] + 0.1, 14.1, z + 0.09]); box([GLASS[0], GLASS[1] - 0.02, z], [MAIN, GLASS[1] + 0.1, z + 0.09]); }
  translate([0, 14.08, 0]) rotate([90, 0, 0]) linear_extrude(14.08 - GLASS[1]) polygon([[GLASS[0], 2.33], [MAIN + 0.1, 2.33], [MAIN + 0.1, 3.85]]);
}
material("slate") translate([0, 14.35, 0]) rotate([90, 0, 0]) linear_extrude(14.6 - GLASS[1]) polygon([[GLASS[0] - 0.3, 2.25], [MAIN + 0.1, 3.88], [MAIN + 0.1, 4.02], [GLASS[0] - 0.3, 2.4]]);

for (y = [0.8, 13.3]) translate([6.4, y, 7.2]) chimney([0.7, 1.3], 2, stone = "white-paint", pots = 3);
for (x = [11.5, 14.5, 17.5, 20.5]) translate([x, 2, 0]) { translate([0, 0, 0.8]) sash(1, 1.4); translate([0, 0, 3]) sash(0.9, 1.1); }

// the board with its name, beside the road
translate([-5.6, 5, 0]) rotate(20) {
  black() for (x = [-1.15, 1.15]) box([x - 0.05, -0.05, FOOT], [x + 0.05, 0.05, 0.6]);
  black() box([-1.2, -0.05, -1.1], [1.2, 0.05, 0.62]);
  white() box([-1.08, -0.07, -0.98], [1.08, 0.07, 0.5]);
  // its lines of letters, too small to read from the map
  for (row = [[0.24, 0.8, 0.13], [0, 0.6, 0.13], [-0.24, 0.85, 0.07], [-0.4, 0.7, 0.07], [-0.56, 0.8, 0.07], [-0.74, 0.4, 0.07]], side = [-1, 1], k = [0 : 6]) black()
    translate([-row[1] + k * row[1] * 2 / 7, side * 0.07 - 0.005, row[0]]) cube([row[1] * (0.17 + 0.08 * ((k * 5) % 3) / 2), 0.01, row[2]]);
}


// the fence between the garden and the road. Zero is higher than the road
function road(y) = -2.62 + 0.019 * (y + 14);
material("dark-timber") for (y = [-26 : 2 : 2]) {
  box([-6.86, y - 0.05, road(y) - 0.6], [-6.76, y + 0.05, road(y) + 1.05]);
  if (y < 2) for (z = [0.35, 0.65, 0.95]) hull() { box([-6.9, y, road(y) + z], [-6.86, y + 0.02, road(y) + z + 0.1]); box([-6.9, y + 1.98, road(y + 2) + z], [-6.86, y + 2, road(y + 2) + z + 0.1]); }
}

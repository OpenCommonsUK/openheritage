use <openheritage-1.scad>

// Stackhoull Stores and the post office: a long white house under slate, with flat-roofed store rooms behind and porches in
// front. Zero is the middle of the outline on OpenStreetMap, and x runs towards the east-south-east. Heights are judged
// from photographs.

WALLS = "white-render";

module sash(wide = 0.9, high = 1.1) opening("flat", wide, high, depth = 0.15, fill = "sash-window", sides = WALLS);

openings() {
  union() {
    house([-9.8, -4.1], [-1.4, 2.0], 2.8, 4.9, walls = WALLS, roof = "slate");
    house([-1.45, -3.6], [9.8, 2.4], 2.7, 4.6, walls = WALLS, roof = "slate");
    house([-9.0, 1.9], [-1.4, 6.2], 2.4, 3.3, walls = WALLS, roof = "lead");
    house([-1.45, 2.3], [9.8, 6.2], 2.4, 3.2, walls = WALLS, roof = "lead");
    house([-6.6, -5.4], [-3.7, -4.0], 2.2, 3.1, walls = WALLS, roof = "slate", along = "y", overhang = 0.12);
    house([2.8, -6.2], [5.9, -3.5], 2.3, 3.4, walls = WALLS, roof = "slate", along = "y", overhang = 0.12);
  }
  for (x = [-8.2, -2.4, 0.6, 7.8]) stand([-9.8, x < -1.45 ? -4.1 : -3.6], [9.8, x < -1.45 ? -4.1 : -3.6]) translate([x + 9.8, 0, 0.9]) sash();
  stand([2.8, -6.2], [5.9, -6.2]) translate([1.55, 0, 0]) opening("flat", 1.1, 2.1, depth = 0.15, fill = "teal-paint", sides = WALLS);
  stand([-6.6, -5.4], [-3.7, -5.4]) translate([1.45, 0, 0.9]) sash(1.6, 1.0);
}
for (x = [-9.4, -1.45, 9.4]) translate([x, x < 0 ? -1.0 : -0.6, x < 0 ? 4.4 : 4.1]) chimney([0.45, 0.8], 1.2, stone = WALLS, pots = 1);

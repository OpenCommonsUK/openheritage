use <openheritage-1.scad>

// The community hall and, behind it, the primary school: grey and white ranges under slate. Zero is the middle of the hall's
// outline on OpenStreetMap, x runs east-south-east, and the school is the part to the south. Heights and windows are judged
// from a photograph from the air.

WALLS = "white-render";
HALL = "concrete";

module sash(wide = 0.9, high = 1.3, sides = WALLS) opening("flat", wide, high, depth = 0.15, fill = "sash-window", sides = sides);

// The hall, with its row of tall windows to the north
openings() {
  union() {
    house([-5.2, 1.0], [10.4, 8.7], 4.4, 6.6, walls = HALL, roof = "slate");
    house([-10.4, 1.1], [-5.1, 8.7], 3.0, 5.0, walls = HALL, roof = "slate");
    house([-8.2, -2.1], [10.4, 1.2], 2.7, 3.6, walls = HALL, roof = "lead");
    house([-5.0, -8.7], [5.1, 1.0], 3.0, 5.2, walls = HALL, roof = "slate", along = "y");
  }
  for (x = [-3.4 : 1.9 : 8.2]) stand([10.4, 8.7], [-5.2, 8.7]) translate([10.4 - x, 0, 1.1]) opening("flat", 0.8, 2.6, depth = 0.15, fill = "leaded-panes", sides = HALL);
  stand([-5.0, -8.7], [-5.0, 1.0]) translate([3.6, 0, 1.0]) sash(sides = HALL);
}

// The school
openings() {
  union() {
    house([-6.3, -24.9], [15.2, -16.0], 3.2, 5.6, walls = WALLS, roof = "slate");
    house([-9.6, -30.3], [2.5, -20.0], 3.2, 6.4, walls = WALLS, roof = "slate", along = "y");
    house([-13.9, -15.3], [-4.1, -10.2], 3.0, 4.6, walls = WALLS, roof = "slate");
    house([-6.3, -16.2], [10.4, -10.2], 2.8, 4.0, walls = WALLS, roof = "slate");
  }
  for (x = [-3.5 : 3.2 : 13]) stand([-6.3, -24.9], [15.2, -24.9]) translate([x + 6.3, 0, 1.0]) sash();
  for (x = [-6.6, -0.6]) stand([-9.6, -30.3], [2.5, -30.3]) translate([x + 9.6, 0, 1.0]) sash(1.4, 1.6);
  for (x = [-4 : 3 : 8]) stand([10.4, -10.2], [-6.3, -10.2]) translate([10.4 - x, 0, 0.9]) sash();
  stand([15.2, -24.9], [15.2, -16.0]) translate([4.4, 0, 0]) opening("flat", 1.2, 2.3, depth = 0.15, fill = "teal-paint", sides = WALLS);
}
translate([-3.5, -28.5, 5.6]) chimney([0.6, 0.6], 1.5, stone = WALLS, pots = 2);
translate([14.6, -20.4, 5.0]) chimney([0.5, 1.0], 1.4, stone = WALLS, pots = 1);

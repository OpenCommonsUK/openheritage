use <openheritage-1.scad>

// The fire station: a gabled shed clad in green sheeting, with a tall engine door and a red door beside it in its
// north-east end. Zero is the middle of the outline on OpenStreetMap, and x runs north-east. Heights are judged from
// photographs.

WALLS = "green-paint";

openings() {
  house([-6.15, -5.6], [6.15, 5.6], 3.9, 5.7, walls = WALLS, roof = "black-boards", overhang = 0.2);
  stand([6.15, -5.6], [6.15, 5.6]) translate([7.6, 0, 0]) opening("flat", 4.2, 3.9, depth = 0.4, fill = "black-boards", sides = "red-paint");
  stand([6.15, -5.6], [6.15, 5.6]) translate([1.9, 0, 0]) opening("flat", 0.95, 2.2, depth = 0.12, fill = "red-door", sides = WALLS);
  stand([6.15, -5.6], [6.15, 5.6]) translate([3.6, 0, 1.0]) opening("flat", 1.2, 1.1, depth = 0.12, fill = "sash-window", sides = "red-paint");
}
// The concrete ramp outside the engine door
material("concrete") translate([6.1, -0.3, -0.8]) cube([5.5, 4.6, 0.86]);

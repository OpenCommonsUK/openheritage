use <openheritage-1.scad>

// Coroghon Barn: a long barn built into the slope, with two floors on the side towards the sea and one behind. It is drawn
// without its roof, as in the laser survey. x runs along it to the south-east and y to the north-east, and zero is the ground
// in front. Openings are where the official list puts them.

WALLS = "basalt-rubble";
LONG = 14.9;     // from zero to its west end
EAST = 10;
FRONT = -2.1;
BACK = 4.9;
THICK = 0.85;
TOP = 4.55;

openings() {
  union() {
    material(WALLS) {
      box([-LONG, FRONT, -0.9], [EAST, FRONT + THICK, TOP]);
      box([-LONG, BACK - THICK, -0.9], [EAST, BACK, TOP]);
      for (x = [-LONG, EAST - 0.85]) stand([x + 0.85, FRONT], [x + 0.85, BACK]) slab(0.85)
        polygon([[0, -0.9], [BACK - FRONT, -0.9], [BACK - FRONT, TOP], [(BACK - FRONT) / 2 + 0.6, TOP + 1.9], [(BACK - FRONT) / 2 - 0.7, TOP + 1.7], [0, TOP]]);
      box([-7.0, FRONT + 0.1, -0.5], [-6.3, BACK - 0.1, TOP - 0.7]);
    }
    material("timber") box([-LONG + 0.1, FRONT + 0.1, 3.45], [-6.9, BACK - 0.1, 3.6]);
    material("bare-earth") box([-6.4, FRONT + 0.1, 2.05], [-1.6, BACK - 0.1, 2.25]);
    material("bare-earth") box([5.5, FRONT + 0.1, 2.0], [EAST - 0.4, BACK - 0.1, 2.2]);
  }
  for (x = [-4.4, 1.2, 6.6]) stand([-LONG, FRONT], [LONG, FRONT]) translate([x + LONG, 0, 0]) opening("flat", 1.1, 1.75, depth = 1, sides = WALLS);
  stand([-LONG, FRONT], [LONG, FRONT]) translate([3.0, 0, 0.55]) opening("flat", 1.5, 2.1, depth = 1, sides = WALLS);
  for (x = [3.6, 8.2]) stand([-LONG, FRONT], [LONG, FRONT]) translate([x + LONG, 0, 2.55]) opening("flat", 0.2, 1.2, depth = 1, sides = WALLS);
  stand([LONG, BACK], [-LONG, BACK]) translate([LONG - 0.4, 0, 2.5]) opening("flat", 1.6, 1.95, depth = 1, sides = WALLS);
  for (x = [5.2, 8.6]) stand([LONG, BACK], [-LONG, BACK]) translate([LONG - x, 0, 2.9]) opening("flat", 0.8, 1.1, depth = 1, sides = WALLS);
}
material(WALLS) for (x = [-9.2, -1.6, 8.6]) stand([-LONG, FRONT], [LONG, FRONT]) translate([x + LONG, 0, 0]) buttress(1.2, [[1.1, 2.2]], slope = 1.3, base = -0.8);

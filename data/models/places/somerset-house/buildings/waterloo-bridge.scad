// Waterloo Bridge, from its end beside Somerset House across to the South Bank.
// x runs along the river towards the east and y away from it, as in the South Wing. The bridge crosses at a slight angle.
use <openheritage-1.scad>
MIDDLE = [-113.7, -26];  // the north end of the first span, in the middle of the road
WALL = "portland-stone";
WIDE = 25.4;
DECK = 14.62;  // the road, from the laser survey
SPANS = [0, 74.5, 152, 229, 306, 406];  // from the north end to the middle of each pier, and to the far end
WATER = 0;

// Half the height of each beam is hidden behind its curve: deep over the piers and thin in the middle of a span.
function under(t) = 12.9 - 5.4 * pow(abs(2 * t - 1), 2.2);

rotate(4.32) {
  for (i = [0 : 4]) let (from = SPANS[i], long = SPANS[i + 1] - from)
    material(WALL) for (side = [-1, 1]) translate([side * (WIDE / 2 - 4) - 3.9, -from, 0]) rotate([90, 0, 90]) linear_extrude(7.8)
      polygon(concat([[0, DECK - 0.35]], [for (k = [0 : 12]) [-long * k / 12, under(k / 12)]], [[-long, DECK - 0.35]]));
  // The deck, with a pavement on each side and a plain railing.
  material("concrete") box([-WIDE / 2 + 0.5, -406, DECK - 0.9], [WIDE / 2 - 0.5, 8, DECK - 0.3]);
  material("tarmac") box([-WIDE / 2 + 3.6, -406, DECK - 0.31], [WIDE / 2 - 3.6, 8, DECK]);
  material("york-stone") for (side = [-1, 1]) scale([side, 1, 1]) box([WIDE / 2 - 3.62, -406, DECK - 0.31], [WIDE / 2 - 0.1, 8, DECK + 0.13]);
  material(WALL) for (side = [-1, 1]) scale([side, 1, 1]) box([WIDE / 2 - 0.35, -406, DECK - 0.7], [WIDE / 2 + 0.1, 8, DECK + 0.3]);
  material("grey-paint") for (side = [-1, 1]) scale([side, 1, 1]) {
    box([WIDE / 2 - 0.2, -406, DECK + 1.1], [WIDE / 2 - 0.08, 8, DECK + 1.2]);
    for (y = [-406 : 3 : 8]) box([WIDE / 2 - 0.18, y - 0.04, DECK + 0.29], [WIDE / 2 - 0.1, y + 0.04, DECK + 1.12]);
  }
  // The piers, and the wall under the north end.
  material(WALL) for (i = [1 : 4]) translate([0, -SPANS[i], 0]) {
    box([-WIDE / 2 - 0.3, -2.4, WATER], [WIDE / 2 + 0.3, 2.4, 8.4]);
    linear_extrude(5.5) offset(r = 1.5, $fn = 16) square([WIDE + 5.5, 4], center = true);
  }
  material(WALL) box([-WIDE / 2 - 0.2, -1.5, 0], [WIDE / 2 + 0.2, 8, DECK - 0.35]);
}

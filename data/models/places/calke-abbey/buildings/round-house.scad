use <openheritage-1.scad>

// A twelve-sided shelter for animals. Plan and heights are from the laser survey, and the rest is from a photograph.
RADIUS = 3.6;             // to the corners
WALLS = 2.6;
EAVES_OUT = 4;
TIP = 6.4;
SIDES = 12;
FACE = 2 * RADIUS * sin(180 / SIDES);

module corner(i) rotate(15 + 360 / SIDES * i) translate([RADIUS, 0]) children();
openings() {
  material("mixed-stone") translate([0, 0, -0.6]) rotate(15) cylinder(r = RADIUS, h = WALLS + 0.6, $fn = SIDES);
  rotate(0) translate([0, -RADIUS * cos(15), 0]) opening("flat", 1.2, 2.1, depth = 0.5, fill = "shadow", sides = "mixed-stone");
  for (turn = [90, 180, 270]) rotate(turn) translate([0, -RADIUS * cos(15), 1.05]) opening("flat", 0.85, 1.15, depth = 0.15, fill = "shadow", sides = "timber", sill = "stone");
}
// Each window has a row of glass over wooden slats.
for (turn = [90, 180, 270]) rotate(turn) translate([0, -RADIUS * cos(15), 1.05]) material("cream-paint") {
  for (i = [-4 : 4]) box([i * 0.1 - 0.025, 0.03, 0.05], [i * 0.1 + 0.025, 0.07, 0.86]);
  box([-0.43, 0.02, 0.84], [0.43, 0.09, 0.9]);
}
material("mixed-stone") for (i = [0 : SIDES - 1]) corner(i) translate([0, 0, -0.5]) cylinder(r = 0.36, h = WALLS + 0.5, $fn = 12);
material("slate") translate([0, 0, WALLS - 0.05]) rotate(15) cylinder(r1 = EAVES_OUT, r2 = 0.05, h = TIP - WALLS, $fn = SIDES);
// Lead over the joints of the roof.
material("lead") for (i = [0 : SIDES - 1]) corner(i) translate([EAVES_OUT - RADIUS, 0, WALLS]) rotate(180) rotate([0, -atan2(TIP - WALLS, EAVES_OUT), 0]) translate([0, -0.11, 0]) cube([norm([TIP - WALLS, EAVES_OUT]) - 0.1, 0.22, 0.05]);
// The broken wall that joins it on the north side
material("mixed-stone") { hull() { box([2.2, 3.1, -0.6], [2.7, 3.6, 1.35]); box([4, 5.4, -0.6], [4.5, 5.9, 1.1]); } hull() { box([4, 5.4, -0.6], [4.5, 5.9, 0.8]); box([4.9, 7, -0.6], [5.4, 7.5, 0.45]); } }

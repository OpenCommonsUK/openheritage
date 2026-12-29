use <openheritage-1.scad>
// The road bridge of 1958. x is along the bridge towards the east bank and y to the north side, in metres from the middle of
// the bridge. Heights are metres above sea level, and the last line takes 13.8 from them. The deck is measured from the laser
// survey of 2021.

HALF = 47;    // half of the span
WIDE = 6;   // half of the width

function road(x) = 13.85 - 0.75 * (x / 50) ^ 2;
function under(x) = 11.6 - 7.6 * (x / HALF) ^ 2;

module strip(from, to, n, above, below) polygon(concat(
  [for (i = [0 : n]) let (x = from + (to - from) * i / n) [x, road(x) + above]],
  [for (i = [n : -1 : 0]) let (x = from + (to - from) * i / n) [x, below == undef ? under(x) : road(x) + below]]));

// The half of a round shape that is on the side towards the sea
module half_round(r) intersection() {
  circle(r = r, $fn = 48);
  translate([-r, 0]) square([2 * r, r]);
}

translate([0, 0, -13.8]) {
  material("concrete") {
    translate([0, WIDE, 0]) rotate([90, 0, 0]) linear_extrude(2 * WIDE) strip(-50, 50, 20, -0.05, -0.75);
    // The arch, made of ribs, and the uprights that stand on it
    for (y = [-4.8, -1.6, 1.6, 4.8]) translate([0, y + 0.45, 0]) rotate([90, 0, 0]) linear_extrude(0.9)
      polygon(concat([for (i = [0 : 20]) let (x = -HALF + i * HALF / 10) [x, min(under(x) + 1.2, road(x) - 0.5)]],
        [for (i = [20 : -1 : 0]) let (x = -HALF + i * HALF / 10) [x, under(x)]]));
    for (x = [-42 : 7 : 42]) if (abs(x) > 15) for (y = [-4.8, -1.6, 1.6, 4.8])
      box([x - 0.25, y - 0.3, under(x) + 1], [x + 0.25, y + 0.3, road(x) - 0.6]);
  }
  material("tarmac") translate([0, 4.6, 0]) rotate([90, 0, 0]) linear_extrude(9.2) strip(-50, 50, 20, 0.02, -0.1);
  material("rock-faced-stone") for (s = [-1, 1]) box([s * 50 - 3.2, -WIDE - 0.3, -4], [s * 50 + 3.2, WIDE + 0.3, 12.6]);
  // A round bay to look out from at each end, on the side towards the sea
  for (at = [[-53.3, 5.4], [55.5, 6.3]]) translate([at[0], at[1], 0]) {
    material("rock-faced-stone") translate([0, 0, -4]) linear_extrude(16.9) half_round(5.5);
    material("paving") translate([0, 0, 12.8]) linear_extrude(0.2) half_round(5.1);
    material("concrete") translate([0, 0, 12.8]) linear_extrude(1.25) difference() {
      half_round(5.6);
      translate([0, -0.1]) half_round(5.1);
    }
  }
  // Lamp posts
  material("grey-paint") for (x = [-36, -12, 12, 36], s = [-1, 1]) {
    bar([x, s * 5.6, road(x)], [x, s * 5.6, road(x) + 6], 0.07);
    bar([x, s * 5.6, road(x) + 6], [x, s * 4.6, road(x) + 6.2], 0.05);
  }
  // Pale railings of flat bars
  material("cladding") for (s = [-1, 1]) {
    for (i = [0 : 19]) let (a = -47.5 + i * 4.75, b = a + 4.75) {
      bar([a, s * 5.8, road(a) + 1.1], [b, s * 5.8, road(b) + 1.1], 0.09);
      bar([a, s * 5.8, road(a) + 0.15], [b, s * 5.8, road(b) + 0.15], 0.06);
      for (j = [0 : 14]) let (x = a + j * 4.75 / 15) box([x - 0.07, s * 5.8 - 0.03, road(x) + (j % 5 == 0 ? -0.05 : 0.15)], [x + 0.07, s * 5.8 + 0.03, road(x) + 1.1]);
    }
  }
}

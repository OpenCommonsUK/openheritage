use <openheritage-1.scad>

// The plain railings between Jean Tijou's screens, at the river end of the Privy Garden at Hampton Court Palace.
//
// Metres. y runs north, up the garden to the palace, and x runs east. Zero is the statue. The line of the screens is measured from
// the laser survey of 2017. Numbers are the same as in tijou-screens.scad.

IRON = "concrete";           // painted pale grey
STONE = "weathered-stone";
ROUND = 21.6;            // the radius of the half circle
HIGH = 2.3;              // of the railings
PANEL = 2.4;             // the width of each gilded panel
POST = 0.62;             // and of the open iron posts beside it
APART = 7.4;             // from one panel to the next
FIRST = 4.6;             // from the middle of the curve to the first

arc = PI * ROUND / 2;    // a quarter circle on each side, then the line that runs out to the terrace
OUT = [[-21.6, 0], [-28, 0], [-33, 1.6], [-37.5, 5.5], [-41, 12]];
// The place and direction at a distance along the west side
function spot(d) = d < arc ? let (a = d / ROUND * 180 / PI) [[-ROUND * sin(a), -ROUND * cos(a)], 180 - a]
  : let (e = d - arc, run = [for (i = 0, s = 0; i < len(OUT) - 1; s = s + norm(OUT[i + 1] - OUT[i]), i = i + 1) s],
      i = max([for (k = [0 : len(run) - 1]) if (run[k] <= e) k]), way = (OUT[i + 1] - OUT[i]) / norm(OUT[i + 1] - OUT[i]))
    [OUT[i] + way * (e - run[i]), atan2(way[1], way[0])];

LIFT = 0.28;             // how far the stone plinth stands above the gravel

translate([0, 0, LIFT]) for (east = [0, 1]) mirror([east, 0, 0]) {
  stops = concat([0.3], [for (i = [0 : 5]) each [FIRST + i * APART - PANEL / 2 - POST, FIRST + i * APART + PANEL / 2 + POST]], [arc + 27]);
  for (i = [0 : 2 : 12]) let (n = max(1, round((stops[i + 1] - stops[i]) / 2.7))) for (k = [0 : n - 1]) {
    a = spot(stops[i] + k * (stops[i + 1] - stops[i]) / n)[0];
    b = spot(stops[i] + (k + 1) * (stops[i + 1] - stops[i]) / n)[0];
    material(IRON) railings(a, b, HIGH, 0.2, 3.2);
    material(STONE) stand(a, b) {
      box([-0.1, -0.16, -0.9], [norm(b - a) + 0.1, 0.22, 0.12]);
      box([-0.1, -0.26, -0.9], [norm(b - a) + 0.1, 0.32, -0.04]);
    }
  }
}

// Plain iron railings along the ground, with a taller spike at each post
module railings(from, to, high, step = 0.17, post = 2.4) stand(from, to) let (long = norm(to - from), n = max(1, round(long / step)), m = max(1, round(long / post))) {
  for (z = [0.12, high - 0.2]) box([0, 0, z], [long, 0.04, z + 0.045]);
  for (i = [0 : n]) translate([i * long / n, 0.02, 0]) rotate(45) cylinder(r1 = 0.018, r2 = 0.012, h = high, $fn = 3);
  for (i = [0 : m]) translate([i * long / m, 0.02, 0]) {
    rotate(45) cylinder(r = 0.05, h = high + 0.1, $fn = 4);
    translate([0, 0, high + 0.08]) turned([[0.03, 0], [0.07, 0.06], [0.01, 0.28]], 4);
  }
}

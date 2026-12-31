// The cream building beside the road with CHEDDAR in tall letters. x runs along its front, from the south-west corner,
// and y goes back into the hill. Lengths are in metres, and zero is the road at that corner.

use <openheritage-1.scad>

LONG = 8.4;     // OpenStreetMap's outline
DEEP = 4.3;
LOW = 3.2;      // laser survey: the lower roof is at 34.1 m above the sea, and the road at 30.9
HIGH = 4.65;    // the upper roof is at 35.2 to 35.9, under trees. This fits the letters in the photograph
BACK = 1.5;     // how far the upper storey stands back, from the laser points
WALL = "warm-cream-paint";
FRONT = [[0, 0], [LONG, 0]];

module lines(points, w = 0.24) for (k = [0 : len(points) - 2]) hull() for (p = [points[k], points[k + 1]])
  translate(p) circle(d = w, $fn = 8);
// each letter is one unit high and drawn as strokes in a box `w` wide
module letter(c, h, w = 0.72) {
  l = 0.13; r = w - 0.13; b = 0.13; t = h - 0.13; m = h / 2;
  curve = [for (a = [90 : -30 : -90]) [r - 0.35 + 0.35 * cos(a), m + (m - b) * sin(a)]];
  if (c == "C") lines([for (a = [50 : 26 : 310]) [w / 2 + (w / 2 - l) * cos(a), m + (m - b) * sin(a)]]);
  if (c == "H") { lines([[l, b], [l, t]]); lines([[r, b], [r, t]]); lines([[l, m], [r, m]]); }
  if (c == "E") { lines([[r, t], [l, t], [l, b], [r, b]]); lines([[l, m], [r - 0.08, m]]); }
  if (c == "D") lines(concat([[l, t]], curve, [[l, b], [l, t]]));
  if (c == "A") { lines([[l, b], [w / 2, t], [r, b]]); lines([[l + 0.12, h * 0.34], [r - 0.12, h * 0.34]]); }
  if (c == "R") {
    lines(concat([[l, b], [l, t]], [for (a = [90 : -45 : -90]) [r - 0.3 + 0.3 * cos(a), h * 0.72 + (t - h * 0.72) * sin(a)]], [[l, h * 0.46]]));
    lines([[w / 2, h * 0.46], [r, b]]);
  }
}

openings() {
  material(WALL) union() {
    translate([0, 0, -1]) linear_extrude(LOW + 1) union() {
      polygon([[0, 0.5], [3.7, 0.5], [3.7, 0], [4.6, 0], [4.6, 0.9], [5.5, 0.4], [LONG, 0], [LONG, DEEP], [0, DEEP]]);
      translate([5.6, 0.95]) circle(r = 0.85, $fn = 24);  // the round corner beside the door
    }
    box([0.2, BACK, 0], [LONG - 0.05, DEEP, HIGH]);
  }
  stand([0, 0.5], [3.7, 0.5]) for (x = [0.4, 1, 2.5, 3.1]) translate([x + 0.1, 0, 1.75])
    opening("flat", 0.28, 0.75, fill = "window-glass", sides = WALL, sill = WALL);
  stand([5.5, 0.4], [LONG, 0]) translate([1.9, 0, 1.75]) opening("flat", 0.75, 0.5, fill = "window-glass", sides = WALL, sill = WALL);
  stand([4.55, 0.9], [5, 0.9]) translate([0.25, 0, 0]) opening("flat", 0.5, 2.1, fill = "white-door", sides = WALL);
  stand([0, BACK], [LONG, BACK]) for (x = [1.2, 2.6, 3.4, 5.6, 6.4, 7.3]) translate([x, 0, LOW + 0.5])
    opening("flat", 0.7, 0.45, fill = "window-glass", sides = WALL);
}
// the flat roofs, and the thin edge that stands out all round them
material("weathered-lead") {
  translate([0, 0, LOW]) linear_extrude(0.1) polygon([[-0.15, 0.3], [3.6, 0.3], [3.6, -0.2], [LONG + 0.1, -0.2], [LONG + 0.1, BACK + 0.1], [-0.15, BACK + 0.1]]);
  box([0.12, BACK - 0.08, HIGH], [LONG + 0.03, DEEP + 0.05, HIGH + 0.12]);
}
stand([0, BACK], [LONG, BACK]) for (k = [0:6]) translate([0.55 + k * 1.08, 0, LOW + 0.14]) {
  material("fresh-white-paint") slab(0, 0.14) offset(0.035) letter("CHEDDAR"[k], 1.38, 0.92);
  material("bright-orange-brick") slab(0, 0.18) letter("CHEDDAR"[k], 1.38, 0.92);
}

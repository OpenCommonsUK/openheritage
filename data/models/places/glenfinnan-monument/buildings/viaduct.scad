// Glenfinnan Viaduct: 21 arches of concrete on a curve. x runs along the middle of it, about east, and y is the outside of the
// curve, up the glen. Zero is the floor of the glen under the middle arch.

use <openheritage-1.scad>

RADIUS = 238.8;          // 12 chains is written down, 241.4 m. This is what the outline on OpenStreetMap fits best
SPAN = 15.24;            // 50 feet, the same on both sides, because the piers take up the curve
PIER = 1.83;             // 6 feet at the top
KING = 4.57;             // 15 feet, a guess: the two thicker piers
KINGS = [8, 13];         // counted from either end
SPANS = 21;
RAIL = 30;               // 100 feet above the river
CROWN = RAIL - 1.9;      // underside of the arches. Read off a photograph, against the width of a span
WIDE = 6.1;              // 20 feet over the parapets, 18 feet between them
ABUTMENT = 10;           // what is left of the 380 m at each end
PARAPET = 1.3;           // above the rails, so that 3.2 m of concrete stands over each arch, as in photographs
WALL = 0.3;
RING = 0.65;             // the band round each arch
REFUGE = [2.1, 0.16, 1.5]; // the blocks on every other pier where a person can stand clear of a train: wide, out, high
BATTER = 0.02;           // how much each side of a pier leans in
// Height of the ground at each end of each span, from the west, from the national heights
GROUND = [19.5, 17, 15, 12.8, 10.4, 7.6, 4.8, 3, 1.6, 0.6, 0.2, 0.2, 0.4, 0.8, 1.2, 2.6, 5, 7.8, 10.8, 14, 17.4, 20.8];

SPRING = CROWN - SPAN / 2;
LEDGE = 0.16;            // how far a pier stands out below the arches
function is_king(i) = i == KINGS[0] || i == KINGS[1];
function thick(i) = i == 0 || i == SPANS ? 0 : is_king(i) ? KING : PIER;
// Degrees along the curve from its west end to the middle of pier i
span_turn = 2 * asin(SPAN / 2 / RADIUS);
function pier_turn(i) = thick(i) / RADIUS * 180 / PI;
function to_pier(i) = i <= 0 ? 0 : to_pier(i - 1) + pier_turn(i - 1) / 2 + span_turn + pier_turn(i) / 2;
HALF = to_pier(SPANS) / 2;

// Puts something at an angle along the curve, facing out from it. 0 is the middle.
module on_curve(turn) translate([0, -RADIUS, 0]) rotate(-turn) translate([0, RADIUS, 0]) children();
function at(turn, out = 0) = [(RADIUS + out) * sin(turn), (RADIUS + out) * cos(turn) - RADIUS];

module concrete() material("weathered-concrete") children();

// One straight span, from the crown of its arch to the deck.
module span(i) on_curve(to_pier(i) + pier_turn(i) / 2 + span_turn / 2 - HALF) concrete()
  translate([0, WIDE / 2 - (RADIUS - RADIUS * cos(span_turn / 2)), 0]) rotate([90, 0, 0]) linear_extrude(WIDE) difference() {
    translate([-SPAN / 2 - 0.02, SPRING]) square([SPAN + 0.04, RAIL - 0.3 - SPRING]);
    translate([0, SPRING]) circle(SPAN / 2, $fn = 36);
  }
// The band round the edge of each arch, which stands out a little from the wall
module band(i) on_curve(to_pier(i) + pier_turn(i) / 2 + span_turn / 2 - HALF) concrete() for (side = [-1, 1])
  translate([0, side * WIDE / 2 + 0.07 - (RADIUS - RADIUS * cos(span_turn / 2)), SPRING]) rotate([90, 0, 0])
    linear_extrude(0.14) intersection() {
      difference() { circle(SPAN / 2 + RING, $fn = 36); circle(SPAN / 2, $fn = 36); }
      translate([-SPAN / 2 - PIER / 2, 0]) square([SPAN + PIER, SPAN]);
    }

// The plan of a pier, wider on the outside of the curve, grown by `more` all round.
module pier_plan(i, more = 0) {
  half = pier_turn(i) / 2;
  out = WIDE / 2 + more;
  side = more;
  polygon([for (s = [[-1, -1], [1, -1], [1, 1], [-1, 1]]) let (p = at(s[0] * half, s[1] * out)) [p[0] + s[0] * side, p[1]]]);
}
module pier(i) on_curve(to_pier(i) - HALF) concrete() {
  foot = GROUND[i] - 1;
  high = SPRING - foot;
  more = high * BATTER;
  hull() {
    translate([0, 0, SPRING - 0.01]) linear_extrude(0.01) pier_plan(i, LEDGE);
    translate([0, 0, foot]) linear_extrude(0.01) pier_plan(i, more + LEDGE);
  }
  translate([0, 0, SPRING - 0.02]) linear_extrude(RAIL - 0.3 - SPRING) pier_plan(i);
  // on every other pier a flat strip that runs up the wall to a block in the parapet, where a person can stand clear of a train
  if (i % 2 == 1) for (side = [0, 1]) mirror([0, side, 0]) {
    top = RAIL + PARAPET + 0.14;
    box([-REFUGE[0] / 2 + 0.12, WIDE / 2 - WALL, SPRING - 0.5], [REFUGE[0] / 2 - 0.12, WIDE / 2 + 0.06, top - 0.5]);
    box([-REFUGE[0] / 2, WIDE / 2 - WALL, top - REFUGE[2]], [REFUGE[0] / 2, WIDE / 2 + REFUGE[1], top]);
  }
}
module abutment(side) let (long = ABUTMENT / RADIUS * 180 / PI, foot = side < 0 ? GROUND[0] - 6 : GROUND[SPANS] - 6)
  concrete() translate([0, 0, foot]) linear_extrude(RAIL - 0.3 - foot)
    polygon([for (s = [[0, -1], [1, -1], [1, 1], [0, 1]]) at(side * (HALF + s[0] * long - 0.01), s[1] * WIDE / 2)]);

// Something that follows the whole curve: `out` from its middle, between two heights
END = HALF + ABUTMENT / RADIUS * 180 / PI;
STEPS = 46;
module along(from, to, low, high) translate([0, 0, low]) linear_extrude(high - low) polygon([
  for (i = [0 : STEPS]) at(-END + 2 * END * i / STEPS, from),
  for (i = [STEPS : -1 : 0]) at(-END + 2 * END * i / STEPS, to)
]);

// Lime that has run down from the joints, white, and soot and weather, nearly black: thin strips on the faces of the walls and piers.
// Where each one is, is made up, but photographs show them on every span
module run(x, y, top, foot, wide, black, lean = 0) material(black ? "dark-sandstone" : "white-paint")
  polyhedron([[x - wide / 2, y + 0.012, top], [x + wide / 2, y + 0.012, top], [x + wide / 5, y + lean + 0.012, foot], [x - wide / 5, y + lean + 0.012, foot], [x, y - 0.1, (top + foot) / 2]],
    [[0, 1, 2, 3], [1, 0, 4], [2, 1, 4], [3, 2, 4], [0, 3, 4]]);
module stains(i) let (r = rands(0, 1, 60, 100 + i), sag = RADIUS - RADIUS * cos(span_turn / 2)) for (side = [0, 1]) {
  on_curve(to_pier(i) + pier_turn(i) / 2 + span_turn / 2 - HALF) translate([0, side ? 0 : -sag, 0]) mirror([0, side, 0]) translate([0, side ? sag : 0, 0])
    for (k = [0 : 6]) let (n = side * 25 + k * 3, x = (r[n] - 0.5) * SPAN * 0.97, clear = SPRING + sqrt(max(0, pow(SPAN / 2 + RING, 2) - x * x)), top = RAIL - 0.35)
      if (top - clear > 0.4) run(x, WIDE / 2 + (side ? -sag : 0), top, max(clear, top - 0.8 - 5 * r[n + 1]), 0.1 + 0.3 * r[n + 2] * (k % 3 == 0 ? 2 : 1), k % 3 == 0);
  if (i > 0) on_curve(to_pier(i) - HALF) mirror([0, side, 0]) for (k = [0 : 4]) let (n = side * 15 + k * 3, high = SPRING - GROUND[i], long = min(high * 0.95, 0.8 + 9 * r[n + 1] * r[n + 1]), x = (r[n] - 0.5) * thick(i) * 0.85)
    run(x, WIDE / 2 + LEDGE + 0.004, SPRING - 0.1, SPRING - long, 0.05 + 0.15 * r[n + 2] * r[n + 1], k % 3 == 1, long * BATTER);
}

part("arches") {
  for (i = [0 : SPANS - 1]) stains(i);
  for (i = [0 : SPANS - 1]) { span(i); band(i); }
  for (i = [1 : SPANS - 1]) pier(i);
  for (side = [-1, 1]) abutment(side);
  concrete() for (side = [-1, 1]) along(side * (WIDE / 2 - WALL), side * WIDE / 2, RAIL - 0.35, RAIL + PARAPET);
  // the top of each parapet, black with weather
  material("dark-sandstone") for (side = [-1, 1]) along(side * (WIDE / 2 - WALL) - side * 0.01, side * (WIDE / 2 + 0.02), RAIL + PARAPET - 0.6, RAIL + PARAPET + 0.02);
}
part("track") {
  material("ballast") along(-WIDE / 2 + WALL, WIDE / 2 - WALL, RAIL - 0.4, RAIL - 0.13);
  material("dark-timber") for (t = [-END + 0.1 : 0.27 : END - 0.1]) on_curve(t) box([-0.13, -1.3, RAIL - 0.2], [0.13, 1.3, RAIL - 0.1]);
  material("rail") for (side = [-1, 1]) along(side * 0.7525 - 0.035, side * 0.7525 + 0.035, RAIL - 0.15, RAIL);
}

// The line where it goes on from each end, along the banks: x, y and the height that the ground has on the national map, every
// 15 m along the line on OpenStreetMap. The banks themselves are made with the ground, by `bridges` in place.json
EAST = [[165, -68, 23.5], [169.9, -73.8, 24.5], [179.4, -85.4, 25.4], [188.2, -97.6, 25.3], [196.3, -110.2, 24.6], [204.2, -122.9, 24.4],
  [211.8, -135.9, 24.6], [217.8, -149.6, 25.3], [222.9, -163.7, 26.7], [227, -178.1, 28.5], [230.7, -192.7, 30.9]];
WEST = [[-167, -66.5, 19.6], [-172.1, -71.4, 20.6], [-182.6, -82.1, 22.8], [-192.4, -93.5, 24.9], [-201.7, -105.2, 26.9], [-210.8, -117.1, 29.1],
  [-219.2, -129.6, 31.4]];
module line_on(points) for (i = [0 : len(points) - 2]) let (a = points[i], b = points[i + 1], way = atan2(b[1] - a[1], b[0] - a[0]),
    long = norm([b[0] - a[0], b[1] - a[1]])) translate([a[0], a[1], 0]) rotate(way) {
  material("ballast") box([-0.1, -1.9, RAIL - 0.5], [long + 0.1, 1.9, RAIL - 0.13]);
  material("dark-timber") for (x = [0.35 : 0.7 : long]) box([x - 0.13, -1.3, RAIL - 0.2], [x + 0.13, 1.3, RAIL - 0.1]);
  material("rail") for (side = [-1, 1]) box([-0.02, side * 0.7525 - 0.035, RAIL - 0.15], [long + 0.02, side * 0.7525 + 0.035, RAIL]);
}
part("banks") {
  line_on(EAST);
  line_on(WEST);
}

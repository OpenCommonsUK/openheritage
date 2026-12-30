// The great court of Somerset House: its paving over the cellars, the light wells round it, the statue and the fountain.
// x runs along the river towards the east and y away from it, as in the South Wing. 0, 0 is under the middle of its dome.
use <openheritage-1.scad>
WALL = "portland-stone";
CARVED = "carved-grey-stone";

// Metres above the sea, from the laser survey and from photographs scaled to it.
LOW = 0;  // where walls begin, below the pavement of the Embankment
MIDDLE = [0, 48];  // where this file has its zero, in the middle of the fountain
EDGE = 26.8;  // the paving runs from here on the west to here on the east
SOUTH = 13.1;
NORTH = 84.4;
LEVEL = [13.85, 14.3];  // the paving rises gently from south to north
WELL = 9.6;  // the floor of the light wells
ROAD = 15.35;  // the paving between the court and the way in from the Strand
RAMP = [5.6, 10.6];  // the two ramps between them
function level(y) = LEVEL[0] + (LEVEL[1] - LEVEL[0]) * (y - SOUTH) / (NORTH - SOUTH);

// A sheet of paving that follows the slope of the court.
module sheet(from, to, up, stone) material(stone) translate([from[0], 0, 0]) rotate([90, 0, 90]) linear_extrude(to[0] - from[0])
  polygon([[from[1], level(from[1]) - 0.3], [to[1], level(to[1]) - 0.3], [to[1], level(to[1]) + up], [from[1], level(from[1]) + up]]);
translate([-MIDDLE[0], -MIDDLE[1], 0]) {
  // The cellars under the paving, with an arch on every side for each bay.
  openings() {
    material("stained-grey-stone") translate([-EDGE, 0, 0]) rotate([90, 0, 90]) linear_extrude(2 * EDGE)
      polygon([[SOUTH, LOW], [NORTH, LOW], [NORTH, LEVEL[1] - 0.05], [SOUTH, LEVEL[0] - 0.05]]);
    for (side = [[[-EDGE, SOUTH], [EDGE, SOUTH]], [[EDGE, SOUTH], [EDGE, NORTH]], [[EDGE, NORTH], [-EDGE, NORTH]], [[-EDGE, NORTH], [-EDGE, SOUTH]]])
      let (long = norm(side[1] - side[0])) stand(side[0], side[1]) for (x = spread(0, long, round(long / 5))) translate([x, 0, WELL])
        opening("round", 2.6, 3.1, depth = 0.5, fill = "shadow", sides = "stained-grey-stone", ring = "weathered-stone", ring_width = 0.35);
  }
  material("worn-flags") for (x = [[-32.3, -EDGE], [EDGE, 32.3]]) box([x[0], 8.4, LOW], [x[1], 87.1, WELL]);
  material("worn-flags") {
    box([-EDGE - 0.1, 8.4, LOW], [EDGE + 0.1, SOUTH + 0.1, WELL]);
    box([-EDGE - 0.1, NORTH - 0.1, LOW], [EDGE + 0.1, 87.1, WELL + 1]);
  }
  sheet([-EDGE, SOUTH], [EDGE, NORTH], 0, "pale-setts");
  sheet([-11, 24], [11, 66], 0.03, "brown-setts");
  for (x = [-16, 16]) sheet([x - 0.5, 17], [x + 0.5, 80], 0.02, "paving");
  for (x = [-EDGE, EDGE - 1.6]) sheet([x, SOUTH], [x + 1.6, NORTH], 0.04, "paving");

  // The balustrades round the wells, with gaps for the bridges and the ramps.
  for (x = [-1, 1]) {
    for (y = [[SOUTH, 46.5], [49.7, NORTH]]) let (a = [x * EDGE, y[0]], b = [x * EDGE, y[1]]) parapet(x > 0 ? [a, b] : [b, a], level((y[0] + y[1]) / 2), 1.1);
    parapet(x > 0 ? [[2, SOUTH], [EDGE, SOUTH]] : [[-EDGE, SOUTH], [-2, SOUTH]], LEVEL[0], 1.1);
    parapet(x > 0 ? [[EDGE, NORTH], [RAMP[1], NORTH]] : [[-RAMP[1], NORTH], [-EDGE, NORTH]], LEVEL[1], 1.1);
    // A small bridge leads to the door in the middle of each wing.
    material("york-stone") box(x > 0 ? [EDGE - 0.1, 46.5, 13.3] : [-31.1, 46.5, 13.3], x > 0 ? [31.1, 49.7, 14.12] : [-EDGE + 0.1, 49.7, 14.12]);
    for (y = [46.5, 49.4]) parapet([[x > 0 ? EDGE : -31, y], [x > 0 ? 31 : -EDGE, y]], 14.1, 0.95, pier = 2.1);
  }
  parapet([[-RAMP[0], NORTH], [RAMP[0], NORTH]], LEVEL[1], 1.1);
  material("york-stone") box([-2, 9.3, 13.2], [2, SOUTH + 0.1, 13.92]);
  for (x = [-2, 1.75]) parapet([[x + 0.25, 9.4], [x + 0.25, SOUTH]], 13.9, 0.95, pier = 1.85);

  // The road across the north end, a metre higher, and the two ramps down from it past the statue.
  material("stained-grey-stone") box([-52, 87, LOW], [49, 98.5, ROAD - 0.1]);
  material("setts") box([-52, 87, ROAD - 0.11], [49, 98.5, ROAD]);
  for (x = [-1, 1]) {
    material("setts") translate([x > 0 ? RAMP[0] : -RAMP[1], 0, 0]) rotate([90, 0, 90]) linear_extrude(RAMP[1] - RAMP[0]) polygon([[80, 12], [87.1, 12], [87.1, ROAD], [80, level(80)]]);
    for (u = RAMP) material(WALL) translate([x * u - 0.15, 0, 0]) rotate([90, 0, 90]) linear_extrude(0.3) polygon([[80, 12], [87.1, 12], [87.1, ROAD + 1.05], [83, ROAD + 1.05], [80, level(80) + 0.7]]);
    parapet(x > 0 ? [[RAMP[1], 87], [31, 87]] : [[-31, 87], [-RAMP[1], 87]], ROAD, 1.05);
  }
  parapet([[-RAMP[0], 87], [RAMP[0], 87]], ROAD, 1.05);

  // King George the Third with Father Thames at his feet, in bronze, by John Bacon.
  translate([0, 81.4, 14.28]) {
    material(WALL) {
      box([-2, -1.5, -0.3], [2, 2.9, 0.4]);
      box([-1.55, -1.3, 0.39], [1.55, 1.4, 0.65]);
      box([-1.3, -1.1, 0.64], [1.3, 1.1, 2.7]);
      box([-1.5, -1.3, 2.69], [1.5, 1.3, 2.95]);
    }
    translate([-0.35, 0, 2.93]) {
      figure([0, 0, 0], 2.9, "bronze");
      material("bronze") {
        bar([0.15, 0, 2], [1.1, -0.1, 1.45], 0.2);
        bar([1.1, -0.1, 0], [1.05, -0.1, 1.75], 0.12);
        hull() { box([0.6, -0.7, 0], [1.6, 0.6, 0.15]); box([0.9, -0.4, 0.5], [1.3, 0.3, 0.7]); }  // the lion
      }
    }
    material("bronze") {
      hull() { box([-1.4, -2.2, 0.4], [1.2, -1.4, 0.6]); box([0.1, -2, 1], [0.9, -1.5, 1.2]); }
      hull() { box([0.2, -2.05, 1], [1, -1.45, 1.2]); box([0.4, -1.95, 1.75], [0.95, -1.55, 1.85]); }
      translate([0.7, -1.75, 2.05]) sphere(0.24, $fn = 8);
      bar([0.4, -1.8, 1.6], [-0.9, -1.8, 0.95], 0.2);
      translate([-1.2, -1.8, 0.8]) rotate([0, -60, 0]) cylinder(r1 = 0.16, r2 = 0.34, h = 0.8, $fn = 8);  // the urn that the river runs from
    }
  }

  // The fountain: 55 jets that rise straight out of the paving.
  for (i = [0 : 4], j = [0 : 10]) translate([-6 + i * 3, 30 + j * 3, level(30 + j * 3)]) {
    material("white-water") turned([[0.13, 0], [0.05, 0.12], [0.035, 0.6], [0.07, 0.9 + (i * 7 + j * 5) % 4 * 0.12], [0.02, 1.1 + (i * 7 + j * 5) % 4 * 0.15]], 6);
  }
  for (y = [18, 33, 63, 78], x = [-1, 1]) lamp([x * 24.6, y, level(y)], 4.2);
  for (x = [-12.5, 12.5], y = [88.2]) lamp([x, y, ROAD], 4);
}

// A balustrade that is seen from some way off: plain three-sided balusters between a foot and a rail, with a pier about every `pier`.
module parapet(path, from, high = 0.95, pier = 3.6, gap = 0.55, stone = WALL) material(stone) for (i = [0 : len(path) - 2])
  let (a = path[i], b = path[i + 1], long = norm(b - a), piers = max(1, round(long / pier)), one = long / piers, count = floor((one - 0.75) / gap))
  stand(a, b) translate([0, 0, from]) {
    box([-0.1, -0.05, -0.05], [long + 0.1, 0.3, 0.18]);
    box([-0.15, -0.1, high - 0.16], [long + 0.15, 0.35, high]);
    for (k = [0 : piers]) translate([k * one, 0, 0]) box([-0.33, -0.08, 0], [0.33, 0.33, high + 0.04]);
    if (count > 0) for (k = [0 : piers - 1], j = [0 : count - 1]) translate([k * one + one / 2 + (j - (count - 1) / 2) * gap, 0.125, 0.17]) rotate(90) cylinder(r = 0.13, h = high - 0.32, $fn = 3);
  }

// A standing figure in a long robe, as small as statues look from the street.
module figure(at, high, stone = CARVED) material(stone) translate(at) {
  turned(high * [[0.17, 0], [0.15, 0.3], [0.12, 0.52], [0.16, 0.72], [0.13, 0.8], [0.05, 0.84], [0.075, 0.9], [0.07, 0.96], [0.02, 1]], 8);
  translate([0.13, -0.05, 0.5] * high) rotate([20, 10, 0]) box([-0.035, -0.035, 0] * high, [0.035, 0.035, 0.28] * high);
}

// A lamp post with a lantern, `high` metres high.
module lamp(at, high = 4) translate(at) {
  material("black-iron") {
    box([-0.2, -0.2, 0], [0.2, 0.2, 0.5]);
    cylinder(r1 = 0.09, r2 = 0.05, h = high - 0.65, $fn = 6);
    translate([0, 0, high - 0.12]) cylinder(r1 = 0.3, r2 = 0.05, h = 0.25, $fn = 4);
  }
  material("window-glass") translate([0, 0, high - 0.7]) cylinder(r1 = 0.15, r2 = 0.26, h = 0.6, $fn = 4);
}

function spread(from, to, count) = [for (i = [0 : count - 1]) from + (to - from) * (i + 0.5) / count];

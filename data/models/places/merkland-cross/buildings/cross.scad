// Merkland Cross. Lengths are in metres, and zero is the top of the base that the cross stands in.
// x runs along the arms of the cross, towards the east-south-east, and -y is the side that faces the motorway.

use <openheritage-1.scad>

// Written down: 9 feet 9 inches from the base to the top (1920), the head 2 feet 4 inches high and the foot of the shaft
// 13 inches across (1906). The rest is measured in photographs from in front, from the side and from close to the head,
// against that height.
HEIGHT = 2.97;
HEAD = 0.348;  // from the middle of the head to the tip of each arm
middle = HEIGHT - HEAD;

// # Worn stone

ROUGH = 0.0019;  // how far the weather has moved each point of the surface, which is made up

// A solid through some rings of points, all with as many points, each ring anticlockwise when it is seen from the last one.
module through(rings) {
  n = len(rings[0]);
  last = len(rings) - 1;
  function mean(ring) = [for (k = [0 : 2]) [for (p = ring) p[k]] * [for (p = ring) 1] / n];
  polyhedron(concat([for (ring = rings) each ring], [mean(rings[0]), mean(rings[last])]), concat(
    [for (r = [0 : last - 1], s = [0 : n - 1])
      let (a = r * n + s, b = r * n + (s + 1) % n) each [[a, a + n, b], [b, a + n, b + n]]],
    [for (s = [0 : n - 1]) [s, (s + 1) % n, (last + 1) * n]],
    [for (s = [0 : n - 1]) [last * n + (s + 1) % n, last * n + s, (last + 1) * n + 1]]));
}

// Moves every point of the rings a little.
function worn(rings, seed, far = ROUGH) =
  let (n = len(rings[0]), moves = rands(-far, far, len(rings) * n * 3, seed))
  [for (r = [0 : len(rings) - 1]) [for (s = [0 : n - 1]) let (i = (r * n + s) * 3)
    rings[r][s] + [moves[i], moves[i + 1], moves[i + 2]]]];

// Between a circle (1) and a square (0)
function squarish(turn, round) = [sign(cos(turn)) * pow(abs(cos(turn)), round), sign(sin(turn)) * pow(abs(sin(turn)), round)];

// A value between those of a list of [where, value]
function between(list, at) = lookup(at, list);

// A piece of the carving, in the plane of the head. `path` has points along it: each [x, z, half its width, half its thickness].
module carved(path, seed, sides = 18, step = 0.015) {
  ends = len(path) - 1;
  far = [for (i = 0, d = 0; i <= ends; d = d + (i < ends ? norm([path[i + 1][0] - path[i][0], path[i + 1][1] - path[i][1]]) : 0),
    i = i + 1) d];
  long = far[ends];
  function at(d, k) = between([for (i = [0 : ends]) [far[i], path[i][k]]], d);
  steps = ceil(long / step);
  rings = [for (i = [0 : steps])
    let (d = long * i / steps, a = max(d - 0.012, 0), b = min(d + 0.012, long),
      along = [at(b, 0) - at(a, 0), at(b, 1) - at(a, 1)], across = [along[1], -along[0]] / norm(along),
      end = max(min(d, long - d), 0), thin = end < 0.02 ? 0.55 + 0.45 * sqrt(1 - pow(1 - end / 0.02, 2)) : 1)
    [for (s = [0 : sides - 1]) let (p = squarish(360 * s / sides, 0.62), w = p[0] * at(d, 2) * thin)
      [at(d, 0) + across[0] * w, p[1] * at(d, 3) * thin, at(d, 1) + across[1] * w]]];
  through(worn(rings, seed));
}

// # The cross

// Half the width of the shaft, and how far its front and back are from the middle, at each height. Its back steps in below
// the head.
WIDE = [[-0.1, 0.167], [0, 0.165], [2.2, 0.121], [2.352, 0.118], [2.385, 0.1], [2.42, 0.066], [2.47, 0.046], [2.52, 0.04]];
FRONT = [[-0.1, 0.1], [2.3, 0.077], [2.4, 0.066], [2.52, 0.055]];
BACK = [[-0.1, 0.1], [2.12, 0.093], [2.18, 0.068], [2.3, 0.066], [2.52, 0.055]];

module shaft() {
  sides = 28;
  steps = 66;
  through(worn([for (i = [0 : steps]) let (z = -0.1 + 2.62 * i / steps)
    [for (s = [0 : sides - 1]) let (p = squarish(-360 * s / sides, 0.42))
      [p[0] * between(WIDE, z), p[1] * between(p[1] < 0 ? FRONT : BACK, z), z]]], 15, 0.0022));
}

// One of the four openings has this much of the stone round it: a rib from one arm to the next.
module rib(seed) carved([for (turn = [145 : 10 : 305])
  [0.121 + 0.11 * cos(turn), 0.121 + 0.11 * sin(turn), 0.031, 0.058]], seed);

// An arm ends in a fleur-de-lis: a band, two petals that curl away and hang, and a pointed one between them.
module petal(seed) carved([[0.01, 0.185, 0.03, 0.05], [0.055, 0.232, 0.031, 0.055], [0.1, 0.25, 0.038, 0.063],
  [0.138, 0.238, 0.05, 0.066], [0.148, 0.205, 0.051, 0.066], [0.146, 0.178, 0.045, 0.062]], seed);
module stem(seed) {
  carved([[0, 0.09, 0.036, 0.054], [0, 0.17, 0.04, 0.056], [0, 0.215, 0.05, 0.058]], seed);
  carved([[0, 0.112, 0.05, 0.067], [0, 0.13, 0.054, 0.07], [0, 0.148, 0.05, 0.067]], seed + 1, step = 0.008);
}
module tip(seed) carved([[0, 0.19, 0.042, 0.055], [0, 0.262, 0.038, 0.058], [0, 0.3, 0.03, 0.05], [0, 0.33, 0.017, 0.034],
  [0, HEAD, 0.008, 0.018]], seed);

module head() translate([0, 0, middle]) for (arm = [0 : 3]) rotate([0, 90 * arm, 0]) {
  rib(20 + arm);
  stem(30 + 2 * arm);
  petal(40 + arm);
  mirror([1, 0, 0]) petal(50 + arm);
  if (arm != 2) tip(60 + arm);
}

part("cross") {
  material("carved-red-sandstone") {
    shaft();
    head();
  }
  // What is left of an iron fitting, let into the side with lead
  material("black-iron") translate([-0.133, 0, 1.61]) {
    rotate([0, 90, 0]) difference() {
      cylinder(r = 0.04, h = 0.04, center = true, $fn = 14);
      cylinder(r = 0.02, h = 1, center = true, $fn = 10);
    }
    translate([0, 0.004, -0.07]) cube([0.04, 0.026, 0.075], center = true);
  }
}

// A slab with worn edges and chipped corners
part("base") material("weathered-sandstone") through(worn([for (level = [[-0.5, 1.12], [-0.3, 1.09], [-0.2, 1.07], [-0.13, 1.05],
  [-0.075, 1.02], [-0.03, 1], [-0.008, 0.965], [0, 0.92], [0.003, 0.7], [0.004, 0.5]])
  [for (s = [0 : 43]) let (p = squarish(-360 * s / 44, 0.3), chip = 1 - 0.09 * max(0, cos(360 * s / 44 - 128) - 0.93) / 0.07)
    [p[0] * 0.43 * level[1] * chip, p[1] * 0.41 * level[1] * chip, level[0]]]], 8, 0.007));

// # The mound

// How far the mound stands above the slope of the field, from the laser survey of 2025. Each line is a direction, 45 degrees
// on from the last, beginning in the east. Each number is 40 cm further from the cross, beginning at 20 cm.
FAR = [0.2, 0.6, 1.0, 1.4, 1.8, 2.2, 2.6, 3.0, 3.6];
MOUND = [
  [0.88, 0.84, 0.64, 0.38, 0.16, 0.20, 0.16, 0.04, 0], [0.88, 0.80, 0.62, 0.32, 0.16, 0.17, 0.15, 0.05, 0],
  [0.88, 0.77, 0.51, 0.22, 0.12, 0.17, 0.16, 0.07, 0], [0.88, 0.79, 0.55, 0.28, 0.27, 0.30, 0.25, 0.10, 0],
  [0.88, 0.85, 0.66, 0.42, 0.37, 0.42, 0.32, 0.15, 0], [0.88, 0.82, 0.72, 0.54, 0.46, 0.48, 0.31, 0.08, 0],
  [0.88, 0.83, 0.77, 0.65, 0.58, 0.51, 0.36, 0.11, 0], [0.88, 0.83, 0.75, 0.50, 0.33, 0.35, 0.28, 0.07, 0],
];
function field(x, y) = -0.96 + 0.0668 * x + 0.0869 * y;  // the slope, x to the east and y to the north
function ground(far, turn) =
  let (k = (turn % 360 + 360) % 360 / 45, a = floor(k), t = k - a,
    line = MOUND[a % 8] * (1 - t) + MOUND[(a + 1) % 8] * t)
  field(far * cos(turn), far * sin(turn)) + lookup(far, [for (i = [0 : len(FAR) - 1]) [FAR[i], line[i]]]);

// Long grass. Each tuft is a thin sheet with a ragged top, which leans, and blades are painted on it. Where each one grows is
// made up.
module tufts(count, seed, tall, dry) {
  shape = [[-0.18, 0], [0.18, 0], [0.5, 0.8], [0.22, 0.76], [0.03, 1], [-0.2, 0.78], [-0.5, 0.84]];
  n = len(shape);
  r = rands(0, 1, count * 6, seed);
  sheets = [for (t = [0 : count - 1])
    let (i = t * 6, far = 0.62 + 3.5 * pow(r[i], 0.62), turn = 360 * r[i + 1], way = 360 * r[i + 2], lean = 8 + 34 * r[i + 3],
      high = tall * (0.6 + 0.7 * r[i + 4]) * lookup(far, [[0.6, 0.6], [0.9, 1], [2.9, 1], [4.1, 0.45]]), wide = high * (1.1 + 0.5 * r[i + 5]),
      side = [-sin(way), cos(way), 0], up = [cos(way) * sin(lean), sin(way) * sin(lean), cos(lean)], face = cross(side, up),
      foot = [far * cos(turn), far * sin(turn), ground(far, turn) + (far > 2.9 ? 0.06 : 0.02)])
    if ((sin(3 * turn + 200 * far) + sin(5 * turn - 130 * far) > 0.8) == dry)  // dry grass comes in patches
      concat([for (p = shape) foot + side * wide * p[0] + up * high * p[1]],
        [for (k = [1, -1]) foot + up * high * 0.45 + face * k * 0.0004])];
  polyhedron([for (sheet = sheets) each sheet], [for (k = [0 : len(sheets) - 1], s = [0 : n - 1])
    let (a = k * (n + 2) + s, b = k * (n + 2) + (s + 1) % n, c = k * (n + 2) + n) each [[b, a, c], [a, b, c + 1]]]);
}

part("mound") rotate(30) {
  material("short-grass") through(concat(
    [[for (s = [0 : 71]) let (t = -5 * s) [3.6 * cos(t), 3.6 * sin(t), field(3.6 * cos(t), 3.6 * sin(t)) - 0.4]]],
    worn([for (i = [0 : 16]) let (far = 3.6 - 0.21 * i) [for (s = [0 : 71]) let (t = -5 * s)
      [far * cos(t), far * sin(t), ground(far, t) - (i == 0 ? 0.08 : 0.01)]]], 5, 0.02)));
  material("long-grass") tufts(1150, 100, 0.42, false);
  material("dry-grass") tufts(1150, 100, 0.42, true);
}

// # The railing, which photographs up to 2019 show

// Its size comes from one of them: the camera's place was worked out from the farm buildings behind.
RAILING = 2.8;      // from the cross to the bars
RAIL = 0.35;        // height of its top
POSTS = 8;
GAPS = 16;          // between one post and the next
FIRST_POST = 11.5;  // degrees from x

module hoop(inner, outer, high) difference() {
  cylinder(r = outer, h = high, $fn = 64);
  translate([0, 0, -1]) cylinder(r = inner, h = 2, $fn = 64);
}

part("railing") {
  material("black-iron") {
    bars = POSTS * GAPS;
    for (i = [0 : bars - 1]) rotate(FIRST_POST + i * 360 / bars) translate([RAILING, 0, 0]) if (i % GAPS == 0) {
      translate([-0.024, -0.024, -1.45]) cube([0.048, 0.048, RAIL + 1.45]);
      translate([0, 0, RAIL - 0.065]) scale([1, 1, 0.75]) sphere(r = 0.045, $fn = 8);  // the collar that holds the rails
      translate([0, 0, RAIL]) cylinder(r1 = 0.02, r2 = 0.03, h = 0.035, $fn = 10);
      translate([0, 0, RAIL + 0.05]) sphere(r = 0.031, $fn = 8);
    } else translate([-0.011, -0.011, -1.45]) cube([0.022, 0.022, RAIL + 1.44]);
    translate([0, 0, RAIL - 0.012]) hoop(RAILING - 0.022, RAILING + 0.022, 0.012);
    // The lower rail follows the slope of the field
    multmatrix([[1, 0, 0, 0], [0, 1, 0, 0], [0.0668 * cos(30) + 0.0869 * sin(30), 0.0869 * cos(30) - 0.0668 * sin(30), 1, -0.76]])
      hoop(RAILING - 0.018, RAILING + 0.018, 0.012);
  }
  // The sign, without its words
  rotate(FIRST_POST - 95.5) translate([RAILING + 0.035, 0, RAIL - 0.38]) rotate([90, 0, 90]) {
    material("black-iron") translate([0, 0, 0]) cube([0.59, 0.53, 0.02], center = true);
    material("basalt") translate([0.165, 0.01, 0.011]) cube([0.22, 0.48, 0.006], center = true);
    material("short-grass") translate([-0.215, 0.01, 0.011]) cube([0.12, 0.48, 0.006], center = true);
    material("white-paint") translate([-0.05, 0.01, 0.011]) cube([0.21, 0.48, 0.006], center = true);
    material("carved-red-sandstone") translate([-0.05, 0, 0.0145]) {
      translate([0, -0.03, 0]) cube([0.022, 0.32, 0.004], center = true);
      translate([0, 0.16, 0]) difference() {
        cylinder(r = 0.036, h = 0.004, center = true, $fn = 16);
        for (t = [45 : 90 : 315]) rotate(t) translate([0.019, 0]) cylinder(r = 0.009, h = 1, center = true, $fn = 8);
      }
    }
  }
}

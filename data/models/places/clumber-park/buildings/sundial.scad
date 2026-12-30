use <openheritage-1.scad>

// Shapes and proportions are from two photographs. The size is a guess: it puts the camera at the eye of somebody
// standing there, 1.65 m up, in both of them. That makes the dial 0.4 m across.
STEPS = [[0.96, 0.22], [0.68, 0.39]];  // two round steps: radius, height of the top
TOP = 1.44;                            // where the metal dial lies
DIAL = 0.2;                            // radius
HOLLOW = 0.13;                         // how deep the hollow sides are, as a share of their width
FLUTES = 6;                            // on each side, under the cornice

// The pillar has eight sides. The four that face north, east, south and west are hollow, and the others are flat.
// From the bottom to the top: distance of the corners from the middle, height, and how hollow: 0 is flat and 1 is as deep as HOLLOW.
BASE = [[0.385, 0.3, 1], [0.385, 0.6, 1], [0.375, 0.625, 1], [0.327, 0.665, 1]];
SHAFT = [[0.327, 0.66, 1], [0.327, 1.165, 1]];
FRIEZE = [[0.342, 1.165, 1], [0.342, 1.185, 1], [0.33, 1.19, 1], [0.33, 1.335, 1]];
CORNICE = [[0.335, 1.325, 1], [0.35, 1.335, 1.2], [0.362, 1.345, 1.4], [0.362, 1.362, 1.4], [0.32, 1.375, 1],
  [0.295, 1.382, 0.5], [0.275, 1.41, 0.2], [0.265, 1.412, 0], [0.25, 1.418, 0], [0.25, TOP, 0]];

BENDS = 6;  // straight pieces in each hollow side
function corner(r, i) = r * [cos(22.5 + 45 * i), sin(22.5 + 45 * i)];
// A point part of the way along side i. Side 0 faces north-east, so the odd ones are hollow.
function along(r, i, part, hollow) = let (a = corner(r, i), b = corner(r, i + 1), middle = 45 * (i + 1),
  deep = i % 2 == 1 ? hollow * HOLLOW * norm(b - a) * 4 * part * (1 - part) : 0)
  a + (b - a) * part - deep * [cos(middle), sin(middle)];
function ring(r, hollow) = [for (i = [0 : 7], k = [0 : i % 2 == 1 ? BENDS - 1 : 0]) along(r, i, k / BENDS, hollow)];

// Joins the rings, one above the other.
module moulded(rings) {
  n = len(ring(1, 1));
  polyhedron([for (s = rings) for (p = ring(s[0], s[2])) [p[0], p[1], s[1]]],
    concat([[for (i = [0 : n - 1]) i]], [[for (i = [n - 1 : -1 : 0]) (len(rings) - 1) * n + i]],
      [for (s = [0 : len(rings) - 2], i = [0 : n - 1], half = [0, 1]) let (a = s * n + i, b = s * n + (i + 1) % n)
        half == 0 ? [a, a + n, b + n] : [a, b + n, b]]));
}

material("stained-grey-stone") {
  translate([0, 0, -0.5]) cylinder(r = STEPS[0][0], h = 0.5 + STEPS[0][1], $fn = 48);
  cylinder(r = STEPS[1][0], h = STEPS[1][1], $fn = 48);
}
material("carved-stone") {
  moulded(BASE);
  moulded(CORNICE);
}
material("ashlar") {
  moulded(SHAFT);
  difference() {
    moulded(FRIEZE);
    for (i = [0 : 7], k = [0.5 : FLUTES]) let (p = along(0.332, i, k / FLUTES, 1)) translate([p[0], p[1], 1.205]) {
      cylinder(r = 0.013, h = 0.1, $fn = 8);
      translate([0, 0, 0.1]) sphere(r = 0.013, $fn = 8);
    }
  }
}
material("green-bronze") {
  translate([0, 0, TOP - 0.005]) cylinder(r = DIAL, h = 0.013, $fn = 48);
  translate([0, 0, TOP]) cylinder(r = 0.062, h = 0.018, $fn = 32);
  // The pointer. Its straight edge rises to the north at an angle equal to the latitude, and its back is scalloped.
  translate([0.004, -0.08, TOP + 0.007]) rotate([90, 0, 90]) translate([0, 0, -0.008]) linear_extrude(0.008) polygon([
    [0, 0], [0.221, 0.221 * tan(53.26)], [0.225, 0.28], [0.217, 0.247], [0.207, 0.217], [0.193, 0.206],
    [0.184, 0.179], [0.184, 0.164], [0.168, 0.153], [0.157, 0.127], [0.162, 0.098], [0.146, 0.085], [0.138, 0.059],
    [0.142, 0.032], [0.155, 0.018], [0.168, 0.021], [0.174, 0.012], [0.174, 0]]);
}

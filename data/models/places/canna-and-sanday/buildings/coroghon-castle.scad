use <openheritage-1.scad>

// Coroghon Castle: what is left of a small gatehouse or prison at the top of a stack of rock. x is east and y is north, and
// zero is the floor inside. The line of the walls and their tops are from the laser survey, to about half a metre.

WALLS = "basalt-rubble";
outer = [[-1.9, 0.2], [-1.65, 1.6], [-0.4, 2.75], [2.5, 2.95], [2.45, 0.4], [1.3, -1.15], [-0.75, -1.1]];
tops = [3.45, 3.8, 3.85, 3.95, 3.1, 2.0, 2.9];
middle = [0.35, 0.95];
function inner(p) = middle + (p - middle) * (1 - 0.75 / norm(p - middle));

material(WALLS) for (i = [0 : 6]) if (i != 4) let (a = outer[i], b = outer[(i + 1) % 7], c = inner(b), d = inner(a), j = (i + 1) % 7) {
  hull() {  // each length of wall goes down over the edge of the rock on its outside
    for (p = [[a, tops[i]], [b, tops[j]], [c, tops[j] - 0.12], [d, tops[i] - 0.12]]) translate([p[0][0], p[0][1], p[1] - 0.05]) cube([0.02, 0.02, 0.05]);
    for (p = [a, b]) translate([p[0], p[1], -3.4]) cube(0.02);
    for (p = [c, d]) translate([p[0], p[1], -0.4]) cube(0.02);
  }
}
material("short-grass") for (i = [0, 1, 2]) let (a = outer[i], b = outer[i + 1]) hull()
  for (p = [[a * 0.96, tops[i]], [b * 0.96, tops[i + 1]], [inner(b), tops[i + 1] - 0.1], [inner(a), tops[i] - 0.1]]) translate([p[0][0], p[0][1], p[1] - 0.02]) cube([0.02, 0.02, 0.1]);

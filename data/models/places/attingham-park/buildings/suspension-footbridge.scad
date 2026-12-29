// The suspension footbridge over the River Tern. Lengths are in metres. x runs along the bridge, from the north-west to the
// south-east. Zero is in the middle, at the height of the walkway there. The laser survey found the walkway's line, width and
// curve. The towers, cables and railings were measured from the photograph, with the width of the walkway as the scale.

use <openheritage-1.scad>

HALF_WIDTH = 1.0;
TOWERS = 15.1;      // from the middle to each tower
TOWER_TOP = 6.1;    // above the walkway beside it
CROSSBAR = 4.4;
END = 22.5;         // where the walkway meets the path
END_HEIGHT = -1.15;
STAYS = [6.4, 2.1]; // where the cables from each tower hold the walkway, from the middle
POST = 1.05;
POST_GAP = 1.15;

STEEL = "grey-paint";

// The walkway is a shallow curve between the towers, and a straight slope from each tower to the bank.
function height_at(x) =
  abs(x) < TOWERS ? -0.0035 * x * x : lookup(abs(x), [[TOWERS, -0.0035 * TOWERS * TOWERS], [END, END_HEIGHT]]);

STEPS = [-END, -TOWERS, for (i = [-9 : 9]) i * 1.5, TOWERS, END];

module strip(low, high, left, right) for (i = [0 : len(STEPS) - 2]) {
  a = STEPS[i]; b = STEPS[i + 1];
  translate([0, right, 0]) rotate([90, 0, 0]) linear_extrude(right - left)
    polygon([[a, height_at(a) + low], [b, height_at(b) + low], [b, height_at(b) + high], [a, height_at(a) + high]]);
}

material("timber") strip(-0.08, 0, -HALF_WIDTH, HALF_WIDTH);
// The beam along each edge
material(STEEL) for (side = [-1, 1]) strip(-0.34, 0.03, side * (HALF_WIDTH + 0.02) - 0.05, side * (HALF_WIDTH + 0.02) + 0.05);

// The towers, painted a dark blue grey
material(STEEL) for (end = [-1, 1], side = [-1, 1]) {
  foot = height_at(TOWERS);
  translate([end * TOWERS, side * (HALF_WIDTH + 0.17), foot]) {
    box([-0.14, -0.09, -2], [0.14, 0.09, TOWER_TOP]);
    if (side > 0) for (z = [CROSSBAR, TOWER_TOP - 0.3]) box([-0.07, -2 * HALF_WIDTH - 0.34, z - 0.08], [0.07, 0, z + 0.08]);
  }
}

// The cables, and the concrete blocks that hold their ends
for (end = [-1, 1], side = [-1, 1]) {
  y = side * (HALF_WIDTH + 0.17);
  top = [end * TOWERS, y, height_at(TOWERS) + TOWER_TOP - 0.25];
  hold = [end * 25.9, y, -0.98];
  material("lead") {
    bar(top, hold, 0.032);
    bar(hold + (top - hold) * 0.08, hold, 0.075);
    for (x = STAYS) bar(top, [end * x, side * (HALF_WIDTH + 0.06), height_at(x) - 0.05], 0.035);
  }
  material("concrete") translate([0, y + 0.25, 0]) rotate([90, 0, 0]) linear_extrude(0.5)
    polygon([[end * 25.5, -2.4], [end * 25.5, -0.95], [end * 25.95, -0.62], [end * 27.6, -1.25], [end * 27.6, -2.4]]);
}

// The railings: flat posts that narrow towards the top, and thin wires
material("lead") for (end = [-1, 1], side = [-1, 1], x = [POST_GAP / 2 : POST_GAP : END - 0.2])
  translate([end * x, side * (HALF_WIDTH - 0.03), height_at(x)]) hull() {
    box([-0.12, -0.03, -0.05], [0.12, 0.03, 0]);
    box([-0.04, -0.03, POST - 0.01], [0.04, 0.03, POST]);
  }
// The wires end at the last posts.
LAST = POST_GAP * 18.5;
WIRED = [-LAST, -TOWERS, for (i = [-9 : 9]) i * 1.5, TOWERS, LAST];
material("lead") for (side = [-1, 1], up = [0.18 : 0.17 : 1.03], i = [0 : len(WIRED) - 2])
  bar([WIRED[i], side * (HALF_WIDTH - 0.03), height_at(WIRED[i]) + up], [WIRED[i + 1], side * (HALF_WIDTH - 0.03), height_at(WIRED[i + 1]) + up], 0.014);
